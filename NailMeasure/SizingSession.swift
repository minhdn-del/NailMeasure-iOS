import Foundation

enum SizingMode: String, Codable, CaseIterable {
    case left, right, both, trialA, trialB
    var trial: Bool { self == .trialA || self == .trialB }
    var targets: [Int] {
        switch self {
        case .left: return Array(0...4)
        case .right: return Array(5...9)
        case .both: return Array(0...9)
        case .trialA, .trialB: return [0,0,0,1,1,1,4,4,4]
        }
    }
}

struct Alignment: Codable {
    let slot: Int
    let target: Int
    let screen: Double?
    let shift: Double
    let sideways: Bool
    let elapsed: Double
    var eye: EyeReading?
    var suggestedOpening: Double?
}

struct SizingSession: Identifiable, Codable {
    let id: UUID
    let date: Date
    let display: PhysicalDisplay
    let mode: SizingMode
    let revision: String
    let chartName: String
    let buffer: Double
    // Preserve the nominal tip sizes from the chart used on this date.
    private(set) var tipWidths: [String:Double]?
    func widths(matching engine: NailSizingEngine?) -> [String:Double] {
        if let tipWidths { return tipWidths }
        guard let engine, engine.revision == revision, engine.chart.name == chartName,
              engine.chart.buffer == buffer else { return [:] }
        return engine.chart.widths
    }
    private(set) var attempts = [Alignment]()
    private(set) var arches = [Arch](repeating: .normal, count: 10)
    private(set) var estimates = [Int: NailSizingEngine.Estimate]()
    private(set) var sets = [Int: String]()
    // Optional fields let build 13 data decode without migration or recalculation.
    private(set) var profiles: [Int: Double]?
    private(set) var references: [Int: Double]?

    init(mode: SizingMode, display: PhysicalDisplay, engine: NailSizingEngine) {
        id = UUID()
        date = Date()
        self.display = display
        self.mode = mode
        revision = engine.revision
        chartName = engine.chart.name
        buffer = engine.chart.buffer
        tipWidths = engine.chart.widths
    }

    func latest(_ slot: Int) -> Alignment? { attempts.last { $0.slot == slot } }
    var rows: [Alignment] { mode.targets.indices.compactMap(latest) }
    func referenceNeedsReview(_ target: Int) -> Bool {
        guard let reference = references?[target], let estimate = estimates[target] else { return false }
        let error = estimate.arc - reference
        return error < -0.300001 || error > 0.500001
    }
    var flags: Set<Int> {
        NailSizingEngine.review(estimates.mapValues(\.arc)).union(
            estimates.filter { $0.value.outside || referenceNeedsReview($0.key) }.keys)
    }
    var seconds: Double { attempts.reduce(0) { $0 + $1.elapsed } }

    func spread(target: Int) -> Double? {
        let values = rows.filter { $0.target == target }.compactMap(\.screen)
        guard values.count == 3, let maximum = values.max(), let minimum = values.min() else { return nil }
        return maximum - minimum
    }

    mutating func record(slot: Int, width: Double?, shift: Double, sideways: Bool,
                         elapsed: Double, engine: NailSizingEngine, eye: EyeReading? = nil, suggestion: Double? = nil) {
        guard mode.targets.indices.contains(slot), elapsed.isFinite, elapsed >= 0,
              display.pointsPerMM != nil, (-8...8).contains(shift),
              mode != .trialA || shift == 0,
              width.map({ (5...22).contains($0) }) ?? true else { return }
        let target = mode.targets[slot]
        let reading = eye ?? EyeReading(mm: engine.eyeMM, origin: .manualDefault)
        guard reading.valid else { return }
        profiles?[target] = nil
        if width == nil { references?[target] = nil }
        attempts.append(Alignment(slot: slot, target: target, screen: width,
                                  shift: shift, sideways: sideways, elapsed: elapsed,
                                  eye: mode.trial || width == nil ? nil : reading,
                                  suggestedOpening: mode.trial || width == nil ? nil : suggestion))
        recalculate(engine)
    }

    mutating func choose(_ arch: Arch, target: Int? = nil, engine: NailSizingEngine) {
        if let target {
            guard arches.indices.contains(target) else { return }
            profiles?[target] = nil
            arches[target] = arch
        } else {
            profiles = nil
            arches = Array(repeating: arch, count: 10)
        }
        recalculate(engine)
    }

    mutating func applyProfile(_ alpha: Double, target: Int, engine: NailSizingEngine) {
        guard estimates[target] != nil, (0...0.5).contains(alpha) else { return }
        if profiles == nil { profiles = [:] }
        profiles?[target] = alpha
        recalculate(engine)
    }

    mutating func setReference(_ mm: Double?, target: Int) {
        guard estimates[target] != nil, mm.map({ (1...40).contains($0) }) ?? true else { return }
        if references == nil { references = [:] }
        references?[target] = mm
    }

