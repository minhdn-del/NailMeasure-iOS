import SwiftUI

func decimalMM(_ value: Double) -> String {
    String(format: "%.1f", value).replacingOccurrences(of: ".", with: ",")
}

extension Arch {
    var title: String {
        switch self {
        case .flat: return "Khá phẳng"
        case .normal: return "Cong tự nhiên"
        case .high: return "Vòm cao"
        }
    }
    // Beside a drawing of the curve one word is enough.
    var short: String {
        switch self {
        case .flat: return "Phẳng"
        case .normal: return "Vừa"
        case .high: return "Cao"
        }
    }
}

struct SizingFlow: View {
    /// What happened to the fingers confirmed so far.
    enum Kept { case nothing, draft, record, failed }
    private enum Pass { case first, again, check }

    @ObservedObject var service: PhysicalDisplayService
    let engine: NailSizingEngine
    // Glass for the width, then a photo of every nail for its arch.
    let combined: Bool
    // The arch photos follow the glass once. After a finger is measured again they are not reopened.
    @State private var archPending: Bool
    @State private var session: SizingSession
    @State private var slot: Int
    @State private var kept: Kept
    @State private var results = false
    @State private var pass = Pass.first
    // Fingers still waiting for their second look, and how many this round started with.
    @State private var queue = [Int]()
    @State private var round = 0
    @State private var focus: Int?
    @State private var leaving = false
    @State private var examples = [Int: PersonalFit.Sample]()
    @Environment(\.dismiss) private var dismiss
    @AppStorage("screen.arch") private var archChoice = ""
    @AppStorage("screen.ai.remember") private var remember = false
    @AppStorage("screen.ai.profile") private var profileData = Data()
    @AppStorage("screen.ai.enabled") private var assisted = true

    // An unfinished session goes on at the first finger without an answer.
    init(service: PhysicalDisplayService, engine: NailSizingEngine, session: SizingSession, combined: Bool = false) {
        self.service = service
        self.engine = engine
        self.combined = combined
        _archPending = State(initialValue: combined)
        _session = State(initialValue: session)
        _slot = State(initialValue: session.next ?? 0)
        _kept = State(initialValue: session.attempts.isEmpty ? .nothing : .draft)
        // Known before the first finger appears, or that finger would open without its suggestion.
        _examples = State(initialValue: Self.known(session, engine: engine))
    }

    /// What the caliper may already open to: fingers remembered from earlier days, then those
    /// confirmed in this run before it was put down.
    private static func known(_ session: SizingSession, engine: NailSizingEngine) -> [Int: PersonalFit.Sample] {
        let store = UserDefaults.standard
        let assisted = store.object(forKey: "screen.ai.enabled") == nil || store.bool(forKey: "screen.ai.enabled")
        guard assisted, !session.mode.trial else { return [:] }
        var found = [Int: PersonalFit.Sample]()
        if store.bool(forKey: "screen.ai.remember") {
            let saved = PersonalFit.Profile.restore(store.data(forKey: "screen.ai.profile") ?? Data(),
                                                    display: session.display, engine: engine)
            for sample in saved { found[sample.target] = sample }
        }
        for lesson in session.lessons { found[lesson.target] = lesson }
        return found
    }

    var body: some View {
        Group {
            if results {
                NavigationStack {
                    SizingResults(session: session, engine: engine, kept: kept, asking: archChoice.isEmpty,
                                  combined: archPending && pass == .first && session.complete,
                                  archOffered: { archPending = false }, focus: focus, close: close, retry: keep, edit: session.mode.trial ? nil : again, check: checkAll,
                                  change: { arch, target in
                                      session.choose(arch, target: target, engine: engine)
                                      if target == nil { archChoice = arch.rawValue }
                                      keep()
                                  }, profile: { target, alpha in
                                      session.applyProfile(alpha, target: target, engine: engine)
                                      keep()
                                  }, setReference: { target, value in
                                      session.setReference(value, target: target)
                                      keep()
                                  }, remove: remove)
                }
            } else if let unit = session.display.pointsPerMM, service.display == session.display {
                NailSizerScreen(service: service, mode: session.mode, slot: slot, unit: unit,
                    previous: session.latest(slot),
                    measured: Set(session.rows.filter { $0.screen != nil }.map(\.slot)),
                    cancel: close, back: back, engine: engine, record: record,
                    fit: PersonalFit(samples: examples.values.sorted { $0.target < $1.target }),
                    check: pass == .check ? session.checkOpening(slot, engine: engine).map {
                        SecondLook(opening: $0, number: round - queue.count + 1, count: round)
                    } : nil)
            } else {
                VStack(spacing: 14) {
                    Text("Cấu hình màn hình đã thay đổi. Hãy bắt đầu lại.").multilineTextAlignment(.center)
                    Button("Đóng") { dismiss() }
                }.padding()
            }
        }
        .onChange(of: session.id) { _, _ in examples = Self.known(session, engine: engine) }
        .confirmationDialog("Thoát khi chưa lưu?", isPresented: $leaving, titleVisibility: .visible) {
            Button("Thoát và bỏ kết quả", role: .destructive) { dismiss() }
            Button("Ở lại", role: .cancel) {}
        }
    }

