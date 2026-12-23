import SwiftUI
import AVFoundation

// Shared by the scanner and the arch camera, so both speak the same way and obey the same switch.
@MainActor
final class ScanVoice: ObservableObject {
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

private struct ScanPhoto: Identifiable {
    let id: UUID
    let target: NailTarget
    let capture: Capture
}

struct ScanRun: View {
    @ObservedObject var log: Logbook
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var phase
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
    @State private var shutterHold = CaptureHold()
    @State private var captureProgress = 0.0
    @State private var cm: Int?
    @State private var frozen: CGImage?
    @State private var pending: UUID?
    @State private var photo: ScanPhoto?
    @State private var failedShot = false

    init(log: Logbook, single: NailTarget?) {
        self.log = log
        _route = State(initialValue:ScanRoute(single:single))
        _scan = State(initialValue:NailScan(target:single ?? NailTarget.all[0]))
    }

    private var live: Bool {
        route.current != nil && phase == .active && !help && !savingFailed && photo == nil && !failedShot
    }
    private var receiving: Bool {
        live && camera.ready && camera.error == nil && !stalled && route.saved == nil && scan.result == nil
    }
    private var now: Double { ProcessInfo.processInfo.systemUptime }
    private var speech: String {
        guard live, camera.error == nil, !stalled, let target = route.current else { return "" }
        if route.saved != nil { return "Đã lưu số đo" }
        if scan.needsConfirmation { return "Kiểm tra đúng \(target.title.lowercased()) trước khi lưu" }
        guard camera.ready, pending == nil else { return "" }
        if longerHint && captureProgress == 0 && scan.count == 0 && guide != .calibration {
            return "Bạn có thể bấm Chụp móng này để kiểm tra các mép"
        }
        return guide == .seek ? "Đưa móng \(target.title.lowercased()) vào khung" : guide.message(for:target)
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
                        Button("Quét lại") { savingFailed = false; scan = NailScan(target:target) }.frame(minHeight:44)
                        Button("Đóng",action:close).frame(minHeight:44)
                    }.multilineTextAlignment(.center).padding(24)
                } else if let error = camera.error {
                    interrupted(error)
                } else if stalled {
                    interrupted("Không nhận được ảnh mới kèm độ sâu LiDAR. Thử mở lại camera hoặc chọn Đo trên màn hình ở trang chủ.")
                } else {
                    ScanScreen(scan:scan,position:route.targets.count == 1 ? "Một móng" : "\(target.id+1) / 10",
                               hint:guide,cm:cm,captureProgress:captureProgress,ready:camera.ready || frozen != nil,waiting:pending != nil,
                               longerHint:longerHint,saved:route.saved != nil,next:route.next,
                               voice:$voice,close:close,skip:skip,help:{ help = true },capture:shutter,
                               confirm:persist,retry:restart) { preview }
                }
            } else {
                ScanResults(log:log,route:route,close:close) { target in
                    route.revisit(target)
                    scan = NailScan(target:target)
                }
            }
        }
        .sheet(isPresented:$help) { ScanHelp(report:scan.report(facts:camera.facts)) }
        .sheet(item:$photo) { item in
            let proposal = item.capture.proposals.first
            let choice = Choice(anchor:proposal?.marks.center ?? Point(0.5,0.5),proposal:proposal,named:item.target.finger)
            Editor(shot:item.capture,choice:choice,hand:item.target.hand,fixedDigit:true) { entry,_ in
                guard route.current == item.target, route.saved == nil, entry.finger == item.target.finger,
                      entry.hand == item.target.hand, log.save([entry]+log.entries) else { return false }
                route.confirm(entry.id,for:item.target)
                if haptics { UINotificationFeedbackGenerator().notificationOccurred(.success) }
                return true
            }
        }
        .alert("Chưa chụp được móng",isPresented:$failedShot) {
            Button("Thử lại") {}
        } message: {
            Text("Chưa đủ độ sâu quanh móng để đo. Giữ máy cách móng khoảng \(NailScan.suggested) cm, tránh đèn phản chiếu rồi thử lại. Nếu vẫn thiếu, mở Cách quét để xem báo cáo hoặc đo trên màn hình.")
        }
        .onChange(of:live,initial:true) { _, active in
            if active {
                if route.saved == nil && scan.result == nil { reset() }
            } else {
                pending = nil
                audio.stop()
                camera.stop()
            }
        }
        .onDisappear { audio.stop(); camera.stop() }
        .onChange(of:camera.scanFrame?.received) { _, _ in process() }
        .task(id:receiving && pending == nil ? lastFreshFrame : nil) {
            guard receiving, pending == nil else { return }
            do {
                try await Task.sleep(for:.milliseconds(550))
                guard receiving, !Task.isCancelled else { return }
                captureProgress = 0
                shutterHold = CaptureHold()
                try await Task.sleep(for:.milliseconds(3450))
            } catch { return }
            guard receiving, !Task.isCancelled else { return }
            stalled = true
            pending = nil
            camera.stop()
        }
        .task(id:pending) {
            guard let id = pending else { return }
            do { try await Task.sleep(for:.seconds(6)) } catch { return }
            guard !Task.isCancelled, pending == id else { return }
            pending = nil
            camera.requestSnapshot(nil)
            failedShot = true
        }
        .task(id:receiving ? started : nil) {
            longerHint = false
            guard receiving else { return }
            do { try await Task.sleep(for:.seconds(5)) } catch { return }
            guard !Task.isCancelled, receiving else { return }
            longerHint = true
        }
        .task(id:speech) {
            let text = speech
            if text.isEmpty { audio.stop(); return }
            if route.saved == nil {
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
        if let frozen {
            Image(decorative:frozen,scale:1).resizable()
        } else if route.saved != nil {
            Color.nailInk.overlay(Image(systemName:"checkmark.circle.fill").font(.largeTitle).foregroundStyle(Color.nailMint))
        } else if camera.ready {
            GeometryReader { proxy in
                let side = proxy.size.width
                LivePreview(session:camera.session)
                    .frame(width:side,height:side/0.75)
                    .scaleEffect(1/NailScan.previewFraction)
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
                        restart()
                    }
                }.buttonStyle(.borderedProminent).foregroundStyle(.black).controlSize(.large)
                Button("Về menu camera",action:close).frame(minHeight:44)
            }.multilineTextAlignment(.center).padding(26).padding(.top,60)
        }.frame(maxWidth:.infinity).background(Color.nailInk.ignoresSafeArea())
    }

    private func shutter() {
        guard receiving, pending == nil else { return }
        let id = UUID()
        pending = id
        camera.requestSnapshot(id)
    }

    private func process() {
        guard receiving, scan.target == route.current, let frame = camera.scanFrame,
              frame.received > started else { return }
        if let id = pending {
            guard frame.shutter == id else { return }
            pending = nil
            guard let shot = frame.capture else { failedShot = true; return }
            photo = ScanPhoto(id:id,target:scan.target,capture:shot)
            if haptics { UIImpactFeedbackGenerator(style:.light).impactOccurred() }
            return
        }
        guard frame.shutter == nil else { return }
        guard now-frame.received < 0.75 else {
            scan.ingest(.issue(.slow),at:frame.time)
            cm = nil
            guide = .slow
            return
        }
        lastFreshFrame = frame.received
        cm = frame.cm
        scan.ingest(frame.signal,at:frame.time)
        let allowPhoto: Bool
        switch scan.hint {
        case .still, .unstable, .depth, .uneven, .sparse, .outline: allowPhoto = true
        default: allowPhoto = false
        }
        let m = allowPhoto ? frame.located : nil
        let window = NailWindow(aspect:0.75,fraction:NailScan.previewFraction)
        let stable = shutterHold.update(center:m.map { window.local($0.center) },
            width:m.map { ($0.right-$0.left).length } ?? 0,at:frame.time)
        captureProgress = max(stable,Double(scan.count)/Double(NailScan.required))
        guide = stable > 0 && scan.result == nil ? .still : scan.hint
        if scan.result != nil {
            guard let image = frame.preview else { reset(); return }
            frozen = image
            camera.stop()
            if scan.needsConfirmation {
                if haptics { UIImpactFeedbackGenerator(style:.medium).impactOccurred() }
            } else { persist() }
        } else if stable >= 1 {
            shutter()
        }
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

    private func restart() {
        guard route.saved == nil else { return }
        camera.stop()
        reset()
    }

    private func reset() {
        shutterHold = CaptureHold()
        captureProgress = 0
        frozen = nil
        cm = nil
        pending = nil
        started = now
        lastFreshFrame = started
        stalled = false
        guide = .seek
        longerHint = false
        camera.aim(at:route.current)
        if let target = route.current {
            scan = NailScan(target:target)
            if phase == .active && !camera.ready { camera.open() }
        }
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
    var report = [String]()
    @Environment(\.dismiss) private var dismiss
    @State private var copied = false
    var body: some View {
        NavigationStack {
            List {
                if !report.isEmpty {
                    Section {
                        ForEach(report,id:\.self) { Text($0).font(.callout) }
                        Button {
                            UIPasteboard.general.string = report.joined(separator:"\n")
                            copied = true
                        } label: {
                            Label(copied ? "Đã sao chép" : "Sao chép báo cáo",systemImage:copied ? "checkmark" : "doc.on.doc")
                                .contentTransition(.symbolEffect(.replace))
                        }.accessibilityIdentifier("copyScanReport")
                    } header: { Text("Lượt quét vừa rồi") } footer: {
                        Text("Chỉ gồm số đếm và dòng máy, không có ảnh. Gửi kèm báo cáo này khi móng chưa đo được để biết khâu nào đang chặn.")
                    }
                }
                Section("Căn móng") {
                    Text("Úp tay như hình, đặt trên bàn đủ sáng. Giữ máy cách móng khoảng \(NailScan.suggested) cm. Đưa móng vào khung nét đứt, đầu ngón hướng lên trên.")
                    Text("Số cm là khoảng cách ở giữa khung hình. Chấm trắng nằm trong vạch sáng là đang ở khoảng đo được. Chấm cam là quá gần hoặc quá xa.")
                }
                Section("Giữ yên, không lăn ngón") {
                    Text("Hai chấm xanh đánh dấu bề ngang. Mỗi đèn xanh là một mẫu khớp với các mẫu trước. Đủ 4 mẫu khớp nhau thì máy lưu. Một khung hình lỗi không làm mất các mẫu đã có.")
                    Text("Nếu viền đã ổn định nhưng chưa đủ mẫu, máy tự chụp ảnh để bạn kiểm tra. Nếu khung chưa đủ để nhận biết tay và ngón, hãy xem ảnh dừng rồi xác nhận tên ngón.")
                    Text("Ngang thẳng và chiều dài chưa tính độ cong. Đầu ngón chúc xuống làm chiều dài ngắn hơn thực tế, bề ngang không bị ảnh hưởng.")
                }
                Section("Giới hạn của LiDAR") {
                    Text("LiDAR chỉ có vài trăm tia đo thật cho cả khung hình, nên trên một cái móng thường chỉ có khoảng một tia. Máy lấy độ sâu của cả đầu ngón để đổi ra mm, vì vậy hãy so một móng với thước trước khi chọn size.")
                    Text("Bấm Chụp móng này để kiểm tra ngay. Chạm bốn mốc nếu cần rồi bấm Lưu. Khi thiếu dữ liệu LiDAR, bạn có thể đóng camera và đo trên màn hình.")
                }
            }
            .navigationTitle("Cách quét").navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("Tiếp tục") { dismiss() } }
        }.presentationDragIndicator(.visible)
    }
}
