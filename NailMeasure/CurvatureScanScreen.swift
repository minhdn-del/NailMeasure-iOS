import SwiftUI
import PhotosUI
import AVFoundation
import CoreMotion

/// How far the phone leans from upright while its back camera looks along a finger.
@MainActor
final class PhoneLevel: ObservableObject {
    // Whole degrees, above zero when the lens looks down. Unknown on a device without motion
    // sensors and in the Simulator.
    @Published private(set) var pitch: Double?
    var lean: Double? { pitch.map(abs) }
    private let motion = CMMotionManager()

    func start() {
        guard motion.isDeviceMotionAvailable, !motion.isDeviceMotionActive else { return }
        motion.deviceMotionUpdateInterval = 0.2
        motion.startDeviceMotionUpdates(to: .main) { [weak self] sample, _ in
            let z = sample?.gravity.z
            Task { @MainActor [weak self] in
                guard let self, self.motion.isDeviceMotionActive, let z else { return }
                let now = ArchProfile.pitch(gravity: z).rounded()
                if self.pitch != now { self.pitch = now }
            }
        }
    }

    func stop() {
        motion.stopDeviceMotionUpdates()
        pitch = nil
    }
}

struct NailPhotoCamera: View {
    let target: Int
    /// The photo, and how far the lens looked down (+) or up (-) when it was taken.
    let finish: (UIImage?, Double?) -> Void
    @StateObject private var camera = Camera(arch:true)
    @StateObject private var tilt = PhoneLevel()
    @StateObject private var audio = ScanVoice()
    @AppStorage("scanVoice") private var voice = true
    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var reduced
    @AppStorage("studio.haptics") private var haptics = true
    @State private var hold = CaptureHold()
    @State private var fraction = 0.0
    @State private var hint = "Căn vòm móng theo nét đứt"
    @State private var automatic = true
    private var canShoot: Bool {
        phase == .active && camera.ready && !camera.busy && camera.error == nil && camera.archImage == nil
    }
    // Looking down on the nail lowers its curve, so the shutter waits for an upright phone.
    @State private var leaning = false
    private var symbol: String {
        if camera.busy { return "camera.aperture" }
        if leaning { return "level" }
        return fraction > 0 ? "checkmark.circle.fill" : "viewfinder"
    }
    private var title: String {
        if camera.busy { return "Đang chụp…" }
        return leaning ? "Dựng máy thẳng đứng" : hint
    }
    private var detail: String {
        if leaning, let pitch = tilt.pitch {
            // Which way to bring it back is half the correction.
            return (pitch > 0 ? "Ống kính đang chúi xuống " : "Ống kính đang ngửa lên ") + "\(Int(abs(pitch)))°"
        }
        return "Hạ máy đến khi không còn thấy mặt móng"
    }

    private func viewfinder(_ side: CGFloat) -> some View {
        let lit = fraction > 0
        return ZStack {
            Color.black
            if camera.ready {
                LivePreview(session:camera.session,fill:true).scaleEffect(1/Camera.archFraction)
                Path { path in
                    path.move(to:CGPoint(x:side*0.28,y:side*0.55))
                    path.addQuadCurve(to:CGPoint(x:side*0.72,y:side*0.55),
                                      control:CGPoint(x:side/2,y:side*0.31))
                }.stroke(lit ? Color.nailMint : .white,
                         style:StrokeStyle(lineWidth:3,lineCap:.round,dash:[7,5]))
            }
            if let issue = camera.error {
                VStack {
                    Text(issue)
                    Button("Thử lại") { camera.open() }.buttonStyle(StudioButton())
                }.padding().background(.black.opacity(0.8))
            } else if !camera.ready || camera.busy { ProgressView().tint(.white) }
        }
        .viewfinderFrame(side,lit:lit)
        .overlay(alignment:.topLeading) {
            // The same chip as the distance on the scanner. The bright band is the upright range.
            if let lean = tilt.lean, camera.ready {
                GaugeChip(text:"Nghiêng \(Int(lean))°",value:lean,place:lean/40,
                          band:0...ArchProfile.steady/40,good:!leaning)
                    .studioGlass(in:Capsule(),fallback:.black.opacity(0.60)).padding(14)
            }
        }
        .animation(reduced ? nil : .easeOut(duration:0.16),value:lit)
    }