    // Every confirmed finger is already on disk, so leaving asks only when something would be lost.
    private func close() {
        if session.measured == 0 || kept == .draft || kept == .record { dismiss() } else { leaving = true }
    }

    private var back: (() -> Void)? {
        guard pass == .first else { return finishPass }
        guard !session.mode.trial, slot > 0 else { return nil }
        return { slot -= 1 }
    }
    private func finishPass() {
        pass = .first
        queue = []
        results = true
    }
    private func again(_ index: Int) {
        slot = index
        focus = index
        pass = .again
        results = false
    }
    private func checkAll() {
        queue = session.unsettled
        guard let first = queue.first else { return }
        round = queue.count
        focus = nil
        slot = first
        pass = .check
        results = false
    }

    private func record(_ width: Double?, _ shift: Double, _ sideways: Bool, _ seconds: Double, _ eye: EyeReading,
                        _ sample: PersonalFit.Sample?, _ suggestion: Double?) {
        let target = session.mode.targets[slot]
        let prior = session.latest(slot)
        session.record(slot: slot, width: width, shift: shift, sideways: sideways, elapsed: seconds,
                       engine: engine, eye: eye, suggestion: suggestion, check: pass == .check)
        if !session.mode.trial, assisted {
            if pass == .check {
                // Two readings that agree teach their mean.
                if width != nil, let mean = session.estimates[target]?.opening {
                    examples[target] = PersonalFit.Sample(target: target, width: mean, offset: examples[target]?.offset)
                }
            } else if let sample { examples[target] = sample }
            else if prior != nil && prior?.screen != width { examples[target] = nil }
        }
        keep()
        switch pass {
        case .first:
            // After a correction, go straight back to where the hand was.
            if let next = session.next { slot = next } else { results = true }
        case .again: finishPass()
        case .check:
            queue.removeFirst()
            if let next = queue.first { slot = next } else { finishPass() }
        }
    }

    /// A finished session belongs in the records, an unfinished one waits as a draft.
    private func keep() {
        guard session.measured > 0 else {
            // The only measured finger was skipped again, so its old width must not stay behind.
            if kept == .draft { SizingDraft().clear() }
            if kept == .record { try? SizingStore().delete(session.id) }
            kept = .nothing
            return
        }
        guard session.complete || !session.mode.trial else { return }
        do {
            if session.complete {
                try SizingStore().save(session)
                if !session.mode.trial { SizingDraft().clear() }
                kept = .record
                learn()
            } else {
                try SizingDraft().save(session)
                kept = .draft
            }
        } catch { kept = .failed }
    }
    private func remove() -> Bool {
        do { try SizingStore().delete(session.id) } catch { return false }
        dismiss()
        return true
    }

    private func learn() {
        guard assisted, remember, !session.mode.trial else { return }
        // Remember what was confirmed today, and keep earlier fingers this session did not visit.
        var known = examples.filter { $0.value.carried == true }
        for (target, estimate) in session.estimates {
            if let width = estimate.opening { known[target] = PersonalFit.Sample(target: target, width: width) }
        }
        let model = PersonalFit.Profile(display: session.display, revision: engine.revision,
                                        samples: known.values.map { PersonalFit.Sample(target: $0.target, width: $0.width) })
        if let data = try? JSONEncoder().encode(model) { profileData = data }
    }
}
