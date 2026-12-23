import SwiftUI
import AVFoundation

@MainActor
private final class ScanVoice: ObservableObject {
    private let speech = AVSpeechSynthesizer()
    func stop() { speech.stopSpeaking(at:.immediate) }
    func say(_ text: String, enabled: Bool) {
        stop()
        if UIAccessibility.isVoiceOverRunning {
            UIAccessibility.post(notification:.announcement,argument:text)
            return
        }
        guard enabled, let vietnamese = AVSpeechSynthesisVoice(language:"vi-VN") else { return }
        let message = AVSpeechUtterance(string:text)
        message.voice = vietnamese
        message.rate = AVSpeechUtteranceDefaultSpeechRate
        speech.speak(message)
    }
}

struct ScanRun: View {
    @ObservedObject var log: Logbook
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var reduced
    @AppStorage("studio.haptics") private var haptics = true
    @AppStorage("scanVoice") private var voice = true
    @StateObject private var audio = ScanVoice()
    @StateObject private var camera = Camera(scanning:true)
    @State private var route: ScanRoute
    @State private var scan: NailScan
    @State private var guide = ScanHint.seek
    @State private var help = false
    @State private var stalled = false
    @State private var started = 0.0
    @State private var lastFreshFrame = 0.0
    @State private var savingFailed = false
    @State private var longerHint = false

    init(log: Logbook, single: NailTarget?) {
        self.log = log
        _route = State(initialValue:ScanRoute(single:single))
        _scan = State(initialValue:NailScan(target:single ?? NailTarget.all[0]))
    }

    private var live: Bool { route.current != nil && phase == .active && !help && !savingFailed }
    private var receiving: Bool { live && camera.ready && camera.error == nil && route.saved == nil }
    private var targetProgress: Int {
        let c = scan.coverage
        return scan.target.id*10 + (c.front == 1 ? 1 : 0) + (c.left == 1 ? 2 : 0) + (c.right == 1 ? 4 : 0)
    }
    private var now: Double { ProcessInfo.processInfo.systemUptime }
    private var speech: String {
        guard live, camera.error == nil, let target = route.current else { return "" }
        if route.saved != nil { return "Đã xong" }
        guard camera.ready else { return "" }
        return guide == .seek ? "Đưa \(target.title.lowercased()) vào vòng" : guide.message(for:target)
    }

    var body: some View {
        Group {
            if let target = route.current {
                if savingFailed {
                    VStack(spacing:18) {
                        Image(systemName:"internaldrive").font(.largeTitle)
                        Text("Chưa lưu được số đo").font(.title2.bold())
                        Text(log.message ?? "Hãy kiểm tra dung lượng iPhone.").foregroundStyle(.secondary)
                        Button("Thử lưu lại",action:persist).buttonStyle(.borderedProminent)
                            .foregroundStyle(.black).controlSize(.large)
                        Button("Quét lại") { savingFailed = false; reset() }.frame(minHeight:44)
                        Button("Đóng",action:close).frame(minHeight:44)
                    }.multilineTextAlignment(.center).padding(24)
                } else if let error = camera.error {
                    interrupted(error)
                } else if stalled || guide == .model {
                    interrupted(guide == .model ? "Không mở được mô hình nhận diện." :
                                "Camera chưa gửi được ảnh kèm độ sâu. Thử mở lại hoặc dùng chế độ ảnh.")
                } else {
                    ScanScreen(digit:target,position:route.targets.count == 1 ? "1 / 1" : "\(target.id+1) / 10",
                               hint:guide,longerHint:longerHint,coverage:scan.coverage,saved:route.saved != nil,next:route.next,
                               voice:$voice,close:close,skip:skip,help:{ help = true }) {
                        preview
                    }
                }
            } else {
                ScanResults(log:log,route:route,close:close) { target in
                    route.revisit(target)
                    reset()
                }
            }
        }
        .sheet(isPresented:$help) { ScanHelp() }
        .onChange(of:live,initial:true) { _, active in
            if active {
                if route.saved == nil && scan.result == nil { reset() }
                camera.open()
            } else {
                audio.stop()
                camera.stop()
            }
        }
        .onDisappear { audio.stop(); camera.stop() }
        .onChange(of: targetProgress) { before, after in
            guard haptics, receiving, before/10 == after/10, after > before, scan.result == nil else { return }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }
        .onChange(of:camera.scanFrame?.received) { _, _ in process() }
        .task(id:receiving ? lastFreshFrame : nil) {
            guard receiving else { return }
            do { try await Task.sleep(for:.seconds(4)) } catch { return }
            guard receiving, !Task.isCancelled else { return }
            stalled = true
            camera.stop()
        }
        .task(id:receiving ? targetProgress : nil) {
            longerHint = false
            guard receiving else { return }
            do { try await Task.sleep(for:.seconds(6)) } catch { return }
            guard !Task.isCancelled, receiving else { return }
            longerHint = true
        }
        .task(id:scan.hint) {
            let proposed = scan.hint
            do { try await Task.sleep(for:.milliseconds(175)) } catch { return }
            guard !Task.isCancelled, scan.hint == proposed, route.saved == nil else { return }
            guide = proposed
        }
        .task(id:speech) {
            let text = speech
            if text.isEmpty { audio.stop(); return }
            if route.saved == nil {
                // Most short holds finish in a few frames. Avoid starting a
                // spoken instruction that would be cut off by the next angle.
                let delay = guide == .still ? 480 : 180
                do { try await Task.sleep(for:.milliseconds(delay)) } catch { return }
            }
            guard text == speech, !Task.isCancelled else { return }
            audio.say(text,enabled:voice)
        }
        .onChange(of:voice) { _, enabled in
            if enabled && !speech.isEmpty { audio.say(speech,enabled:true) }
            else { audio.stop() }
        }
        .task(id:live ? route.saved : nil) {
            guard live, let saved = route.saved else { return }
            do { try await Task.sleep(for:.milliseconds(1350)) } catch { return }
            guard !Task.isCancelled, route.saved == saved, live else { return }
            route.advance(after:saved)
            reset()
        }
    }