    private var status: some View {
        VStack(spacing:6) {
            HStack(alignment:.firstTextBaseline,spacing:9) {
                Image(systemName:symbol).font(.title3.weight(.semibold))
                    .foregroundStyle(leaning ? Color.orange : (fraction > 0 ? Color.nailMint : Color.white))
                    .contentTransition(.symbolEffect(.replace)).accessibilityHidden(true)
                Text(title).font(.title2.bold())
                    .fixedSize(horizontal:false,vertical:true)
            }
            Text(detail)
                .font(.callout).foregroundStyle(.white.opacity(0.8)).fixedSize(horizontal:false,vertical:true)
                .frame(minHeight:22)
        }
        .padding(.horizontal,8).accessibilityElement(children:.combine)
        .animation(reduced ? nil : .snappy(duration:0.22),value:title)
    }

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width-34,max(185,proxy.size.height*0.52))
            ScrollView {
                VStack(spacing:12) {
                    HStack(spacing:8) {
                        Button { finish(nil,nil) } label: { RoundGlyph(name:"xmark") }
                            .buttonStyle(.plain).accessibilityLabel("Đóng")
                        FingerBanner(target:target,note:"Chụp vòm móng").frame(maxWidth:.infinity)
                        // The same switch, in the same place, as on the scanner.
                        Button { voice.toggle() } label: {
                            RoundGlyph(name:voice ? "speaker.wave.2.fill" : "speaker.slash.fill")
                        }.buttonStyle(.plain)
                            .accessibilityLabel(voice ? "Tắt hướng dẫn bằng giọng nói" : "Bật hướng dẫn bằng giọng nói")
                    }
                    viewfinder(side)
                    if automatic && camera.canTrack {
                        HStack(spacing:10) {
                            Text("Tự chụp").font(.footnote.bold()).foregroundStyle(.secondary)
                            CaptureMeter(value:fraction)
                        }.frame(width:side-12)
                    }
                    status
                    Button { camera.capture(filtered:false) } label: {
                        Label("Chụp ngay",systemImage:"camera.fill")
                    }.buttonStyle(StudioButton()).disabled(!canShoot)
                    if camera.canTrack {
                        Toggle("Tự chụp khi giữ yên",isOn:$automatic).tint(.nailMint)
                    }
                }.padding(16).frame(maxWidth:.infinity,minHeight:proxy.size.height)
            }
        }
        .multilineTextAlignment(.center).foregroundStyle(.white).background(StudioBackground())
        .preferredColorScheme(.dark)
        .onChange(of:phase,initial:true) { _,state in
            hold = CaptureHold()
            fraction = 0
            if state == .active { camera.open(); tilt.start() } else { camera.stop(); tilt.stop() }
        }
        .onDisappear { camera.stop(); tilt.stop(); audio.stop() }
        .task(id:title) {
            // A prompt that stays is spoken once. One that flickers past is not.
            let text = title
            do { try await Task.sleep(for:.milliseconds(650)) } catch { return }
            if text == title, phase == .active { audio.say(text,enabled:voice) }
        }
        .onChange(of:voice) { _,enabled in if !enabled { audio.stop() } }
        .onChange(of:tilt.lean) { _,lean in leaning = ArchProfile.leaning(lean,was:leaning) }
        .onChange(of:leaning) { _,_ in hold = CaptureHold(); fraction = 0 }
        .onChange(of:automatic) { _,_ in hold = CaptureHold(); fraction = 0 }
        .onChange(of:camera.archImage) { _,image in if let image { finish(image,tilt.pitch) } }
        .task(id:camera.archFrame?.time) {
            guard canShoot, let frame = camera.archFrame else { return }
            let fresh = ProcessInfo.processInfo.systemUptime-frame.time < 0.5
            let contour = fresh && automatic && !leaning ? frame.contour : nil
            fraction = hold.update(center:contour?.center,width:contour?.span ?? 0,at:frame.time)
            hint = frame.issue?.message(for:NailTarget.all[target]) ??
                (contour == nil ? "Căn vòm móng theo nét đứt" : "Giữ yên để tự chụp")
            if fraction >= 1 { camera.capture(filtered:false); return }
            do { try await Task.sleep(for:.milliseconds(540)) } catch { return }
            if !Task.isCancelled { hold = CaptureHold(); fraction = 0; hint = "Căn vòm móng theo nét đứt" }
        }
        .sensoryFeedback(.selection,trigger:fraction > 0) { _,started in started && haptics }
    }
}

/// Where a photographed curve lies among the three drawings, like the distance strip of the scanner.
struct ArchGauge: View {
    let level: Double
    // Name and level of each drawing, flattest first.
    let marks: [(name: String, level: Double)]
    let warn: Bool
    // Larger type leaves no room for names under the ticks.
    var named = true
    var body: some View {
        Canvas { ctx, size in
            guard let first = marks.first?.level, let last = marks.last?.level, last > first else { return }
            // One and a half steps of room on either side. A curve further out stops at the end.
            let step = (last - first) / 2
            let low = first - 1.5*step, span = last - first + 3*step
            func x(_ value: Double) -> CGFloat { size.width * CGFloat(min(1, max(0, (value - low) / span))) }
            ctx.fill(Path(roundedRect: CGRect(x: 0, y: 7, width: size.width, height: 5), cornerRadius: 2.5),
                     with: .color(.white.opacity(0.22)))
            ctx.fill(Path(roundedRect: CGRect(x: x(first), y: 7, width: x(last) - x(first), height: 5), cornerRadius: 2.5),
                     with: .color(.white.opacity(0.6)))
            for mark in marks {
                let place = x(mark.level)
                ctx.fill(Path(CGRect(x: place - 0.75, y: 3, width: 1.5, height: 13)), with: .color(.white.opacity(0.9)))
                if named {
                    let label: Text = Text(mark.name).font(.caption2.weight(.semibold))
                        .foregroundStyle(Color.white.opacity(0.75))
                    ctx.draw(label, at: CGPoint(x: place, y: 27))
                }
            }
            let dot = CGRect(x: x(level) - 6, y: 3.5, width: 12, height: 12)
            ctx.fill(Path(ellipseIn: dot), with: .color(warn ? .orange : .nailMint))
            ctx.stroke(Path(ellipseIn: dot), with: .color(.black.opacity(0.7)), lineWidth: 1.5)
        }
        .frame(height: named ? 36 : 20).accessibilityHidden(true)
    }
}

struct CurvatureScanScreen: View {
    let target: Int
    let flat: Double
    // Compares a photographed curve with the three drawings. A record under older rules has none.
    var engine: NailSizingEngine?
    // Part of a pass over several fingers: where this one stands, and how to go on to the next.
    var step: (number: Int, count: Int)?
    var next: (() -> Void)?
    /// The ratio, and how it was read from a photo. The practice picture has no such notes.
    let apply: (Double, ArchLook?) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduced
    @Environment(\.dynamicTypeSize) private var type
    @State private var photo: UIImage?
    @State private var selection: PhotosPickerItem?
    @State private var camera = false
    @State private var message: String?
    @State private var loading = false
    @State private var marking = false
    @State private var zoom = 1.0
    @State private var pan = CGSize.zero
    @GestureState private var drag = CGSize.zero
    @State private var points: [CGPoint] = []
    @State private var selected = 0
    @State private var demo = false
    // A curve that already drew one warning.
    @State private var doubt: Double?
    @State private var ticks = 0
    @State private var alarm = 0
    @AppStorage("studio.haptics") private var haptics = true

