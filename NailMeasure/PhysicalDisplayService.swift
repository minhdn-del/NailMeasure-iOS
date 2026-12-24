import SwiftUI
import CoreMotion

@MainActor
final class PhysicalDisplayService: ObservableObject {
    @Published private(set) var display: PhysicalDisplay?
    @Published private(set) var tilted = false
    @Published private(set) var motionUnavailable = false
    let engine: NailSizingEngine?
    let catalog: PPICatalog?
    private weak var screen: UIScreen?
    private var original: CGFloat?
    private let motion = CMMotionManager()

    init() {
        func data(_ name: String) throws -> Data {
            guard let url = Bundle.main.url(forResource: name, withExtension: "json") else {
                throw CocoaError(.fileNoSuchFile)
            }
            return try Data(contentsOf: url)
        }
        engine = try? NailSizingEngine.load(data("nail_size_charts"))
        catalog = try? JSONDecoder().decode(PPICatalog.self, from: data("device_ppi_db"))
    }

    func attach(_ current: UIScreen) {
        guard let catalog else { return }
        if screen !== current { stop() }
        screen = current
        #if targetEnvironment(simulator)
        let model = "Simulator"
        #else
        var info = utsname()
        uname(&info)
        let model = withUnsafeBytes(of: info.machine) {
            String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self)
        }
        #endif
        var d = catalog.display(model: model, points: current.bounds.width, pixels: current.nativeBounds.width)
        #if targetEnvironment(simulator)
        d = PhysicalDisplay(model: model, points: d.points, pixels: d.pixels, ppi: 460, revision: "simulated")
        #endif
        d.override = UserDefaults.standard.object(forKey: d.key) as? Double
        if d != display { display = d }
    }

    func calibrate(_ value: Double?, for key: String) {
        guard var d = display, key == d.key else { return }
        d.override = value
        guard value == nil || d.pointsPerMM != nil else { return }
        UserDefaults.standard.set(value, forKey: key)
        display = d
    }

    func start(bright: Bool) {
        if bright, let screen, original == nil {
            original = screen.brightness
            screen.brightness = max(screen.brightness, 0.95)
        } else if !bright { restore() }
        guard !motion.isDeviceMotionActive else { return }
        motionUnavailable = !motion.isDeviceMotionAvailable
        guard !motionUnavailable else { return }
        motion.deviceMotionUpdateInterval = 0.2
        motion.startDeviceMotionUpdates(to: .main) { [weak self] sample, _ in
            let z = sample?.gravity.z
            Task { @MainActor [weak self] in
                guard let self, self.motion.isDeviceMotionActive else { return }
                guard let z else { self.motionUnavailable = true; return }
                let warn = -z < cos(15.0 * .pi / 180)
                if self.tilted != warn { self.tilted = warn }
            }
        }
    }

    private func restore() {
        if let original { screen?.brightness = original }
        original = nil
    }

    func stop() {
        motion.stopDeviceMotionUpdates()
        restore()
        tilted = false
    }
}

struct ScreenReader: UIViewRepresentable {
    let service: PhysicalDisplayService
    final class Probe: UIView {
        weak var service: PhysicalDisplayService?
        override func layoutSubviews() {
            super.layoutSubviews()
            refresh()
        }
        override func didMoveToWindow() {
            super.didMoveToWindow()
            refresh()
        }
        private func refresh() {
            DispatchQueue.main.async { [weak self] in
                guard let self, let screen = self.window?.windowScene?.screen else { return }
                self.service?.attach(screen)
            }
        }
    }
    func makeUIView(context: Context) -> Probe {
        let view = Probe()
        view.service = service
        return view
    }
    func updateUIView(_ uiView: Probe, context: Context) {}
}

struct RulerCalibration: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var service: PhysicalDisplayService
    let display: PhysicalDisplay
    @State private var span = 0.0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    Text("Đặt thước thật lên kính. Căn tâm hai vạch ngoài với mốc 0 và 50 mm. Kiểm tra lại cả đoạn 10 mm.")
                        .frame(maxWidth: 360).padding(.horizontal, 16)
                    ruler
                    HStack {
                        Button { adjust(-0.5) } label: { Image(systemName: "minus.circle").frame(width: 48, height: 48) }
                            .accessibilityLabel("Thu thước")
                        Text("Chỉnh độ dài").font(.headline)
                        Button { adjust(0.5) } label: { Image(systemName: "plus.circle").frame(width: 48, height: 48) }
                            .accessibilityLabel("Kéo dài thước")
                    }.font(.title2)
                    Text("\(display.model) • \(Int(display.points)) pt / \(Int(display.pixels)) px")
                    Text(display.override != nil ? "Đang dùng thước tự chỉnh" :
                            display.ppi.map { "Theo thông số máy • \(Int($0)) ppi" } ?? "Chưa biết mật độ màn hình. Cần thước thật để hiệu chuẩn.")
                        .font(.subheadline).foregroundStyle(.secondary)
                    Button("Lưu theo thước thật") {
                        service.calibrate(span / 50, for: display.key)
                        dismiss()
                    }.buttonStyle(StudioButton()).padding(.horizontal, 20).accessibilityIdentifier("applyScale").disabled(span == 0 || display.key != service.display?.key)
                    if display.override != nil {
                        Button("Xóa hiệu chỉnh") {
                            service.calibrate(nil, for: display.key)
                            dismiss()
                        }
                    }
                }.padding(.vertical, 20).multilineTextAlignment(.center)
            }
            .navigationTitle("Kiểm tra thước").navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("Đóng") { dismiss() }.accessibilityIdentifier("closeRuler") }
            .onAppear { span = (display.pointsPerMM ?? 6) * 50 }
        }
    }
    private func adjust(_ delta: Double) {
        span = min(min(450,display.points-4),max(200,span+delta))
    }
    private var ruler: some View {
        Canvas { context, size in
            let x0 = (size.width - span)/2
            for tick in 0...50 {
                let x = x0 + Double(tick) * span/50
                let major = tick%10 == 0
                let height: CGFloat = major ? 72 : (tick%5 == 0 ? 40 : 21)
                context.fill(Path(CGRect(x: x-0.5, y: 15, width: 1, height: height)),
                             with: .color(major ? .nailMint : .white))
                if major {
                    context.draw(Text("\(tick)").font(.footnote.monospacedDigit()),
                                 at: CGPoint(x: min(size.width-12,max(12,x)), y: 108))
                }
            }
        }.frame(maxWidth: .infinity).frame(height: 128).background(Color.nailInk)
    }
}
