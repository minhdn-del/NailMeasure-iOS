import AVFoundation
import SwiftUI
import CoreImage
import Vision
import CoreMotion

final class Viewfinder: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
    var preview: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
}
struct LivePreview: UIViewRepresentable {
    var session: AVCaptureSession
    var fill = false
    // Passed by a screen that mounts the preview before the session runs. The connection
    // exists only once the session is configured, so its rotation is set again when this changes.
    var running = false
    func makeUIView(context: Context) -> Viewfinder {
        let view = Viewfinder()
        view.preview.videoGravity = fill ? .resizeAspectFill : .resizeAspect
        view.preview.session = session
        upright(view)
        return view
    }
    func updateUIView(_ view: Viewfinder, context: Context) { upright(view) }
    private func upright(_ view: Viewfinder) {
        if let c = view.preview.connection, c.isVideoRotationAngleSupported(90), c.videoRotationAngle != 90 {
            c.videoRotationAngle = 90
        }
    }
}

struct ScanFrame {
    let signal: ScanSignal
    let time: Double
    let received: Double
    var cm: Int?
    var preview: CGImage?
    var shutter: UUID?
    var capture: Capture?
    var located: Marks?
}

struct GuideFrame {
    let axes: [FingerAxis]
    let level: Bool
    let time: Double
    var quality: [Int:Prompt] = [:]
}

struct ArchFrame {
    let time: Double
    let contour: ArchContour?
    let issue: ScanHint?
}