    // The cut of the photo under the viewport, and the edge found on it between the first two marks.
    @State private var cut: ArchTrace.Pixels?
    // Counts up whenever the part of the photo under the marks changes.
    @State private var framing = 0
    @State private var cutFailed = false
    @State private var trace: ArchTrace?
    @State private var refusal: ArchTrace.Issue?
    // The person places the third mark. The edge through all three is followed, and where none
    // shows the circle through them is used, as on the practice picture.
    @State private var manual = false
    @State private var pinned: ArchTrace?
    // Notes for the record and for a field trial: when this photo arrived, and how the lens stood.
    @State private var began = ProcessInfo.processInfo.systemUptime
    @State private var captureLean: Double?
    @State private var noted = false
    @AppStorage(TrialLog.key) private var trial = false

    /// On a photo the edge is followed between two marks. The third mark is the way out when that fails.
    private var traced: Bool { photo != nil && !manual }
    private var wanted: Int { traced ? 2 : 3 }
    private var circle: Double? { try? ArchProfile.ratio(points) }
    private var alpha: Double? { traced ? trace?.alpha : (pinned?.alpha ?? circle) }
    private var level: Double? { alpha.flatMap { engine?.level(alpha: $0, finger: target % 5) } }
    private var unusual: Bool { alpha.map { engine?.unusual(alpha: $0, finger: target % 5) ?? false } ?? false }
    private var doubtful: Bool {
        guard unusual, let doubt, let alpha else { return false }
        return abs(doubt - alpha) < 0.004
    }

    var body: some View {
        GeometryReader { proxy in
            // On a short phone the photo gives way, so the buttons under it stay in view.
            let side = min(proxy.size.width-32, max(245, min(proxy.size.height*0.50, proxy.size.height-392)))
            ScrollView {
                VStack(spacing: 12) {
                    top
                    if photo != nil || demo {
                        viewport(side: side)
                        if marking { markers(side: side) } else { adjustments }
                    } else {
                        instructions
                    }
                }.padding(.horizontal, 16).padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
            }.scrollBounceBehavior(.basedOnSize)
        }
        .background(StudioBackground())
        .fullScreenCover(isPresented: $camera) {
            NailPhotoCamera(target: target) { image, lean in
                camera = false
                // Framed as it was in the viewfinder, so the marks can go on at once.
                if let image {
                    leave()
                    photo = image; captureLean = lean; zoom = 1/Camera.archFraction; marking = true
                }
            }
        }
        .task(id: selection) {
            guard let selection else { return }
            loading = true
            defer { loading = false }
            guard let data = try? await selection.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else {
                message = "Không đọc được ảnh. Hãy chọn ảnh khác."
                return
            }
            if !Task.isCancelled { leave(); captureLean = nil; photo = image }
        }
        .onAppear {
            // After the first finger the pose is known, so the camera opens at once.
            if let step, step.number > 1, photo == nil, !demo { requestCamera() }
        }
        .onChange(of: points) { _, _ in follow() }
        .onChange(of: manual) { _, _ in follow() }
        .onChange(of: marking) { _, _ in cut = nil; framing += 1; follow() }
        .onChange(of: photo) { _, _ in
            cut = nil; manual = false; noted = false; began = ProcessInfo.processInfo.systemUptime
            framing += 1; follow()
        }
        .onDisappear { leave() }
        .task(id: framing) {
            // A full capture takes a moment to scale down. It is done here, away from the touch
            // that places the second mark.
            guard marking, let photo else { return }
            let zoom = zoom, pan = pan
            let made = await Task.detached(priority: .userInitiated) { Self.cut(photo, zoom: zoom, pan: pan) }.value
            guard !Task.isCancelled else { return }
            cut = made
            cutFailed = made == nil
            follow()
        }
        .preferredColorScheme(.dark).tint(.nailMint)
        .sensoryFeedback(.selection, trigger: points.count) { old, new in haptics && new > old }
        .sensoryFeedback(.selection, trigger: ticks) { _, _ in haptics }
        .sensoryFeedback(.warning, trigger: alarm) { _, _ in haptics }
        .sensoryFeedback(.success, trigger: photo != nil) { _, taken in haptics && taken }
    }

    // The same row as on the scanner and the glass: way out, finger in hand, options.
    private var top: some View {
        HStack(spacing: 8) {
            Button { dismiss() } label: { RoundGlyph(name: "xmark") }
                .buttonStyle(.plain).accessibilityLabel("Đóng").accessibilityIdentifier("closeProfile")
            FingerBanner(target: target, note: step.map { "Vòm · \($0.number)/\($0.count)" } ?? "Đo vòm móng")
                .frame(maxWidth: .infinity)
                .accessibilityIdentifier("archFinger")
            if photo != nil || demo {
                Menu {
                    if marking {
                        Button { reframe() } label: { Label("Phóng và căn lại ảnh", systemImage: "plus.magnifyingglass") }
                    }
                    Button { reset() } label: { Label("Chọn ảnh khác", systemImage: "photo.on.rectangle") }
                    if let next {
                        Button { next() } label: { Label("Bỏ qua ngón này", systemImage: "forward") }
                    }
                } label: { RoundGlyph(name: "ellipsis") }
                    .accessibilityLabel("Tùy chọn ảnh").accessibilityIdentifier("profileOptions")
            } else {
                Color.clear.frame(width: 46, height: 46)
            }
        }
    }

    private var instructions: some View {
        VStack(spacing: 14) {
            // Two drawings say what three sentences said: where everything stands, and what the lens must see.
            ArchSetup().frame(width: 280, height: 104)
            VStack(spacing: 4) {
                Text("Chụp ngang đầu móng").font(.title2.bold())
                Text("Tay trên mép bàn · Máy dựng đứng · Ống kính ngang đầu ngón")
                    .font(.subheadline).foregroundStyle(.white.opacity(0.72))
            }
            HStack(spacing: 10) {
                sight(false, "Chỉ thấy mép móng")
                sight(true, "Thấy mặt móng · hạ máy")
            }.frame(maxWidth: 360)
            Button { requestCamera() } label: {
                Label("Chụp đầu móng", systemImage: "camera")
            }.buttonStyle(StudioButton()).accessibilityIdentifier("captureProfile")
            PhotosPicker(selection: $selection, matching: .images) {
                Label("Chọn ảnh có sẵn", systemImage: "photo")
                    .frame(minHeight: 44)
            }
            #if targetEnvironment(simulator)
            if CommandLine.arguments.contains("--optics-fixture") {
                Button("Mẫu mô phỏng") { demo = true }.accessibilityIdentifier("loadProfileFixture")
                Button("Ảnh mô phỏng") { photo = Self.drawnPhoto() }.accessibilityIdentifier("loadProfilePhoto")
                Button("Ảnh thấy mặt móng") { photo = Self.drawnPhoto(face: true) }.accessibilityIdentifier("loadProfileFace")
            }
            #endif
            if let next {
                // A finger left out keeps the drawing chosen for the hand.
                Button("Bỏ qua ngón này") { next() }.frame(minHeight: 44).accessibilityIdentifier("skipProfile")
            }
            if loading { ProgressView() }
            if let message { Text(message).foregroundStyle(.orange) }
            Text(trial ? "Đang ghi nhật ký thử: phần ảnh quanh mốc được giữ trong máy." : "Chỉ lưu tỉ lệ vòm, không lưu ảnh.")
                .font(.footnote).foregroundStyle(.secondary).accessibilityIdentifier("archPrivacy")
        }.multilineTextAlignment(.center).disabled(loading)
    }