    private mutating func recalculate(_ engine: NailSizingEngine) {
        guard !mode.trial else { return }
        estimates.removeAll()
        for row in rows {
            if let width = row.screen {
                estimates[row.target] = engine.estimate(screen: width, finger: row.target % 5, arch: arches[row.target],
                                                        eye: row.eye, alpha: profiles?[row.target])
            }
        }
        for hand in 0...1 {
            sets[hand] = engine.chart.set(for: (0..<5).map { estimates[hand*5+$0]?.code })
        }
    }

    var csv: String {
        func number(_ value: Double?) -> String {
            value.map { String(format: "%.4f", locale: Locale(identifier: "en_US_POSIX"), $0) } ?? ""
        }
        func field(_ value: String) -> String { "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\"" }
        var lines = ["session,time_utc,mode,device,points,pixels,ppi,pt_per_mm,manual,ppi_revision,rules,chart,buffer_mm,attempt,slot,hand,finger,seconds,sideways,shift_mm,screen_mm,latest,arch,flat_mm,arc_mm,code,review,one_tick_boundary,eye_mm,eye_source,arch_ratio,arch_factor,baseline_arc_mm,reference_arc_mm,error_mm,personal_pd"]
        for (i,row) in attempts.enumerated() {
            let current = attempts.lastIndex { $0.slot == row.slot } == i
            let estimate = current ? estimates[row.target] : nil
            var fields = [id.uuidString, ISO8601DateFormatter().string(from: date), mode.rawValue, display.model]
            fields += [number(display.points), number(display.pixels), number(display.ppi), number(display.pointsPerMM)]
            fields += [String(display.override != nil), display.revision, revision, chartName, number(buffer)]
            fields += [String(i+1), String(row.slot+1), row.target < 5 ? "left" : "right", String(row.target%5)]
            fields += [number(row.elapsed), String(row.sideways), number(row.shift), number(row.screen), String(current)]
            fields += [estimate == nil ? "" : arches[row.target].rawValue, number(estimate?.flat), number(estimate?.arc)]
            fields += [estimate?.code ?? "", String(current && flags.contains(row.target)), String(estimate?.boundary != nil)]
            let ref = current ? references?[row.target] : nil
            let error = estimate.flatMap { e in ref.map { e.arc - $0 } }
            fields += [number(row.eye?.mm), row.eye?.origin.rawValue ?? "",
                       number(current ? profiles?[row.target] : nil), number(estimate?.factor),
                       number(estimate?.baselineArc), number(ref), number(error), row.eye?.customIPD.map { String($0) } ?? ""]
            lines.append(fields.map(field).joined(separator: ","))
        }
        return lines.joined(separator: "\r\n")
    }

    var valid: Bool {
        arches.count == 10 && display.pointsPerMM != nil &&
        (tipWidths ?? [:]).values.allSatisfy { (1...50).contains($0) } &&
        (profiles ?? [:]).allSatisfy { estimates[$0.key] != nil && (0...0.5).contains($0.value) } &&
        (references ?? [:]).allSatisfy { estimates[$0.key] != nil && (1...40).contains($0.value) } &&
        attempts.allSatisfy { mode.targets.indices.contains($0.slot) && mode.targets[$0.slot] == $0.target &&
            ($0.eye?.valid ?? true) } &&
        rows.count == mode.targets.count
    }
}

struct SizingStore {
    var file = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("screen-sessions.json")

    func load() throws -> [SizingSession] {
        guard FileManager.default.fileExists(atPath: file.path) else { return [] }
        let sessions = try JSONDecoder().decode([SizingSession].self, from: Data(contentsOf: file))
        guard sessions.allSatisfy(\.valid) else { throw CocoaError(.fileReadCorruptFile) }
        return sessions
    }

    func save(_ session: SizingSession) throws {
        guard session.valid else { throw CocoaError(.fileWriteUnknown) }
        var sessions = try load()
        sessions.removeAll { $0.id == session.id }
        sessions.insert(session, at: 0)
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(sessions).write(to: file, options: [.atomic, .completeFileProtection])
    }
}

// Older versions saved measurements only. Opening history never rewrites this file.
struct ArchivedMeasurement: Decodable, Identifiable {
    struct Value: Decodable {
        let finger: Int
        let flat, arc: Double
        let code: String?
        let review: Bool
    }
    let id: UUID
    let date: Date
    let left: Bool
    let rows: [Value]
    let shade: String?
    let simulated: Bool
    let chart: String
    let set: String?

    static func load(file: URL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("card-sessions.json")) throws -> [Self] {
        guard FileManager.default.fileExists(atPath: file.path) else { return [] }
        let records = try JSONDecoder().decode([Self].self, from: Data(contentsOf: file))
        for record in records {
            let fingers = record.rows.map(\.finger)
            guard fingers == [1,2,3,4] || fingers == [0,1,2,3,4],
                  record.rows.allSatisfy({ $0.flat > 0 && $0.flat <= 22 && $0.arc > 0 && $0.arc.isFinite })
            else { throw CocoaError(.fileReadCorruptFile) }
        }
        return records
    }
}
