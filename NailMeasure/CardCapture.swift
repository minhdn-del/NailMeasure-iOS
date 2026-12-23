import AVFoundation
import UIKit
import Vision
import CoreImage

// Exclusive owner of the ordinary rear camera for the card flow. The preview
// and both outputs are portrait, unmirrored and uncropped, independent of LiDAR.
final class CardCapture: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate,
                         AVCaptureVideoDataOutputSampleBufferDelegate {
    @Published private(set) var running = false
    @Published private(set) var pending = false
    @Published private(set) var error: String?
    @Published private(set) var torch = false
    @Published private(set) var hasTorch = false
    @Published private(set) var aspect = 0.75
    @Published private(set) var observation: CardObservation?
    @Published private(set) var progress = 0.0
    @Published private(set) var image: Data?
    let session = AVCaptureSession()
    private let cameraQueue = DispatchQueue(label:"nails.card.capture",qos:.userInitiated)
    private let analysis = DispatchQueue(label:"nails.card.frames",qos:.userInitiated)
    private let photos = AVCapturePhotoOutput()
    private let video = AVCaptureVideoDataOutput()
    private let context = CIContext(options:[.cacheIntermediates:false])
    // Camera queue
    private var device: AVCaptureDevice?
    private var previousZoom: CGFloat?
    private var captureID: Int64?
    // Frame analysis queue
    private var lastFrame = 0.0
    private var tracking: (UUID,Bool,AVCaptureDevice)?
    // Main queue
    private var active: UUID?
    private var automatic = true
    private var hold = CardHold()
    private var expiry: DispatchWorkItem?

    func open(left: Bool, automatic: Bool) {
        guard active == nil, image == nil else { return }
        let run = UUID()
        self.automatic = automatic
        active = run
        error = nil
        cameraQueue.async { [self] in
            if device == nil { configure() }
            guard let device else { fail("Không mở được camera sau. Hãy chọn ảnh có sẵn."); return }
            setFraming(device)
            analysis.async { [self] in tracking = (run,left,device); lastFrame = 0 }
            if !session.isRunning { session.startRunning() }
            guard session.isRunning else { fail("Camera đang bận. Thử mở lại."); return }
            let supportsTorch = device.hasTorch
            DispatchQueue.main.async { [self] in
                guard active == run else { return }
                hasTorch = supportsTorch
                running = true
            }
        }
    }

    func stop() {
        active = nil
        running = false
        pending = false
        torch = false
        expire()
        cameraQueue.async { [self] in
            captureID = nil
            analysis.async { [self] in tracking = nil }
            if let device, device.isTorchActive {
                try? setTorch(device,on:false)
            }
            if let device, let previousZoom, (try? device.lockForConfiguration()) != nil {
                device.videoZoomFactor = min(device.maxAvailableVideoZoomFactor,max(device.minAvailableVideoZoomFactor,previousZoom))
                device.unlockForConfiguration()
                self.previousZoom = nil
            }
            if session.isRunning { session.stopRunning() }
        }
    }

    func interrupt() {
        guard active != nil, image == nil else { return }
        stop()
        error = "Camera bị gián đoạn. Đưa ứng dụng trở lại rồi thử lại."
    }

    private func configure() {
        guard AVCaptureDevice.authorizationStatus(for:.video) == .authorized,
              let sensor = AVCaptureDevice.default(.builtInWideAngleCamera,for:.video,position:.back),
              let input = try? AVCaptureDeviceInput(device:sensor) else { return }
        session.beginConfiguration()
        defer {
            if device == nil {
                for output in session.outputs { session.removeOutput(output) }
                for input in session.inputs { session.removeInput(input) }
            }
            session.commitConfiguration()
        }
        guard session.canAddInput(input) else { return }
        session.addInput(input)
        guard session.canSetSessionPreset(.photo), session.canAddOutput(photos) else { return }
        session.sessionPreset = .photo
        session.addOutput(photos)
        guard let pc = photos.connection(with:.video), pc.isVideoRotationAngleSupported(90) else { return }
        pc.videoRotationAngle = 90
        if pc.isVideoMirroringSupported { pc.automaticallyAdjustsVideoMirroring = false; pc.isVideoMirrored = false }
        // Sensor tracking is optional. Manual capture remains available.
        if session.canAddOutput(video) {
            session.addOutput(video)
            video.alwaysDiscardsLateVideoFrames = true
            if video.availableVideoPixelFormatTypes.contains(kCVPixelFormatType_420YpCbCr8BiPlanarFullRange) {
                video.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String:kCVPixelFormatType_420YpCbCr8BiPlanarFullRange]
            }
            if let vc = video.connection(with:.video), vc.isVideoRotationAngleSupported(90) {
                vc.videoRotationAngle = 90
                if vc.isVideoMirroringSupported { vc.automaticallyAdjustsVideoMirroring = false; vc.isVideoMirrored = false }
                if vc.isVideoStabilizationSupported { vc.preferredVideoStabilizationMode = .off }
                video.setSampleBufferDelegate(self,queue:analysis)
            } else { session.removeOutput(video) }
        }
        device = sensor
    }

    private func setFraming(_ sensor: AVCaptureDevice) {
        guard (try? sensor.lockForConfiguration()) != nil else { return }
        defer { sensor.unlockForConfiguration() }
        let format = sensor.activeFormat
        let dims = CMVideoFormatDescriptionGetDimensions(format.formatDescription)
        let aspect = Double(min(dims.width,dims.height))/Double(max(1,max(dims.width,dims.height)))
        let zoom = CardLayout.framingZoom(fieldOfView:Double(format.videoFieldOfView),aspect:aspect,
                                          minimumFocusMM:sensor.minimumFocusDistance)
        previousZoom = sensor.videoZoomFactor
        sensor.videoZoomFactor = min(sensor.maxAvailableVideoZoomFactor,max(sensor.minAvailableVideoZoomFactor,CGFloat(zoom)))
        if sensor.isFocusPointOfInterestSupported { sensor.focusPointOfInterest = CGPoint(x:0.61,y:0.5) }
        if sensor.isFocusModeSupported(.continuousAutoFocus) { sensor.focusMode = .continuousAutoFocus }
        if sensor.isExposureModeSupported(.continuousAutoExposure) { sensor.exposureMode = .continuousAutoExposure }
    }

    func setAutomatic(_ value: Bool) {
        automatic = value
        expire()
    }

    private func setTorch(_ device: AVCaptureDevice, on: Bool) throws {
        try device.lockForConfiguration()
        defer { device.unlockForConfiguration() }
        if on { try device.setTorchModeOn(level:0.36) } else { device.torchMode = .off }
    }

    func toggleTorch() {
        guard running, !pending else { return }
        let on = !torch
        expire()
        cameraQueue.async { [self] in
            guard let device, device.isTorchAvailable else { return }
            do {
                try setTorch(device,on:on)
                DispatchQueue.main.async { [self] in if running { torch = on } }
            } catch {
                DispatchQueue.main.async { [self] in hasTorch = false }
            }
        }
    }

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {
        let time = ProcessInfo.processInfo.systemUptime
        guard let (run,left,sensor) = tracking, time-lastFrame >= 0.18,
              let pixels = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        lastFrame = time
        autoreleasepool {
            let raw = CIImage(cvPixelBuffer:pixels)
            let aspect = raw.extent.width/raw.extent.height
            guard (0.5...0.9).contains(aspect) else { return }
            let scale = min(1,840/raw.extent.height)
            let reduced = raw.transformed(by:CGAffineTransform(scaleX:scale,y:scale))
            guard let preview = context.createCGImage(reduced,from:reduced.extent) else { return }
            let handler = VNImageRequestHandler(cgImage:preview,orientation:.up)
            let cards = CardVision.rectangles(handler)
            let layout = CardLayout(left:left,aspect:aspect)
            let issue: CardCue? = CardVision.lighting(pixels) ?? (sensor.isAdjustingFocus ? .focus : nil)
            let hands = CardVision.pose(handler)
            var masks = [Point]()
            // If the palm is out of view, use four separate nail islands as a
            // fallback for alignment only. Never synthesize millimetres from them.
            if !hands.multiple, hands.axes.filter({ $0.finger != 0 }).count < 4, issue == nil,
               let quad = cards.min(by:{layout.cost($0) < layout.cost($1)}),
               let plane = CardPlane(quad,aspect:aspect),
               let regions = try? Detection.regions(preview,axes:hands.axes,closeUp:false) {
                let candidates = plane.suggestions(regions,left:left)
                masks = candidates.compactMap { $0?.marks.center }
            }
            let frame = CardObservation.inspect(layout,rectangles:cards,axes:hands.axes,masks:masks,
                                                multiple:hands.multiple,quality:issue,at:time)
            DispatchQueue.main.async { [weak self] in self?.receive(frame,aspect:aspect,run:run) }
        }
    }

    private func expire() {
        expiry?.cancel()
        expiry = nil
        hold = CardHold()
        observation = nil
        progress = 0
    }

    private func receive(_ frame: CardObservation, aspect: Double, run: UUID) {
        guard active == run, running, !pending else { return }
        let now = ProcessInfo.processInfo.systemUptime
        guard now-frame.time <= 0.6 else { expire(); return }
        if abs(self.aspect-aspect) > 0.001 { self.aspect = aspect; expire() }
        observation = frame
        let fire = hold.update(frame,now:now,automatic:automatic)
        progress = hold.progress
        expiry?.cancel()
        let work = DispatchWorkItem { [weak self] in self?.expire() }
        expiry = work
        DispatchQueue.main.asyncAfter(deadline:.now()+0.70,execute:work)
        if fire { capture() }
    }

    func capture() {
        guard running, !pending, image == nil else { return }
        pending = true
        expiry?.cancel()
        cameraQueue.async { [self] in
            guard session.isRunning, captureID == nil else { return }
            let settings = AVCapturePhotoSettings()
            settings.flashMode = .off
            captureID = settings.uniqueID
            photos.capturePhoto(with:settings,delegate:self)
        }
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        let id = photo.resolvedSettings.uniqueID
        let data = error == nil ? photo.fileDataRepresentation() : nil
        cameraQueue.async { [self] in
            guard captureID == id else { return }
            captureID = nil
            guard let data else { fail("Không đọc được ảnh. Vui lòng thử lại."); return }
            DispatchQueue.main.async { [self] in
                guard pending, active != nil else { return }
                image = data
                stop()
            }
        }
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishCaptureFor settings: AVCaptureResolvedPhotoSettings,
                     error: Error?) {
        guard error != nil else { return }
        cameraQueue.async { [self] in
            guard captureID == settings.uniqueID else { return }
            captureID = nil
            fail("Chụp chưa thành công. Vui lòng thử lại.")
        }
    }

    private func fail(_ text: String) {
        DispatchQueue.main.async { [self] in
            guard active != nil else { return }
            stop()
            error = text
        }
    }
}