    private func sight(_ face: Bool, _ text: String) -> some View {
        VStack(spacing: 6) {
            ArchSight(face: face).frame(height: 56)
            Label(text, systemImage: face ? "xmark" : "checkmark")
                .font(.caption.weight(.semibold)).foregroundStyle(face ? Color.orange : Color.nailMint)
                .lineLimit(1).minimumScaleFactor(0.8)
        }
        .padding(10).frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func requestCamera() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera),
              UIImagePickerController.isCameraDeviceAvailable(.rear) else {
            message = "Camera sau không khả dụng. Bạn có thể chọn ảnh có sẵn."
            return
        }
        Task {
            if await AVCaptureDevice.requestAccess(for: .video) {
                camera = true
            } else {
                message = "Chưa có quyền camera. Chọn ảnh có sẵn hoặc bật quyền trong Cài đặt."
            }
        }
    }

    private func imageLayer(side: CGFloat) -> some View {
        Group {
            if let photo {
                Image(uiImage: photo).resizable().scaledToFill()
            } else {
                ProfileDiagram()
            }
        }
        .frame(width: side, height: side)
        .scaleEffect(zoom)
        .offset(x: (pan.width+drag.width)*side, y: (pan.height+drag.height)*side)
    }

    // Reuse the displayed crop and its exact transforms so picked points and the reticle agree.
    private func loupe(_ point: CGPoint, side: CGFloat) -> some View {
        let diameter = min(108, side * 0.32)
        return imageLayer(side: side)
            .offset(x: (0.5-point.x)*side, y: (0.5-point.y)*side)
            .scaleEffect(2.5)
            .frame(width: diameter, height: diameter)
            .background(Color.nailInk)
            .clipShape(Circle())
            .overlay {
                Circle().stroke(.white, lineWidth: 2)
                Image(systemName: "plus").font(.title3.bold()).foregroundStyle(.yellow)
            }
            .position(x: point.x < 0.5 ? side-diameter/2-10 : diameter/2+10,
                      y: point.y < 0.35 ? side-diameter/2-10 : diameter/2+10)
            .allowsHitTesting(false).accessibilityHidden(true)
    }

    private func viewport(side: CGFloat) -> some View {
        ZStack {
            imageLayer(side: side)
            if marking {
                ProfileOverlay(points: $points, selected: $selected, side: side, limit: wanted,
                               outline: (traced ? trace : pinned)?.outline ?? [])
                if let point = points.indices.contains(selected) ? points[selected] : points.last {
                    loupe(point, side: side)
                }
            }
        }
        .background(Color(white: 0.1))
        .viewfinderFrame(side, lit: alpha != nil)
        .animation(reduced ? nil : .easeOut(duration: 0.16), value: alpha != nil)
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 3)
            .updating($drag) { gesture, state, _ in
                state = CGSize(width: gesture.translation.width/side, height: gesture.translation.height/side)
            }.onEnded { gesture in
                pan = limited(CGSize(width: pan.width+gesture.translation.width/side,
                                     height: pan.height+gesture.translation.height/side))
            }, including: marking ? .subviews : .gesture)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Ảnh đầu móng")
        .accessibilityIdentifier("profileImage")
    }

    private func limited(_ offset: CGSize) -> CGSize {
        let s = photo?.size ?? CGSize(width: 1,height: 1)
        let base = max(1,min(s.width,s.height))
        let x = max(0,(s.width/base*zoom-1)/2), y = max(0,(s.height/base*zoom-1)/2)
        return CGSize(width: min(x,max(-x,offset.width)), height: min(y,max(-y,offset.height)))
    }

    private var adjustments: some View {
        VStack(spacing: 12) {
            Text("Phóng ảnh và kéo móng vào giữa khung.").foregroundStyle(.secondary)
            HStack {
                Image(systemName: "minus.magnifyingglass")
                Slider(value: $zoom, in: 1...8).accessibilityLabel("Phóng ảnh")
                Image(systemName: "plus.magnifyingglass")
            }.onChange(of: zoom) { _,_ in pan = limited(pan) }
            Button("Đặt mốc") { marking = true }.buttonStyle(StudioButton())
                .accessibilityIdentifier("markProfile")
        }
    }

    @ViewBuilder private func markers(side: CGFloat) -> some View {
        // The numbers are those beside the marks. Choose one, then step it with the arrows.
        HStack(spacing: 4) {
            ForEach(0..<wanted, id: \.self) { i in
                Button { selected = i } label: {
                    Text("\(i+1)").font(.subheadline.bold()).frame(width: 44, height: 44)
                        .background((i == selected ? Color.nailMint : .white).opacity(i == selected ? 0.24 : 0.07),
                                    in: Circle())
                }
                .buttonStyle(.plain).disabled(i > points.count)
                .accessibilityLabel(["Mốc trái","Mốc phải","Mốc trên"][i])
                .accessibilityAddTraits(i == selected ? .isSelected : [])
            }
            Spacer(minLength: 2)
            nudge("arrow.left", "Sang trái", -1, 0, side)
            nudge("arrow.up", "Lên", 0, -1, side)
            nudge("arrow.down", "Xuống", 0, 1, side)
            nudge("arrow.right", "Sang phải", 1, 0, side)
        }
        if let alpha, let factor = NailSizingEngine.curvatureFactor(height: alpha, chord: 1) {
            reading(alpha, factor)
            Button { confirm(alpha) } label: {
                // The label changes meaning, so it switches at once instead of fading.
                HStack {
                    Text(doubtful ? "Vẫn áp dụng" : "Áp dụng cho ngón này").contentTransition(.identity)
                    Image(systemName: doubtful ? "exclamationmark.triangle" : "checkmark")
                        .contentTransition(.identity)
                }
                .transaction { $0.animation = nil }
                .id(doubtful)
            }.buttonStyle(StudioButton()).accessibilityIdentifier("applyProfile")
            Text(hint).font(.footnote).foregroundStyle(doubtful ? Color.orange : Color.secondary)
                .multilineTextAlignment(.center).accessibilityIdentifier("profileHint")
        } else {
            Text(instruction).foregroundStyle(points.count == wanted ? Color.orange : .white)
                .multilineTextAlignment(.center).accessibilityIdentifier("profileInstruction")
            if stuck {
                // Stopped without a number. The two ways on are buttons, not a line of small print.
                Button { reset() } label: { Label("Chụp ảnh khác", systemImage: "camera") }
                    .buttonStyle(StudioButton()).accessibilityIdentifier("retakeProfile")
                Button("Tự đặt mốc 3") { takeOver(true) }
                    .buttonStyle(QuietButton()).accessibilityIdentifier("profileMode")
            }
        }
        if photo != nil, points.count >= 2, !stuck {
            // The way out when the line misses the edge, and the way back.
            Button(manual ? "Để máy dò lại mép móng" : (trace == nil ? "Tự đặt mốc 3" : "Đường xanh lệch? Tự đặt mốc 3")) { takeOver(!manual) }
                .font(.footnote.weight(.semibold)).frame(minHeight: 44).accessibilityIdentifier("profileMode")
        }
    }

    // The number is read the way the opening is read on the glass, with the three drawings beside it.
    private func reading(_ alpha: Double, _ factor: Double) -> some View {
        let near = level.flatMap { value in engine.map { $0.nearest(value) } }
        let drawings = engine.map { rules in
            Arch.allCases.compactMap { arch in rules.curvature[arch.rawValue].map { (name: arch.short, level: $0) } }
        } ?? []
        let layout = type.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 4)) : AnyLayout(HStackLayout(spacing: 14))
        let length: String = decimalMM(flat*factor) + " mm"
        var caption: String = "Vòm " + mm(alpha)
        if let near { caption += " · gần hình " + near.short }
        return layout {
            VStack(alignment: type.isAccessibilitySize ? .center : .leading, spacing: 0) {
                Text("Cung ước tính").font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
                Text(length).font(.largeTitle.bold())
                    .monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
                    .contentTransition(.numericText(value: flat*factor))
                    .foregroundStyle(doubtful ? Color.orange : Color.white)
                    .animation(reduced ? nil : .snappy(duration: 0.18), value: alpha)
            }
            VStack(spacing: 2) {
                if let level, !type.isAccessibilitySize, drawings.count == Arch.allCases.count {
                    ArchGauge(level: level, marks: drawings, warn: unusual, named: type <= .large)
                }
                Text(caption)
                    .font(.footnote.weight(.medium)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.7)
                    .foregroundStyle(unusual ? Color.orange : Color.secondary)
            }.frame(maxWidth: .infinity)
        }
        .frame(minHeight: 56)
        .accessibilityElement(children: .combine).accessibilityIdentifier("profileReading")
    }

    private func reframe() {
        marking = false
        manual = false
        points = []
        selected = 0
        doubt = nil
    }

    private func confirm(_ alpha: Double) {
        // One question for a curve far from all three drawings. A second tap keeps it.
        if unusual && !doubtful {
            doubt = alpha
            alarm += 1
            return
        }
        if haptics { UINotificationFeedbackGenerator().notificationOccurred(.success) }
        apply(alpha, note(applied: alpha))
        if let next { next() } else { dismiss() }
    }

    /// How the curve in view was read, for the record. Nil for the practice picture and before two marks.
    private func look() -> ArchLook? {
        guard photo != nil, points.count >= 2 else { return nil }
        let line = traced ? trace : pinned
        return ArchLook(reading: traced ? .traced : (pinned != nil ? .pinned : .circle),
                        coverage: line?.coverage, scatter: line?.scatter, circle: circle,
                        refusal: refusal.map { String(describing: $0) }, lean: captureLean, zoom: zoom,
                        seconds: ProcessInfo.processInfo.systemUptime - began,
                        marks: points.flatMap { [Double($0.x), Double($0.y)] }, photo: nil)
    }

    /// Writes this photo into the trial log, once, with the square the edge follower saw.
    @discardableResult private func note(applied: Double?) -> ArchLook? {
        guard var look = look() else { return nil }
        guard trial, !noted else { return look }
        noted = true
        let time = Date()
        let png = cut.flatMap(Self.png)
        if png != nil { look.photo = TrialLog.name(time, target: target) }
        let entry = TrialLog.Entry(time: time, target: target, applied: applied, look: look,
                                   build: Bundle.main.infoDictionary?["CFBundleVersion"] as? String)
        // A full disk costs the trial one line, never the measurement.
        do { try TrialLog().add(entry, png: png) } catch { look.photo = nil }
        return look
    }

    /// A marked photo that is replaced or walked away from still tells a trial why.
    private func leave() { note(applied: nil) }

    /// The tracer looked and gave no line for this photo.
    private var stuck: Bool { traced && photo != nil && points.count == 2 && alpha == nil && refusal != nil }

    private var hint: String {
        if doubtful { return "Khác xa cả ba hình vòm · Xem lại \(traced ? "hai" : "ba") mốc hoặc bấm lần nữa" }
        if traced { return "Đường xanh phải trùng mép trước của móng · Lệch thì kéo mốc 1, 2" }
        return pinned != nil ? "Đường xanh bám mép qua mốc 3 · Lệch thì kéo mốc 3 dọc theo mép"
            : "Kéo từng mốc đến khi đường xanh trùng mép trên của móng"
    }

    /// Finds the upper edge between the first two marks on the part of the photo in view. With a
    /// third mark, finds the edge that passes through it.
    private func follow() {
        pinned = nil
        if manual, marking, points.count == 3, let cut, let circle,
           let line = try? ArchTrace.follow(cut, left: points[0], right: points[1], through: points[2]),
           let round = NailSizingEngine.curvatureFactor(height: circle, chord: 1),
           abs(line.factor/round - 1) <= Self.kinship {
            pinned = line
        }
        guard traced, marking, points.count >= 2, photo != nil else {
            trace = nil
            // Why two marks were not enough stays known while the third is placed.
            if !manual || !marking || photo == nil { refusal = nil }
            return
        }
        guard let cut else {
            // Still being prepared. The task that makes it calls back here.
            trace = nil
            refusal = cutFailed ? .faint : nil
            return
        }
        do {
            trace = try ArchTrace.follow(cut, left: points[0], right: points[1])
            refusal = nil
        } catch {
            trace = nil
            refusal = error as? ArchTrace.Issue ?? .faint
        }
    }

    private func takeOver(_ own: Bool) {
        doubt = nil
        if own, points.count == 2 {
            // With two edges in the photo only the person can say which one is meant, so the third
            // mark is theirs to place. Otherwise it starts on the traced edge, or a fifth of the
            // chord above its middle.
            if refusal != .double {
                let a = points[0], b = points[1]
                let start = trace?.peak ?? CGPoint(x: (a.x+b.x)/2 + (b.y-a.y)*0.2, y: (a.y+b.y)/2 - (b.x-a.x)*0.2)
                points.append(CGPoint(x: min(1,max(0,start.x)), y: min(1,max(0,start.y))))
            }
            selected = 2
        } else if !own {
            if points.count > 2 { points.removeLast(points.count-2) }
            selected = min(selected,1)
        }
        manual = own
    }

    /// An edge through three marks and the circle through the same marks are two readings of one
    /// nail. Further apart than this in length, the followed line has left the nail, and the
    /// circle answers. The person has no other way to overrule a line, so the bound is tight.
    static let kinship = 0.04

    /// The kept square as a picture file, pixel for pixel what the edge follower saw.
    nonisolated private static func png(_ cut: ArchTrace.Pixels) -> Data? {
        guard cut.valid, let provider = CGDataProvider(data: Data(cut.bytes) as CFData),
              let image = CGImage(width: cut.side, height: cut.side, bitsPerComponent: 8, bitsPerPixel: 32,
                                  bytesPerRow: cut.side*4, space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue),
                                  provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
        else { return nil }
        return UIImage(cgImage: image).pngData()
    }

    /// The square of the photo that the viewport shows, as plain colour values for the edge follower.
    nonisolated private static func cut(_ photo: UIImage, zoom: Double, pan: CGSize) -> ArchTrace.Pixels? {
        let n = 320
        var bytes = [UInt8](repeating: 0, count: n*n*4)
        let drawn = bytes.withUnsafeMutableBytes { raw -> Bool in
            guard let ctx = CGContext(data: raw.baseAddress, width: n, height: n, bitsPerComponent: 8, bytesPerRow: n*4,
                                      space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            ctx.interpolationQuality = .high
            // UIKit draws from the top, like the rows of the buffer.
            ctx.translateBy(x: 0, y: CGFloat(n))
            ctx.scaleBy(x: 1, y: -1)
            UIGraphicsPushContext(ctx)
            let s = photo.size, base = max(1,min(s.width,s.height))
            let w = s.width/base*zoom*CGFloat(n), h = s.height/base*zoom*CGFloat(n)
            photo.draw(in: CGRect(x: (0.5+pan.width)*CGFloat(n)-w/2, y: (0.5+pan.height)*CGFloat(n)-h/2, width: w, height: h))
            UIGraphicsPopContext()
            return true
        }
        return drawn ? ArchTrace.Pixels(side: n, bytes: bytes) : nil
    }

    #if targetEnvironment(simulator)
    /// A drawn fingertip, so the edge follower runs end to end without a camera. The nail arches a
    /// fifth of its width, a medium thumb. The far edge of a table crosses behind it just above the
    /// marks, where a tracer that took the first change of colour was led astray. With `face`, the
    /// face of the nail shows over its front edge, and the photo has to be refused.
    private static func drawnPhoto(face: Bool = false) -> UIImage {
        let size = CGSize(width: 900, height: 900)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            UIColor(red: 0.13, green: 0.15, blue: 0.19, alpha: 1).setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            UIColor(red: 0.47, green: 0.38, blue: 0.27, alpha: 1).setFill()
            ctx.fill(CGRect(x: 0, y: 540, width: size.width, height: size.height-540))
            let left = CGPoint(x: 180, y: 558), right = CGPoint(x: 720, y: 558)
            func arch(_ share: CGFloat) -> UIBezierPath {
                let rise = share*(right.x-left.x), radius = (0.25+share*share)/(2*share)*(right.x-left.x)
                let centre = CGPoint(x: 450, y: left.y-rise+radius)
                let path = UIBezierPath()
                path.move(to: left)
                path.addArc(withCenter: centre, radius: radius, startAngle: atan2(left.y-centre.y,left.x-centre.x),
                            endAngle: atan2(right.y-centre.y,right.x-centre.x), clockwise: true)
                return path
            }
            let finger = arch(0.19)
            finger.addLine(to: CGPoint(x: 770, y: 900))
            finger.addLine(to: CGPoint(x: 130, y: 900))
            finger.close()
            UIColor(red: 0.89, green: 0.67, blue: 0.59, alpha: 1).setFill()
            finger.fill()
            if face {
                let plate = arch(0.19)
                plate.append(arch(0.11).reversing())
                plate.close()
                UIColor(red: 0.94, green: 0.55, blue: 0.59, alpha: 1).setFill()
                plate.fill()
            }
        }
    }
    #endif

    private var instruction: String {
        if traced {
            if points.count < 2 { return ["Chạm mép trái, chỗ móng gặp da.", "Chạm mép phải, chỗ móng gặp da."][points.count] }
            return refusal?.rawValue ?? (cut == nil ? "Đang dò mép móng…" : "Kiểm tra lại hai mốc.")
        }
        if points.count < 3 {
            // When the face of the nail shows, its front edge is the lower of the two lines.
            let third = refusal == .double ? "Chạm mép trước của móng, là đường nằm dưới, gần chính giữa."
                : "Chạm mép trên của móng, gần chính giữa."
            return ["Chạm mép trái, chỗ móng gặp da.", "Chạm mép phải, chỗ móng gặp da.", third][points.count]
        }
        do { _ = try ArchProfile.ratio(points) }
        catch let issue as ArchProfile.Issue { return issue.rawValue }
        catch { return "Kiểm tra lại ba điểm." }
        return ""
    }

    private func nudge(_ icon: String, _ name: String, _ x: Double, _ y: Double, _ side: CGFloat) -> some View {
        Button {
            guard points.indices.contains(selected) else { return }
            let p = points[selected]
            // Half a point at a time. The loupe shows the difference.
            points[selected] = CGPoint(x: min(1,max(0,p.x+x/side/2)), y: min(1,max(0,p.y+y/side/2)))
            ticks += 1
        } label: { Image(systemName: icon).frame(width: 44,height: 44) }
            // Holding the arrow keeps stepping, as the plus and minus of the caliper do.
            .buttonRepeatBehavior(.enabled)
            .disabled(!points.indices.contains(selected))
            .accessibilityLabel(name).accessibilityIdentifier("profile-" + icon)
    }

    private func reset() {
        leave()
        photo = nil
        demo = false
        selection = nil
        points = []
        selected = 0
        zoom = 1
        pan = .zero
        marking = false
        message = nil
        doubt = nil
    }
}

