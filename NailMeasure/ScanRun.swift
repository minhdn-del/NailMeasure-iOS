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
    @Environment(\.accessibilityReduceMotion) private var reduced
    @AppStorage("studio.haptics") private var haptics = true
    @AppStorage("scanVoice") private var voice = true
    @StateObject private var audio = ScanVoice()
    @StateObject private var camera = Camera(scanning:true)
    @State private var route: ScanRoute
    @State private var scan: NailScan
    @State private var coach = ScanCoach()
    @State private var help = false
    @State private var stalled = false
    @State private var started = 0.0
    @State private var lastFreshFrame = 0.0
    @State private var savingFailed = false
    @State private var struggling = false
    @State private var shutterHold = CaptureHold()
    @State private var captureProgress = 0.0
    @State private var cm: Int?
    @State private var frozen: CGImage?
    @State private var pending: UUID?
    @State private var photo: ScanPhoto?
    @State private var notice: UUID?
    @State private var misses = 0

    init(log: Logbook, single: NailTarget?) {
        self.log = log
        _route = State(initialValue:ScanRoute(single:single))
        _scan = State(initialValue:NailScan(target:single ?? NailTarget.all[0]))
    }

    private var live: Bool {
        route.current != nil && phase == .active && !help && !savingFailed && photo == nil
    }
    private var receiving: Bool {
        live && camera.ready && camera.error == nil && !stalled && route.saved == nil && scan.result == nil
    }
    private var now: Double { ProcessInfo.processInfo.systemUptime }
    // The card's own words, so the voice changes no more often than the card does.
    private var speech: String {
        guard live, camera.error == nil, !stalled, let target = route.current else { return "" }
        if route.saved != nil { return "Đã lưu số đo" }
        if scan.needsConfirmation { return "Kiểm tra đúng \(target.title.lowercased()) trước khi lưu" }
        guard camera.ready, pending == nil else { return "" }
        if notice != nil { return "Chưa chụp được" }
        return coach.cue.title(hand:target.hand,digit:target.title.lowercased())
    }
    // Wide to find the hand, closer at each step. A measured or frozen picture is always the close one.
    private var fraction: Double {
        if frozen != nil || pending != nil || scan.result != nil || route.saved != nil { return NailScan.previewFraction }
        return coach.step.field
    }

    var body: some View {
        Group {
            if let target = route.current {
                if savingFailed {
                    VStack(spacing:18) {
                        Image(systemName:"internaldrive").font(.largeTitle)
                        Text("Chưa lưu được số đo").font(.title2.bold())
                        Text(log.message ?? "Hãy kiểm tra dung lượng iPhone.").foregroundStyle(.secondary)
                        Button("Thử lưu lại",action:persist).buttonStyle(StudioButton())
                        Button("Quét lại") { savingFailed = false; scan = NailScan(target:target) }.frame(minHeight:44)
                        Button("Đóng",action:close).frame(minHeight:44)
                    }.multilineTextAlignment(.center).padding(24)
                } else if let error = camera.error {
                    interrupted(error)
                } else if stalled {
                    interrupted("Camera không gửi ảnh về. Thử mở lại, hoặc dùng Đo trên kính ở trang chủ.")
                } else {
                    ScanScreen(scan:scan,position:route.targets.count == 1 ? "" : "\(target.id+1) / 10",
                               coach:coach,cm:cm,captureProgress:captureProgress,ready:camera.ready || frozen != nil,
                               waiting:pending != nil,notice:notice != nil,misses:misses,
                               manual:struggling || misses > 0 || coach.cue == .stuck,fraction:fraction,
                               saved:route.saved != nil,next:route.next,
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
            missed()
        }
        // The hand shutter is offered only after the automatic one has had a fair chance.
        .task(id:receiving ? started : nil) {
            struggling = false
            guard receiving else { return }
            do { try await Task.sleep(for:.seconds(9)) } catch { return }
            guard !Task.isCancelled, receiving else { return }
            struggling = true
        }
        .task(id:notice) {
            guard let shown = notice else { return }
            do { try await Task.sleep(for:.milliseconds(2600)) } catch { return }
            if !Task.isCancelled && notice == shown { notice = nil }
        }
        .task(id:speech) {
            let text = speech
            if text.isEmpty { audio.stop(); return }
            if route.saved == nil {
                let delay = coach.cue == .steady ? 480 : 180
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

    // One preview for the whole run. Joining a preview to a session that is already running
    // stalls the main thread, so the layer is attached before the camera starts and stays
    // through every retry. What covers it changes; the layer does not.
    private var preview: some View {
        ZStack {
            GeometryReader { proxy in
                let side = proxy.size.width
                LivePreview(session:camera.session,running:camera.ready)
                    .frame(width:side,height:side/0.75)
                    .scaleEffect(1/fraction)
                    .position(x:side/2,y:side/2)
                    .animation(reduced ? nil : .smooth(duration:0.45),value:fraction)
            }
            if let frozen {
                Image(decorative:frozen,scale:1).resizable()
            } else if route.saved != nil {
                Color.nailInk.overlay(Image(systemName:"checkmark.circle.fill").font(.largeTitle).foregroundStyle(Color.nailMint))
            } else if !camera.ready {
                Color(white:0.09)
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
                }.buttonStyle(StudioButton())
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

    // A shot with no depth on the nail. Say so on the card and keep looking. The camera
    // stays open, so there is no dialog to dismiss and no wait for it to start again.
    private func missed() {
        misses += 1
        shutterHold = CaptureHold()
        captureProgress = 0
        lastFreshFrame = now
        notice = UUID()
        camera.aim(at:route.current)
        if haptics { UINotificationFeedbackGenerator().notificationOccurred(.warning) }
    }

    private func process() {
        guard receiving, scan.target == route.current, let frame = camera.scanFrame,
              frame.received > started else { return }
        if let id = pending {
            guard frame.shutter == id else { return }
            pending = nil
            guard let shot = frame.capture else { missed(); return }
            photo = ScanPhoto(id:id,target:scan.target,capture:shot)
            if haptics { UIImpactFeedbackGenerator(style:.light).impactOccurred() }
            return
        }
        guard frame.shutter == nil else { return }
        guard now-frame.received < 0.75 else {
            scan.ingest(.issue(.slow),at:frame.time)
            cm = nil
            coach.update(.slow,cm:nil,at:now)
            return
        }
        lastFreshFrame = frame.received
        cm = frame.cm
        // One stage at a time. While the phone and the nail are still being placed, a frame only
        // tells the coach what it saw. Nothing is measured or shot until the last step has opened
        // and the hand has had a moment to stop, so the reading happens in front of the person.
        guard coach.reading(at:now) else {
            let seen: ScanHint
            switch frame.signal {
            case .issue(let reason):
                seen = reason
                // Kept for the report of the attempt. An issue never adds a sample.
                scan.ingest(frame.signal,at:frame.time)
            case .sample: seen = .still
            }
            shutterHold = CaptureHold()
            captureProgress = 0
            coach.update(seen,cm:cm,at:now)
            return
        }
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
        // The coach runs on this screen's clock.
        coach.update(stable > 0 && scan.result == nil ? .still : scan.hint,cm:cm,at:now)
        if scan.result != nil {
            guard let image = frame.preview else { reset(); return }
            frozen = image
            camera.stop()
            if scan.needsConfirmation {
                if haptics { UIImpactFeedbackGenerator(style:.medium).impactOccurred() }
            } else { persist() }
        } else if stable >= 1 && notice == nil {
            // After a failed shot the card asks for a change first.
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
        notice = nil
        misses = 0
        started = now
        lastFreshFrame = started
        stalled = false
        struggling = false
        // After a finger has been saved the phone is already at its distance, so the next one
        // opens on the search. Out of range, the coach is back on the distance within a second.
        coach = route.completed.isEmpty ? ScanCoach() : ScanCoach(step:.aim,cue:.find)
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