final class Camera: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate,
                    AVCaptureDepthDataOutputDelegate, AVCaptureVideoDataOutputSampleBufferDelegate,
                    AVCaptureDataOutputSynchronizerDelegate {
    @Published private(set) var scanFrame: ScanFrame?
    private let scanning: Bool
    private var sync: AVCaptureDataOutputSynchronizer?
    private var active = false
    private var lastSampleTime: Double?

    static let archFraction = 0.20
    private let arch: Bool
    @Published private(set) var archFrame: ArchFrame?
    @Published private(set) var archImage: UIImage?
    init(scanning: Bool = false, arch: Bool = false) {
        self.arch = arch
        self.scanning = scanning
        super.init()
    }
    @Published var ready = false
    @Published var busy = false
    @Published var error: String?
    @Published var blocked = false
    @Published var shot: Capture?
    @Published var distance: Int?
    @Published private(set) var guideFrame: GuideFrame?
    @Published private(set) var canTrack = false
    private(set) var depthTime = 0.0
    private let video = AVCaptureVideoDataOutput()
    private let motion = CMMotionManager()
    private let poseQueue = DispatchQueue(label: "nails.pose",qos:.userInitiated)
    private var requestedNail: NailTarget?

    // What this device delivered, for the on-device report.
    @Published private(set) var facts = ""
    private var nearest = NailScan.centimeters.lowerBound
    private var described = false
    private var shutter: UUID?
    private var attempts = 0
    private var nativeRequest: (id: UUID, target: NailTarget, settings: Int64)?
    func aim(at target: NailTarget?) {
        poseQueue.async { [weak self] in
            self?.requestedNail = target
            self?.shutter = nil
        }
    }

    func requestSnapshot(_ id: UUID?) {
        poseQueue.async { [self] in
            shutter = id
            attempts = 0
            guard let id, let target = requestedNail else { return }
            queue.async { [self] in
                guard nativeRequest == nil, session.isRunning,
                      session.outputs.contains(where:{ $0 === output }), output.isDepthDataDeliveryEnabled else {
                    retryStream(id)
                    return
                }
                let settings = AVCapturePhotoSettings()
                settings.maxPhotoDimensions = output.maxPhotoDimensions
                settings.isDepthDataDeliveryEnabled = true
                settings.isDepthDataFiltered = true
                settings.photoQualityPrioritization = .quality
                nativeRequest = (id,target,settings.uniqueID)
                output.capturePhoto(with:settings,delegate:self)
            }
        }
    }

    private func retryStream(_ id: UUID) {
        poseQueue.async { [self] in
            if shutter == id { attempts = 5 }
        }
    }

    // The still and fallback streams never share depth pixels. Reject a pair
    // before review if a measurement would fail for lack of local depth.
    private func finishStill(_ photo: AVCapturePhoto, error: Error?) {
        guard let job = nativeRequest, job.settings == photo.resolvedSettings.uniqueID else { return }
        nativeRequest = nil
        guard error == nil, let raw = photo.cgImageRepresentation(), let depth = photo.depthData,
              let grid = try? Self.grid(depth,imageWidth:raw.width,imageHeight:raw.height) else {
            retryStream(job.id)
            return
        }
        let full = CIImage(cgImage:raw).oriented(grid.lens.rotated ? .right : .up)
        guard let capture = Detection.snapshot(full,grid:grid,context:context,requested:job.target),
              capture.hasReviewDepth else { retryStream(job.id); return }
        poseQueue.async { [self] in
            guard shutter == job.id, requestedNail == job.target else { return }
            shutter = nil
            requestedNail = nil
            let now = ProcessInfo.processInfo.systemUptime
            publish(ScanFrame(signal:.issue(.focus),time:now,received:now,cm:grid.centerCentimeters,
                              shutter:job.id,capture:capture))
        }
    }

    private var lastPose = 0.0
    let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private let liveDepth = AVCaptureDepthDataOutput()
    private let queue = DispatchQueue(label: "nails.camera", qos: .userInitiated)
    private var configured = false
    private var pending = false
    private var frames = 0
    private let context = CIContext()

    enum Problem: String, LocalizedError {
        case unsupported = "Cần iPhone có cảm biến LiDAR ở mặt sau."
        case config = "Không thể mở chế độ chụp kèm LiDAR. Đóng các ứng dụng camera rồi thử lại."
        case missing = "Ảnh thiếu dữ liệu LiDAR tuyệt đối. Đổi vị trí, giữ máy yên rồi chụp lại."
        case alignment = "Ảnh và bản đồ độ sâu không khớp. Không thể quy đổi ra mm."
        case picture = "Không đọc được ảnh. Hãy chụp lại."
        var errorDescription: String? { rawValue }
    }

    func open() {
        if shot != nil || busy { return }
        active = true
        error = nil
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] _ in
                DispatchQueue.main.async { if self?.active == true { self?.open() } }
            }
        case .authorized:
            blocked = false
            queue.async { [self] in
                do {
                    if !configured { try configure() }
                    if !session.isRunning { session.startRunning() }
                    guard session.isRunning else { throw Problem.config }
                    let tracking = session.outputs.contains(where: { $0 === video })
                    DispatchQueue.main.async {
                        guard self.active else { return }
                        self.canTrack = tracking
                        self.ready = true
                        if !self.scanning && tracking && self.motion.isAccelerometerAvailable && !self.motion.isAccelerometerActive {
                            self.motion.accelerometerUpdateInterval = 0.1
                            self.motion.startAccelerometerUpdates()
                        }
                    }
                } catch { fail(error) }
            }
        default:
            blocked = true
            error = "Cho phép dùng camera trong Cài đặt để đo móng."
        }
    }

    func stop() {
        active = false
        ready = false
        scanFrame = nil
        archFrame = nil
        if scanning { aim(at:nil) }
        guideFrame = nil
        motion.stopAccelerometerUpdates()
        distance = nil
        queue.async { [self] in if session.isRunning { session.stopRunning() } }
    }

    private func configure() throws {
        guard let device = AVCaptureDevice.default(arch ? .builtInWideAngleCamera : .builtInLiDARDepthCamera, for: .video, position: .back)
        else { throw arch ? Problem.picture : Problem.unsupported }
        let input = try AVCaptureDeviceInput(device: device)
        session.beginConfiguration()
        defer { session.commitConfiguration() }
        for item in session.outputs { session.removeOutput(item) }
        for item in session.inputs { session.removeInput(item) }
        guard session.canAddInput(input) else { throw Problem.config }
        session.addInput(input)
        if arch {
            if session.canSetSessionPreset(.photo) { session.sessionPreset = .photo }
            guard session.canAddOutput(output) else { throw Problem.picture }
            session.addOutput(output)
            if session.canAddOutput(video) {
                session.addOutput(video)
                video.alwaysDiscardsLateVideoFrames = true
                video.automaticallyConfiguresOutputBufferDimensions = false
                video.deliversPreviewSizedOutputBuffers = false
                if let c = video.connection(with:.video), c.isVideoRotationAngleSupported(0) { c.videoRotationAngle = 0 }
                video.setSampleBufferDelegate(self,queue:poseQueue)
            }
            configurePhotos(device)
            configured = true
            return
        }
        let formats = device.formats.filter { f in
            let d = f.formatDescription.dimensions
            return !f.supportedDepthDataFormats.isEmpty && d.width*3 == d.height*4 &&
                f.formatDescription.mediaSubType.rawValue == kCVPixelFormatType_420YpCbCr8BiPlanarFullRange
        }
        // Prefer a full-size 4:3 video stream near 1920px over a stills
        // resolution when running hand pose and the nail model on every pair.
        let live = formats.filter { !$0.isVideoBinned && $0.formatDescription.dimensions.width >= 1920 }
        let stream = live.min { $0.formatDescription.dimensions.width < $1.formatDescription.dimensions.width }
        if let format = (scanning ? stream : nil) ?? formats.max(by: { $0.formatDescription.dimensions.width < $1.formatDescription.dimensions.width }),
           let depth = format.supportedDepthDataFormats.max(by: {
               $0.formatDescription.dimensions.width < $1.formatDescription.dimensions.width
           }) {
            try device.lockForConfiguration()
            device.activeFormat = format
            device.activeDepthDataFormat = depth
            if scanning {
                // One small subject in the middle: focus and expose for it, not the desk.
                if device.isFocusPointOfInterestSupported { device.focusPointOfInterest = CGPoint(x:0.5,y:0.5) }
                if device.isExposurePointOfInterestSupported {
                    device.exposurePointOfInterest = CGPoint(x:0.5,y:0.5)
                    if device.isExposureModeSupported(.continuousAutoExposure) {
                        device.exposureMode = .continuousAutoExposure
                    }
                }
            }
            if device.isFocusModeSupported(.continuousAutoFocus) { device.focusMode = .continuousAutoFocus }
            device.unlockForConfiguration()
            if scanning {
                // Closer than the lens can focus, edges blur before depth fails.
                let focus = device.minimumFocusDistance
                if focus > 0 { nearest = max(nearest,(focus+29)/10) }
                let video = format.formatDescription.dimensions, map = depth.formatDescription.dimensions
                let summary = "Ảnh \(video.width)×\(video.height) · độ sâu \(map.width)×\(map.height)" +
                    (focus > 0 ? " · lấy nét gần nhất \(focus/10) cm" : "")
                DispatchQueue.main.async { self.facts = summary }
            }
        } else if scanning {
            // The scan preview and its square analysis window require a 4:3 source.
            throw Problem.config
        } else if session.canSetSessionPreset(.photo) { session.sessionPreset = .photo }
        if scanning {
            guard session.canAddOutput(video) else { throw Problem.config }
            session.addOutput(video)
            video.alwaysDiscardsLateVideoFrames = true
            video.automaticallyConfiguresOutputBufferDimensions = false
            video.deliversPreviewSizedOutputBuffers = false
            guard session.canAddOutput(liveDepth) else { throw Problem.config }
            session.addOutput(liveDepth)
            liveDepth.isFilteringEnabled = true
            liveDepth.alwaysDiscardsLateDepthData = true
            if session.canAddOutput(output) {
                session.addOutput(output)
                if output.isDepthDataDeliverySupported { configurePhotos(device) }
                else { session.removeOutput(output) }
            }
            if let c = video.connection(with:.video), c.isVideoRotationAngleSupported(0) {
                c.videoRotationAngle = 0
            }
            let pair = AVCaptureDataOutputSynchronizer(dataOutputs:[liveDepth,video])
            pair.setDelegate(self,queue:poseQueue)
            sync = pair
            configured = true
            return
        }
        guard session.canAddOutput(output) else { throw Problem.config }
        session.addOutput(output)
        if session.canAddOutput(liveDepth) {
            session.addOutput(liveDepth)
            if !output.isDepthDataDeliverySupported { session.removeOutput(liveDepth) }
            else {
                liveDepth.isFilteringEnabled = true
                liveDepth.setDelegate(self, callbackQueue: queue)
            }
        }
        // Keep LiDAR photo capture available even when this format can't provide a live video feed.
        if session.canAddOutput(video) {
            session.addOutput(video)
            if !output.isDepthDataDeliverySupported {
                session.removeOutput(video)
            } else {
                video.alwaysDiscardsLateVideoFrames = true
                if let c = video.connection(with:.video), c.isVideoRotationAngleSupported(0) {
                    c.videoRotationAngle = 0
                }
                video.setSampleBufferDelegate(self, queue:poseQueue)
            }
        }
        guard output.isDepthDataDeliverySupported else { throw Problem.config }
        configurePhotos(device)
        configured = true
    }

    private func configurePhotos(_ device: AVCaptureDevice) {
        if !arch { output.isDepthDataDeliveryEnabled = true }
        output.maxPhotoQualityPrioritization = .quality
        if let maxSize = device.activeFormat.supportedMaxPhotoDimensions.max(by: { $0.width < $1.width }) {
            output.maxPhotoDimensions = maxSize
        }
        if let c = output.connection(with: .video), c.isVideoRotationAngleSupported(0) { c.videoRotationAngle = 0 }
    }

    func depthDataOutput(_ output: AVCaptureDepthDataOutput, didOutput data: AVDepthData,
                         timestamp: CMTime, connection: AVCaptureConnection) {
        frames += 1
        guard frames % 5 == 0, !pending else { return }
        let map = data.converting(toDepthDataType:kCVPixelFormatType_DepthFloat32).depthDataMap
        let w = CVPixelBufferGetWidth(map), h = CVPixelBufferGetHeight(map)
        guard w > 0, h > 0, CVPixelBufferLockBaseAddress(map,.readOnly) == kCVReturnSuccess else { return }
        defer { CVPixelBufferUnlockBaseAddress(map,.readOnly) }
        guard let base = CVPixelBufferGetBaseAddress(map) else { return }
        let cm = DepthGrid.guidanceDistance(width:w,height:h) { x,y in
            let row = base.advanced(by:y*CVPixelBufferGetBytesPerRow(map))
            return row.assumingMemoryBound(to:Float.self)[x]
        }
        let time = ProcessInfo.processInfo.systemUptime
        DispatchQueue.main.async {
            if self.ready {
                self.depthTime = time
                if self.distance != cm { self.distance = cm }
            }
        }
    }

    // Vision runs separately from photo/depth delivery and never retains a frame for the UI.
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {
        let time = ProcessInfo.processInfo.systemUptime
        guard time - lastPose >= 0.135, let buffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        lastPose = time
        let rotated = CVPixelBufferGetWidth(buffer) > CVPixelBufferGetHeight(buffer)
        if arch {
            let result: ArchFrame = autoreleasepool {
                let full = CIImage(cvPixelBuffer:buffer).oriented(rotated ? .right : .up)
                guard let image = Detection.square(full,context:context,fraction:Self.archFraction),
                      let edges = Edges(image) else { return ArchFrame(time:time,contour:nil,issue:.focus) }
                let problem = edges.exposureIssue
                return ArchFrame(time:time,contour:problem == nil ? edges.arch : nil,issue:problem)
            }
            DispatchQueue.main.async { [weak self] in
                guard let self, self.ready, !self.busy, self.archImage == nil else { return }
                self.archFrame = result
            }
            return
        }
        let pose = autoreleasepool {
            Detection.fingers(VNImageRequestHandler(cvPixelBuffer:buffer,
                orientation: CVPixelBufferGetWidth(buffer) > CVPixelBufferGetHeight(buffer) ? .right : .up))
        }
        let quality = Self.exposure(buffer,axes:pose,rotated:rotated)
        DispatchQueue.main.async { [weak self] in
            guard let self, self.ready, !self.busy, self.shot == nil else { return }
            let a = self.motion.accelerometerData?.acceleration
            let level = a.map { $0.z < -0.85 && hypot($0.x,$0.y) < 0.20 } ?? true
            self.guideFrame = GuideFrame(axes:pose, level:level, time:time,quality:quality)
        }
    }

    // Inspect only the nail neighbourhoods. Bright or dark backgrounds must
    // not veto an otherwise usable four-finger photograph.
    private static func exposure(_ pixels: CVPixelBuffer, axes: [FingerAxis], rotated: Bool) -> [Int:Prompt] {
        guard CVPixelBufferGetPlaneCount(pixels) == 2,
              CVPixelBufferLockBaseAddress(pixels,.readOnly) == kCVReturnSuccess else { return [:] }
        defer { CVPixelBufferUnlockBaseAddress(pixels,.readOnly) }
        guard let base = CVPixelBufferGetBaseAddressOfPlane(pixels,0) else { return [:] }
        let w = CVPixelBufferGetWidthOfPlane(pixels,0), h = CVPixelBufferGetHeightOfPlane(pixels,0)
        let pitch = CVPixelBufferGetBytesPerRowOfPlane(pixels,0)
        let delta = max(1,min(w,h)/360)
        var problems = [Int:Prompt]()
        for axis in axes {
            let center = axis.tip*0.7 + axis.joint*0.3
            let native = rotated ? Point(center.y,1-center.x) : center
            var values = [Int]()
            for i in -4...4 {
                for j in -4...4 {
                    let x = Int(native.x*Double(w))+i*delta, y = Int(native.y*Double(h))+j*delta
                    guard (0..<w).contains(x), (0..<h).contains(y) else { continue }
                    values.append(Int(base.load(fromByteOffset:y*pitch+x,as:UInt8.self)))
                }
            }
            guard values.count >= 40 else { continue }
            values.sort()
            if values[values.count/2] < 36 { problems[axis.finger] = .light }
            else if values[values.count*3/4] > 242 { problems[axis.finger] = .glare }
        }
        return problems
    }

    func capture(filtered: Bool) {
        guard ready, !busy else { return }
        error = nil
        busy = true
        queue.async { [self] in
            guard session.isRunning, arch || output.isDepthDataDeliveryEnabled else { fail(Problem.config); return }
            let settings = AVCapturePhotoSettings()
            settings.maxPhotoDimensions = output.maxPhotoDimensions
            if !arch {
                settings.isDepthDataDeliveryEnabled = true
                settings.isDepthDataFiltered = filtered
            }
            settings.photoQualityPrioritization = .quality
            pending = true
            output.capturePhoto(with: settings, delegate: self)
        }
    }

    private func fail(_ problem: Error) {
        pending = false
        DispatchQueue.main.async {
            self.busy = false
            guard self.active else { return }
            self.error = problem.localizedDescription
            self.ready = self.session.isRunning
        }
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        queue.async { [self] in
            if scanning { finishStill(photo,error:error); return }
            guard pending else { return }
            if let error { fail(error); return }
            do {
                if arch {
                    guard let data = photo.fileDataRepresentation(), let image = UIImage(data:data) else {
                        throw Problem.picture
                    }
                    pending = false
                    session.stopRunning()
                    DispatchQueue.main.async {
                        self.busy = false
                        self.ready = false
                        if self.active { self.archImage = image }
                    }
                    return
                }
                let result = try decode(photo)
                pending = false
                session.stopRunning()
                DispatchQueue.main.async {
                    self.shot = result
                    self.guideFrame = nil
                    self.motion.stopAccelerometerUpdates()
                    self.busy = false
                    self.ready = false
                    self.distance = nil
                }
            } catch { fail(error) }
        }
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishCaptureFor resolvedSettings: AVCaptureResolvedPhotoSettings,
                     error: Error?) {
        queue.async { [self] in
            if let job = nativeRequest, job.settings == resolvedSettings.uniqueID {
                nativeRequest = nil
                retryStream(job.id)
            }
            if pending { fail(error ?? Problem.picture) }
        }
    }

    private func decode(_ photo: AVCapturePhoto) throws -> Capture {
        guard let raw = photo.cgImageRepresentation() else { throw Problem.picture }
        guard let depth = photo.depthData else { throw Problem.missing }
        let grid = try Self.grid(depth, imageWidth:raw.width, imageHeight:raw.height)
        let ci = CIImage(cgImage:raw).oriented(grid.lens.rotated ? .right : .up)
        guard let upright = context.createCGImage(ci, from:ci.extent) else { throw Problem.picture }
        let proposals = try? Detection.mask(upright)
        return Capture(image:UIImage(cgImage:upright),grid:grid,
                       proposals:proposals ?? [],modelError:proposals == nil)
    }

    private static func grid(_ depth: AVDepthData, imageWidth: Int, imageHeight: Int) throws -> DepthGrid {
        // LiDAR depth is metric. Its accuracy flag is known to report `relative`
        // at times, so it is recorded for the report and never used as a gate.
        guard let c = depth.cameraCalibrationData else { throw Problem.missing }
        let map = depth.converting(toDepthDataType: kCVPixelFormatType_DepthFloat32).depthDataMap
        let w = CVPixelBufferGetWidth(map), h = CVPixelBufferGetHeight(map)
        let dims = c.intrinsicMatrixReferenceDimensions, k = c.intrinsicMatrix
        let ratio = Double(imageWidth)/Double(imageHeight)
        guard w > 0, h > 0, abs(ratio-Double(w)/Double(h)) < 0.015, dims.height > 0,
              dims.width.isFinite, dims.height.isFinite, c.lensDistortionCenter.x.isFinite,
              c.lensDistortionCenter.y.isFinite, k[0][0].isFinite, k[1][1].isFinite,
              abs(ratio-dims.width/dims.height) < 0.015, k[0][0] > 0, k[1][1] > 0 else { throw Problem.alignment }
        let rot = imageWidth > imageHeight
        let table = c.lensDistortionLookupTable?.withUnsafeBytes { Array($0.bindMemory(to: Float.self)) } ?? []
        guard table.allSatisfy({ $0.isFinite }) else { throw Problem.alignment }
        let lens = Calibration(width: dims.width, height: dims.height, fx: Double(k[0][0]), fy: Double(k[1][1]),
                               cx: Double(k[2][0]), cy: Double(k[2][1]),
                               center: Point(c.lensDistortionCenter.x, c.lensDistortionCenter.y),
                               table: table, rotated: rot)
        guard CVPixelBufferLockBaseAddress(map, .readOnly) == kCVReturnSuccess else { throw Problem.missing }
        defer { CVPixelBufferUnlockBaseAddress(map, .readOnly) }
        guard let base = CVPixelBufferGetBaseAddress(map) else { throw Problem.missing }
        let stride = CVPixelBufferGetBytesPerRow(map)
        var values = [Float]()
        values.reserveCapacity(w*h)
        for y in 0..<h {
            let row = base.advanced(by: y*stride).assumingMemoryBound(to: Float.self)
            values.append(contentsOf: UnsafeBufferPointer(start: row, count: w))
        }
        return DepthGrid(width:w,height:h,meters:values,lens:lens,filtered:depth.isDepthDataFiltered)
    }

    // Only publish a small crop for accepted observations. A full image is
    // created on explicit shutter request and never written to the photo library.
    func dataOutputSynchronizer(_ synchronizer: AVCaptureDataOutputSynchronizer,
                                didOutput collection: AVCaptureSynchronizedDataCollection) {
        let received = ProcessInfo.processInfo.systemUptime
        guard let requestedNail, shutter == nil || attempts > 0, received-lastPose >= 0.115,
              let color = collection.synchronizedData(for:video) as? AVCaptureSynchronizedSampleBufferData,
              !color.sampleBufferWasDropped,
              let depth = collection.synchronizedData(for:liveDepth) as? AVCaptureSynchronizedDepthData,
              !depth.depthDataWasDropped else { return }
        let stamp = color.timestamp.seconds
        guard stamp.isFinite, depth.timestamp.seconds.isFinite, abs(stamp-depth.timestamp.seconds) < 0.045,
              lastSampleTime != stamp, let pixels = CMSampleBufferGetImageBuffer(color.sampleBuffer) else { return }
        lastPose = received
        lastSampleTime = stamp
        let frame: ScanFrame = autoreleasepool {
            let data: DepthGrid
            do {
                data = try Self.grid(depth.depthData,imageWidth:CVPixelBufferGetWidth(pixels),
                                     imageHeight:CVPixelBufferGetHeight(pixels))
            } catch {
                return ScanFrame(signal:.issue(.calibration),time:stamp,received:received)
            }
            let full = CIImage(cvPixelBuffer:pixels).oriented(data.lens.rotated ? .right : .up)
            let cm = data.centerCentimeters
            if !described {
                described = true
                let note = " · độ sâu báo " + (depth.depthData.depthDataAccuracy == .absolute ? "tuyệt đối" : "tương đối") +
                    (data.filtered ? ", đã lọc" : ", chưa lọc")
                DispatchQueue.main.async { [weak self] in self?.facts += note }
            }
            if let id = shutter {
                attempts -= 1
                let capture = Detection.snapshot(full,grid:data,context:context,requested:requestedNail)
                let usable = capture?.hasReviewDepth == true
                if !usable && attempts > 0 {
                    return ScanFrame(signal:.issue(.sparse),time:stamp,received:received,cm:cm)
                }
                shutter = nil
                self.requestedNail = nil
                return ScanFrame(signal:.issue(.sparse),time:stamp,received:received,cm:cm,
                                 shutter:id,capture:usable ? capture : nil)
            }
            var found: Marks?
            let signal = Detection.inspect(pixels,full:full,grid:data,context:context,requested:requestedNail,
                                           nearest:nearest) { found = $0 }
            var pair = ScanFrame(signal:signal,time:stamp,received:received,cm:cm,located:found)
            if case .sample = signal {
                pair.preview = Detection.square(full,context:context,fraction:NailScan.previewFraction)
            }
            return pair
        }
        publish(frame)
    }

    private func publish(_ frame: ScanFrame) {
        DispatchQueue.main.async { [weak self] in
            guard let self, self.active, self.ready else { return }
            self.scanFrame = frame
        }
    }
}