private struct ProfileOverlay: View {
    @Binding var points: [CGPoint]
    @Binding var selected: Int
    let side: CGFloat
    // How many marks this picture takes, and the edge the app found between the first two.
    var limit = 3
    var outline: [CGPoint] = []
    @State private var moving: Int?

    var body: some View {
        Canvas { ctx, size in
            let pts = points.map { CGPoint(x: $0.x*size.width, y: $0.y*size.height) }
            if outline.count > 1 {
                var edge = Path()
                edge.addLines(outline.map { CGPoint(x: $0.x*size.width, y: $0.y*size.height) })
                ctx.stroke(edge, with: .color(.black.opacity(0.45)), lineWidth: 4)
                ctx.stroke(edge, with: .color(.nailMint), lineWidth: 2)
            }
            if pts.count >= 2 {
                var chord = Path()
                chord.move(to: pts[0])
                chord.addLine(to: pts[1])
                ctx.stroke(chord, with: .color(.white), style: StrokeStyle(lineWidth: 1, dash: [5,4]))
                let dx = pts[1].x - pts[0].x, dy = pts[1].y - pts[0].y
                let mid = CGPoint(x: (pts[0].x + pts[1].x)/2, y: (pts[0].y + pts[1].y)/2)
                var axis = Path()
                axis.move(to: mid)
                axis.addLine(to: CGPoint(x: mid.x + dy/2, y: mid.y - dx/2))
                // The middle line helps to place a third mark. A traced edge needs none.
                if outline.isEmpty {
                    ctx.stroke(axis, with: .color(.yellow.opacity(0.7)), style: StrokeStyle(lineWidth: 1, dash: [3,4]))
                }
                if let ratio = try? ArchProfile.ratio(points) {
                    let a = pts[0], b = pts[1]
                    let dx = b.x-a.x, dy = b.y-a.y
                    // The circle behind the number. It passes through all three marks.
                    var curve = Path()
                    for i in 0...80 {
                        let u = Double(i)/80
                        let v = ArchProfile.height(ratio, at: u)
                        let p = CGPoint(x: a.x+u*dx+v*dy, y: a.y+u*dy-v*dx)
                        if i == 0 { curve.move(to: p) } else { curve.addLine(to: p) }
                    }
                    ctx.stroke(curve, with: .color(.nailMint), lineWidth: 2)
                }
            }
            for (i,p) in pts.enumerated() {
                let circle = Path(ellipseIn: CGRect(x: p.x-9,y: p.y-9,width: 18,height: 18))
                ctx.stroke(circle, with: .color(.black.opacity(0.8)), lineWidth: 5)
                ctx.stroke(circle, with: .color(i == selected ? .yellow : .nailMint), lineWidth: 2)
                ctx.fill(Path(ellipseIn: CGRect(x: p.x-2,y: p.y-2,width: 4,height: 4)), with: .color(.white))
                // Outside the nail, so the number never covers the edge being marked.
                let aside: CGFloat = i == 0 ? -20 : (i == 1 ? 20 : 0)
                let spot = CGPoint(x: min(side-10,max(10,p.x+aside)), y: max(10,i == 2 ? p.y-21 : p.y))
                ctx.fill(Path(ellipseIn: CGRect(x: spot.x-9,y: spot.y-9,width: 18,height: 18)), with: .color(.black.opacity(0.55)))
                let label: Text = Text("\(i+1)").font(.footnote.bold())
                    .foregroundStyle(i == selected ? Color.yellow : Color.white)
                ctx.draw(label, at: spot)
            }
        }
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 0)
            .onChanged { value in
                if moving == nil {
                    let start = value.startLocation
                    let near = points.indices.filter { i in
                        hypot(points[i].x*side-start.x, points[i].y*side-start.y) < 18
                    }
                    moving = points.count >= limit ? near.first ?? min(selected,limit-1) : selected
                }
                guard let i = moving else { return }
                let p = CGPoint(x: min(1,max(0,value.location.x/side)), y: min(1,max(0,value.location.y/side)))
                if points.indices.contains(i) { points[i] = p }
                else if i == points.count, i < limit { points.append(p) }
                selected = i
            }.onEnded { _ in
                moving = nil
                if points.count < limit { selected = points.count }
            })
    }
}

