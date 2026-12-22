import AVFoundation
import Vision
import SwiftUI

private enum EyeSample {
    case value(Double), searching, angle, range, unstable, unsupported
}

@MainActor
final class EyeParallaxService: ObservableObject {
    @Published private(set) var hint = "Đang tìm mắt"
    @Published private(set) var distance: Double?
    private var time = 0.0
    private var token = UUID()
    private var camera: FrontLens?
    private var timeout: Task<Void, Never>?
    private var enabled = false
    private var simulated = false

    func reading(defaultMM: Double) -> EyeReading {
        let now = ProcessInfo.processInfo.systemUptime
        return EyeFilter.reading(distance: distance, timestamp: simulated ? now : time, now: now,
                          enabled: enabled, fallback: defaultMM, simulated: simulated)
    }

    func start(ipd: Double) {
        guard !enabled else { return }
        enabled = true
        let current = token
        hint = "Đang tìm mắt"
        #if targetEnvironment(simulator)
        if CommandLine.arguments.contains("--optics-fixture") {
            simulated = true
            distance = 300
            time = ProcessInfo.processInfo.systemUptime
            hint = "Mô phỏng"
        } else {
            hint = "Không có camera trước"
        }
        #else
        Task { [weak self] in
            let status = AVCaptureDevice.authorizationStatus(for: .video)
            let allowed: Bool
            if status == .notDetermined {
                allowed = await AVCaptureDevice.requestAccess(for: .video)
            } else { allowed = status == .authorized }
            guard let self, current == self.token, self.enabled else { return }
            guard allowed else { self.hint = "Chưa cấp quyền camera"; return }
            let camera = FrontLens(ipd: ipd) { [weak self] sample, at in
                DispatchQueue.main.async {
                    guard let self, current == self.token else { return }
                    self.accept(sample, at: at)
                }
            }
            self.camera = camera
            camera.open()
        }
        #endif
    }

    func stop() {
        token = UUID()
        timeout?.cancel()
        timeout = nil
        camera?.stop()
        camera = nil
        enabled = false
        distance = nil
        simulated = false
    }

    private func accept(_ sample: EyeSample, at timestamp: Double) {
        timeout?.cancel()
        time = timestamp
        switch sample {
        case .value(let mm):
            distance = mm
            hint = "Mắt"
            timeout = Task { [weak self] in
                try? await Task.sleep(for: .milliseconds(800))
                guard !Task.isCancelled else { return }
                self?.distance = nil
                self?.hint = "Mất tín hiệu"
            }
            return
        case .angle: hint = "Nhìn thẳng xuống"
        case .searching: hint = "Để thoáng camera trước"
        case .range: hint = "Giữ mắt cách 20–50 cm"
        case .unstable: hint = "Giữ đầu ổn định"
        case .unsupported: hint = "Camera chưa sẵn sàng"
        }
        distance = nil
    }
}

// Session, output callbacks and the rolling filter stay on a single serial queue.
// Never retain or publish the face, landmarks or image buffers.
private final class FrontLens: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate {
    private static let queue = DispatchQueue(label: "nails.eye.camera", qos: .userInitiated)
    private let ipd: Double
    private let receive: (EyeSample,TimeInterval) -> Void
    private let session = AVCaptureSession()
    private let output = AVCaptureVideoDataOutput()
    private var filter = EyeFilter()
    private var previous = 0.0
    private var active = false

    init(ipd: Double, receive: @escaping (EyeSample,TimeInterval) -> Void) {
        self.ipd = ipd
        self.receive = receive
    }

    func open() {
        Self.queue.async { [self] in
            guard configure() else {
                receive(.unsupported, ProcessInfo.processInfo.systemUptime)
                return
            }
            session.startRunning()
            active = session.isRunning
            if !active { receive(.unsupported, ProcessInfo.processInfo.systemUptime) }
        }
    }
    func stop() {
        Self.queue.async { [self] in
            active = false
            output.setSampleBufferDelegate(nil, queue: nil)
            if session.isRunning { session.stopRunning() }
        }
    }