    @ViewBuilder private var preview: some View {
        if camera.ready {
            GeometryReader { proxy in
                let side = proxy.size.width
                let zoom = 1/scan.previewFraction
                LivePreview(session:camera.session)
                    .frame(width:side,height:side/0.75)
                    .scaleEffect(zoom)
                    .animation(reduced ? nil : .easeOut(duration:0.24),value:zoom)
                    .position(x:side/2,y:side/2)
            }
        } else {
            ZStack {
                Color(white:0.09)
                ProgressView().tint(.white)
            }
        }
    }

    private func interrupted(_ detail: String) -> some View {
        ScrollView {
            VStack(spacing:22) {
                Image(systemName:"camera.metering.unknown").font(.largeTitle)
                Text("Chưa thể quét").font(.title.bold())
                Text(detail).foregroundStyle(.secondary)
                Button(camera.blocked ? "Mở Cài đặt" : "Thử lại") {
                    if camera.blocked {
                        if let url = URL(string:UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                    } else {
                        camera.stop()
                        reset()
                        camera.open()
                    }
                }.buttonStyle(.borderedProminent).foregroundStyle(.black).controlSize(.large)
                Button("Về trang chủ",action:close).frame(minHeight:44)
            }.multilineTextAlignment(.center).padding(26).padding(.top,60)
        }.frame(maxWidth:.infinity).background(Color.nailInk.ignoresSafeArea())
    }

    private func process() {
        guard receiving, !stalled, scan.target == route.current, let frame = camera.scanFrame,
              frame.received > started else { return }
        guard now-frame.received < 0.75 else {
            scan.ingest(.issue(.slow),at:frame.time)
            return
        }
        lastFreshFrame = frame.received
        scan.ingest(frame.signal,at:frame.time)
        if scan.result != nil { persist() }
    }

    private func persist() {
        guard let r = scan.result, let target = route.current, target == scan.target, route.saved == nil else { return }
        guard route.save(r,for:target,in:log) else {
            savingFailed = true
            return
        }
        camera.aim(at:nil)
        savingFailed = false
        if haptics { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    }

    private func reset() {
        started = now
        lastFreshFrame = started
        stalled = false
        guide = .seek
        longerHint = false
        camera.aim(at:route.current)
        if let target = route.current { scan = NailScan(target:target) }
    }

    private func skip() {
        guard route.saved == nil else { return }
        route.skip()
        reset()
    }

    private func close() {
        audio.stop()
        camera.stop()
        dismiss()
    }
}

struct ScanHelp: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            List {
                Section("Đặt tay") {
                    Text("Úp tay lên nền mờ, đủ sáng. Để lộ cả bàn tay và cổ tay. Đưa móng được gọi tên vào giữa vòng, mặt móng hướng lên.")
                    Text("Nếu máy khó nhận ngón cái, xòe nhẹ các ngón còn lại và xoay cả bàn tay cho lộ móng cái.")
                }
                Section("Lăn ngón") {
                    Text("Giữ điện thoại yên. Lăn nhẹ đầu ngón về bên mũi tên, dừng một nhịp rồi lăn sang bên kia. Có thể nghiêng nhẹ cả bàn tay.")
                    Text("Khi có dấu tích, đưa ngón tiếp theo vào vòng. Chọn Bỏ qua để đo bù ở cuối lượt.")
                }
                Section("Khi vòng chưa đầy") {
                    Text("Thử cách tay khoảng 25–35 cm. Tránh bóng đèn hắt lên móng. Nếu vẫn chưa được, về trang chủ và chọn Đo bằng ảnh để tự chỉnh mốc.")
                }
            }
            .navigationTitle("Cách quét").navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("Tiếp tục") { dismiss() } }
        }.presentationDragIndicator(.visible)
    }
}