private struct ProfileDiagram: View {
    // The guide numbers the two marks a person places. The practice picture stays bare, like a photo.
    var numbered = false
    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            let l = CGPoint(x: w*0.16, y: h*0.58)
            let r = CGPoint(x: w*0.84, y: h*0.58)
            let peak = CGPoint(x: w*0.5, y: h*0.58-w*0.14)
            var finger = Path()
            finger.move(to: l)
            finger.addQuadCurve(to: r, control: CGPoint(x: w*0.5, y: h*0.58-w*0.28))
            finger.addCurve(to: l, control1: CGPoint(x: w*0.90,y: h*0.58+w*0.25),
                            control2: CGPoint(x: w*0.1, y: h*0.58+w*0.25))
            ctx.fill(finger, with: .color(Color(red: 0.86, green: 0.6, blue: 0.54)))
            var line = Path()
            line.move(to: l)
            line.addQuadCurve(to: r, control: CGPoint(x: w/2, y: h*0.58-w*0.28))
            ctx.stroke(line, with: .color(.white), style: StrokeStyle(lineWidth: 6,lineCap: .round))
            for (i,p) in [l,r,peak].enumerated() {
                ctx.fill(Path(ellipseIn: CGRect(x:p.x-5,y:p.y-5,width:10,height:10)),with:.color(.nailMint))
                // On a photo the person marks the two ends. The top is found by the app.
                guard numbered, i < 2 else { continue }
                let aside: CGFloat = i == 0 ? -14 : (i == 1 ? 14 : 0)
                let label: Text = Text("\(i+1)").font(.caption.bold()).foregroundStyle(Color.white)
                ctx.draw(label, at: CGPoint(x: p.x+aside, y: i == 2 ? p.y-15 : p.y))
            }
        }.accessibilityHidden(true)
    }
}