    private func configure() -> Bool {
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front),
              let input = try? AVCaptureDeviceInput(device: device), session.canAddInput(input) else { return false }
        session.beginConfiguration()
        defer { session.commitConfiguration() }
        session.addInput(input)
        if session.canSetSessionPreset(.hd1280x720) { session.sessionPreset = .hd1280x720 }
        output.alwaysDiscardsLateVideoFrames = true
        guard session.canAddOutput(output) else { return false }
        session.addOutput(output)
        guard let connection = output.connection(with: .video),
              connection.isCameraIntrinsicMatrixDeliverySupported else { return false }
        if connection.isVideoStabilizationSupported { connection.preferredVideoStabilizationMode = .off }
        if connection.isVideoMirroringSupported {
            connection.automaticallyAdjustsVideoMirroring = false
            connection.isVideoMirrored = false
        }
        // Keep native sensor buffers. Vision applies the portrait transform.
        guard connection.isVideoRotationAngleSupported(0) else { return false }
        connection.videoRotationAngle = 0
        connection.isCameraIntrinsicMatrixDeliveryEnabled = true
        output.setSampleBufferDelegate(self, queue: Self.queue)
        return true
    }

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {
        let now = ProcessInfo.processInfo.systemUptime
        guard active, now-previous >= 0.14 else { return }
        previous = now
        let sample = observe(sampleBuffer)
        if case .value(let raw) = sample {
            let value = filter.add(raw, at: now)
            receive(value.map(EyeSample.value) ?? .unstable, now)
        } else {
            filter = EyeFilter()
            receive(sample, now)
        }
    }

    private func observe(_ sample: CMSampleBuffer) -> EyeSample {
        guard let image = CMSampleBufferGetImageBuffer(sample),
              let data = CMGetAttachment(sample, key: kCMSampleBufferAttachmentKey_CameraIntrinsicMatrix,
                                         attachmentModeOut: nil) as? Data,
              data.count >= MemoryLayout<simd_float3x3>.size else { return .unsupported }
        let matrix = data.withUnsafeBytes { $0.loadUnaligned(as: simd_float3x3.self) }
        let fx = Double(matrix.columns.0.x), fy = Double(matrix.columns.1.y)
        guard fx > 0, fy > 0, fx.isFinite, fy.isFinite else { return .unsupported }
        let request = VNDetectFaceLandmarksRequest()
        do {
            try VNImageRequestHandler(cvPixelBuffer: image, orientation: .leftMirrored, options: [:]).perform([request])
        } catch { return .unsupported }
        guard let faces = request.results, faces.count == 1, let face = faces.first,
              face.confidence >= 0.7, let marks = face.landmarks else { return .searching }
        guard let yaw = face.yaw?.doubleValue, let pitch = face.pitch?.doubleValue,
              abs(yaw) <= .pi/12, abs(pitch) <= .pi/12 else { return .angle }
        let size = CGSize(width: CVPixelBufferGetHeight(image), height: CVPixelBufferGetWidth(image))
        func center(_ region: VNFaceLandmarkRegion2D?) -> CGPoint? {
            guard let points = region?.pointsInImage(imageSize: size), !points.isEmpty else { return nil }
            let total = points.reduce(CGPoint.zero) { CGPoint(x: $0.x+$1.x, y: $0.y+$1.y) }
            return CGPoint(x: total.x/CGFloat(points.count), y: total.y/CGFloat(points.count))
        }
        let pupils = (center(marks.leftPupil),center(marks.rightPupil))
        let both = pupils.0 != nil && pupils.1 != nil
        guard let left = both ? pupils.0 : center(marks.leftEye),
              let right = both ? pupils.1 : center(marks.rightEye) else { return .searching }
        // Portrait x corresponds to sensor y. Normalize both axes before computing separation.
        let separation = hypot(Double(left.x-right.x), Double(left.y-right.y)*fy/fx)
        guard let mm = EyeFilter.distance(focalPixels: fy, separationPixels: separation, ipd: ipd,
                                          yaw: yaw, pitch: pitch) else { return .range }
        return .value(mm)
    }
}