/// Seen from the side: the hand on the edge of a table, the phone upright in front of it, and the
/// lens level with the fingertip. The lens of a phone sits near its top, so the phone hangs below the table.
private struct ArchSetup: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            let table = h*0.56, edge = w*0.52
            ctx.fill(Path(CGRect(x: 0, y: table, width: edge, height: 7)), with: .color(.white.opacity(0.24)))
            let finger = CGRect(x: w*0.12, y: table-20, width: edge - w*0.12 + 12, height: 20)
            let shape = Path(roundedRect: finger, cornerRadius: 10)
            ctx.fill(shape, with: .color(.white.opacity(0.12)))
            ctx.stroke(shape, with: .color(.white.opacity(0.5)), lineWidth: 1.5)
            let nail = CGRect(x: finger.maxX-30, y: finger.minY-2.5, width: 26, height: 5)
            ctx.fill(Path(roundedRect: nail, cornerRadius: 2.5), with: .color(Color(red: 0.94, green: 0.52, blue: 0.57)))
            let lens = CGPoint(x: w*0.80, y: finger.midY-2)
            let phone = Path(roundedRect: CGRect(x: lens.x, y: lens.y-15, width: 12, height: h-lens.y+13), cornerRadius: 4)
            ctx.fill(phone, with: .color(.white.opacity(0.12)))
            ctx.stroke(phone, with: .color(.white.opacity(0.7)), lineWidth: 1.5)
            ctx.fill(Path(ellipseIn: CGRect(x: lens.x-4, y: lens.y-4, width: 8, height: 8)), with: .color(.nailMint))
            var sight = Path()
            sight.move(to: CGPoint(x: finger.maxX+6, y: lens.y))
            sight.addLine(to: CGPoint(x: lens.x-8, y: lens.y))
            ctx.stroke(sight, with: .color(.nailMint), style: StrokeStyle(lineWidth: 1.5, dash: [5,4]))
        }.accessibilityHidden(true)
    }
}

/// What the lens should see, and what it sees from too high: the face of the nail above its front edge.
private struct ArchSight: View {
    let face: Bool
    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height, base = h*0.86
            let l = CGPoint(x: w/2-52, y: base), r = CGPoint(x: w/2+52, y: base)
            let high = CGPoint(x: w/2, y: base-62), low = CGPoint(x: w/2, y: base-30)
            var tip = Path()
            tip.move(to: l)
            tip.addQuadCurve(to: r, control: high)
            tip.addLine(to: CGPoint(x: r.x, y: h))
            tip.addLine(to: CGPoint(x: l.x, y: h))
            tip.closeSubpath()
            ctx.fill(tip, with: .color(.white.opacity(0.14)))
            if face {
                var plate = Path()
                plate.move(to: l)
                plate.addQuadCurve(to: r, control: high)
                plate.addQuadCurve(to: l, control: low)
                ctx.fill(plate, with: .color(Color(red: 0.94, green: 0.52, blue: 0.57)))
            }
            var front = Path()
            front.move(to: l)
            front.addQuadCurve(to: r, control: face ? low : high)
            ctx.stroke(front, with: .color(face ? Color.white.opacity(0.7) : Color.nailMint),
                       style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
        }.accessibilityHidden(true)
    }
}

/// The arch of every measured nail in one pass: one finger follows the other, so nobody has to
/// find the way back to each finger in the record.
struct ArchRun: View {
    let targets: [Int]
    let flats: [Int: Double]
    var engine: NailSizingEngine?
    let apply: (Int, Double, ArchLook?) -> Void
    @State private var index = 0
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduced

    var body: some View {
        if let target = targets.indices.contains(index) ? targets[index] : targets.last {
            CurvatureScanScreen(target: target, flat: flats[target] ?? 0, engine: engine,
                                step: (index+1,targets.count), next: advance) { apply(target,$0,$1) }
                .id(target)
                .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)).combined(with: .opacity))
        } else {
            Color.clear.onAppear { dismiss() }
        }
    }

    private func advance() {
        guard index+1 < targets.count else { dismiss(); return }
        withAnimation(reduced ? nil : .snappy(duration: 0.3)) { index += 1 }
    }
}
