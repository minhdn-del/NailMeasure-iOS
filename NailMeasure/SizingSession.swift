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
    // Where the caliper stood before the person moved it, when the app chose that opening.
    var suggestedOpening: Double?
    // An independent second look. It joins the reading before it instead of replacing it.
    var check: Bool?
}

/// How the curve of one nail was read from its photo. A record keeps it beside the ratio, so a
/// number that looks wrong in a trial can be followed back to the picture and the marks behind it.
struct ArchLook: Codable, Equatable {
    /// The edge found between two marks, the edge found through a third mark, or the circle through three marks.
    enum Reading: String, Codable { case traced, pinned, circle }
    var reading: Reading
    /// Share of the probes that met the edge and how far they scatter, when an edge was followed.
    var coverage: Double?
    var scatter: Double?
    /// What the circle through the three marks says, when three were placed.
    var circle: Double?
    /// Why the edge between the two marks was not followed.
    var refusal: String?
    /// Degrees the camera looked down (+) or up (-) when the app took the photo.
    var lean: Double?
    var zoom: Double
    /// From the photo to the confirmation.
    var seconds: Double
    /// The marks as placed: x then y of each, in fractions of the square in view.
    var marks: [Double]
    /// File of the kept square of the photo, when trial photos are on.
    var photo: String?

    var valid: Bool {
        ([coverage, scatter, circle, lean].compactMap { $0 } + [zoom, seconds] + marks).allSatisfy { $0.isFinite }
            && (marks.count == 4 || marks.count == 6) && seconds >= 0 && (photo.map(TrialLog.plain) ?? true)
    }

    /// The same facts as columns, for the table of a record and the table of a trial.
    static let columns = "arch_reading,arch_cover,arch_scatter,arch_circle,arch_refusal,arch_lean_deg,arch_zoom,arch_seconds,arch_marks,arch_photo"
    static func fields(_ look: ArchLook?) -> [String] {
        func number(_ value: Double?) -> String {
            value.map { String(format: "%.4f", locale: Locale(identifier: "en_US_POSIX"), $0) } ?? ""
        }
        return [look?.reading.rawValue ?? "", number(look?.coverage), number(look?.scatter), number(look?.circle),
                look?.refusal ?? "", number(look?.lean), number(look?.zoom), number(look?.seconds),
                look.map { $0.marks.map { number($0) }.joined(separator: " ") } ?? "", look?.photo ?? ""]
    }
}

/// Arch photos marked during a field trial: one line for each, applied or not, and the square of
/// the photo that the edge follower saw. Nothing here leaves the phone unless the person shares it.
struct TrialLog {
    struct Entry: Codable {
        let time: Date
        let target: Int
        /// The ratio that went into a record. Nil when the photo was left without one.
        let applied: Double?
        let look: ArchLook
        var build: String?
    }
    static let key = "trial.enabled"
    /// Oldest entries make room beyond this many.
    static let limit = 400
    var folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("trial", isDirectory: true)
    private var file: URL { folder.appendingPathComponent("arch-photos.json") }

    /// A file name with nothing in it that could lead out of the folder.
    static func plain(_ name: String) -> Bool {
        !name.isEmpty && !name.hasPrefix(".") && name.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "-" || $0 == ".") }
    }
    static func name(_ time: Date, target: Int) -> String {
        let stamp = DateFormatter()
        stamp.locale = Locale(identifier: "en_US_POSIX")
        stamp.timeZone = TimeZone(identifier: "UTC")
        stamp.dateFormat = "yyyyMMdd-HHmmss-SSS"
        return "vom-" + stamp.string(from: time) + "-" + (target < 5 ? "L" : "R") + String(target % 5 + 1) + ".png"
    }

    func load() -> [Entry] {
        guard let data = try? Data(contentsOf: file),
              let entries = try? JSONDecoder().decode([Entry].self, from: data) else { return [] }
        return entries.filter { $0.look.valid }
    }

    /// Adds one photo to the log, with the square the edge follower saw when there is one.
    func add(_ entry: Entry, png: Data?) throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        if let png, let name = entry.look.photo, Self.plain(name) {
            try png.write(to: folder.appendingPathComponent(name), options: [.atomic, .completeFileProtection])
        }
        var entries = load() + [entry]
        if entries.count > Self.limit {
            let old = entries.prefix(entries.count - Self.limit)
            for name in old.compactMap(\.look.photo) where Self.plain(name) {
                try? FileManager.default.removeItem(at: folder.appendingPathComponent(name))
            }
            entries.removeFirst(old.count)
        }
        try JSONEncoder().encode(entries).write(to: file, options: [.atomic, .completeFileProtection])
    }

    /// Kept squares that are still on disk, oldest first.
    func photos(_ entries: [Entry]) -> [URL] {
        entries.compactMap(\.look.photo).filter(Self.plain).map { folder.appendingPathComponent($0) }
            .filter { FileManager.default.fileExists(atPath: $0.path) }
    }

    func clear() { try? FileManager.default.removeItem(at: folder) }

    static func csv(_ entries: [Entry]) -> String {
        func field(_ value: String) -> String { "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\"" }
        let stamp = ISO8601DateFormatter()
        var lines = ["time_utc,hand,finger,outcome,arch_ratio," + ArchLook.columns + ",app_build"]
        for entry in entries {
            var fields = [stamp.string(from: entry.time), entry.target < 5 ? "left" : "right", String(entry.target % 5)]
            fields += [entry.applied == nil ? "left" : "applied",
                       entry.applied.map { String(format: "%.4f", locale: Locale(identifier: "en_US_POSIX"), $0) } ?? ""]
            fields += ArchLook.fields(entry.look) + [entry.build ?? ""]
            lines.append(fields.map(field).joined(separator: ","))
        }
        return lines.joined(separator: "\r\n")
    }

    /// Everything for one message: every record as one table, the photo log, then the kept squares.
    func export(_ sessions: [SizingSession], to directory: URL) throws -> [URL] {
        let entries = load()
        var files = [URL]()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        func write(_ text: String, _ name: String) throws {
            let file = directory.appendingPathComponent(name)
            // The mark at the start lets a spreadsheet read the Vietnamese text.
            try Data(("\u{FEFF}" + text).utf8).write(to: file, options: [.atomic, .completeFileProtection])
            files.append(file)
        }
        if !sessions.isEmpty { try write(SizingSession.csv(sessions), "Do-mong-ho-so.csv") }
        if !entries.isEmpty { try write(Self.csv(entries), "Do-mong-anh-vom.csv") }
        return files + photos(entries)
    }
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
    // Same rules and chart as today, so a stored record can be calculated again.
    func current(_ engine: NailSizingEngine) -> Bool {
        revision == engine.revision && chartName == engine.chart.name && buffer == engine.chart.buffer
            && widths(matching: engine) == engine.chart.widths
    }
    private(set) var attempts = [Alignment]()
    private(set) var arches = [Arch](repeating: .normal, count: 10)
    private(set) var estimates = [Int: NailSizingEngine.Estimate]()
    private(set) var sets = [Int: String]()
    // Optional fields let build 13 data decode without migration or recalculation.
    private(set) var profiles: [Int: Double]?
    private(set) var references: [Int: Double]?
    // How each photographed curve was read, and the build that made this record.
    private(set) var looks: [Int: ArchLook]?
    private(set) var build: String?

    init(mode: SizingMode, display: PhysicalDisplay, engine: NailSizingEngine) {
        id = UUID()
        date = Date()
        self.display = display
        self.mode = mode
        revision = engine.revision
        chartName = engine.chart.name
        buffer = engine.chart.buffer
        tipWidths = engine.chart.widths
        build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String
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

    // Careful looks at one nail through the same glass seldom differ by more than this, in mm.
    static let agreement = 0.5

    /// Readings behind the current size of a finger, oldest first. A check joins the reading
    /// before it. Any other attempt, or a skip, starts over.
    func readings(_ slot: Int) -> [Alignment] {
        var group = [Alignment]()
        for item in attempts.reversed() where item.slot == slot {
            guard item.screen != nil else { break }
            group.append(item)
            if item.check != true { break }
        }
        return group.reversed()
    }

    /// The readings that back up the newest one. Only these are averaged.
    func agreeing(_ slot: Int) -> [Alignment] {
        let group = readings(slot)
        guard let newest = group.last?.screen else { return [] }
        return group.filter { abs(($0.screen ?? .infinity) - newest) <= Self.agreement + 1e-6 }
    }

    func settled(_ slot: Int) -> Bool { agreeing(slot).count > 1 }

    /// Most telling reason first.
    func issues(_ slot: Int) -> [SizingIssue] {
        guard !mode.trial, let row = latest(slot) else { return [] }
        guard row.screen != nil, let estimate = estimates[row.target] else { return [.missing] }
        var found = [SizingIssue]()
        let widths = readings(slot).compactMap(\.screen)
        if widths.count > 1 && !settled(slot) {
            found.append(.readings(abs(widths[widths.count-1] - widths[widths.count-2])))
        }
        if referenceNeedsReview(row.target), let reference = references?[row.target] {
            found.append(.reference(estimate.arc - reference))
        }
        found += NailSizingEngine.doubts(estimates.mapValues(\.arc))[row.target] ?? []
        if estimate.outside { found.append(.outside) }
        if estimate.code == nil { found.append(.uncharted) }
        if row.eye?.origin == .fallback { found.append(.eye) }
        if let boundary = estimate.boundary { found.append(.boundary(boundary.code)) }
        return found
    }

    /// One more look could change or settle this size. A face the camera missed once is often
    /// missed again, so that alone never sends anyone back.
    func needsCheck(_ slot: Int) -> Bool {
        !readings(slot).isEmpty && !settled(slot) && issues(slot).contains { $0 != .eye }
    }
    var unsettled: [Int] { mode.targets.indices.filter(needsCheck) }

    /// Where a check opens. It closes in from the side opposite to the last reading, so the habit
    /// of stopping early on one side is not repeated.
    func checkOpening(_ slot: Int, engine: NailSizingEngine) -> Double? {
        guard let row = latest(slot), let width = row.screen else { return nil }
        let from = row.suggestedOpening ?? engine.fingers[row.target % 5].start
        let away = width >= from ? 0.8 : -0.8
        let next = (5...22).contains(width + away) ? width + away : width - away
        return (next * 10).rounded() / 10
    }

    /// First finger without an attempt, for a run that was interrupted.
    var next: Int? { mode.targets.indices.first { latest($0) == nil } }
    var measured: Int { rows.filter { $0.screen != nil }.count }

    /// Openings that can still teach the caliper after a pause. A width accepted as proposed says nothing new.
    var lessons: [PersonalFit.Sample] {
        rows.compactMap { row in
            guard let width = estimates[row.target]?.opening,
                  row.check == true || !(row.suggestedOpening.map { abs($0 - width) < 0.05 } ?? false) else { return nil }
            return PersonalFit.Sample(target: row.target, width: width)
        }
    }

    func spread(target: Int) -> Double? {
        let values = rows.filter { $0.target == target }.compactMap(\.screen)
        guard values.count == 3, let maximum = values.max(), let minimum = values.min() else { return nil }
        return maximum - minimum
    }

    mutating func record(slot: Int, width: Double?, shift: Double, sideways: Bool,
                         elapsed: Double, engine: NailSizingEngine, eye: EyeReading? = nil,
                         suggestion: Double? = nil, check: Bool = false) {
        guard mode.targets.indices.contains(slot), elapsed.isFinite, elapsed >= 0,
              display.pointsPerMM != nil, (-8...8).contains(shift),
              mode != .trialA || shift == 0,
              width.map({ (5...22).contains($0) }) ?? true else { return }
        let target = mode.targets[slot]
        let reading = eye ?? EyeReading(mm: engine.eyeMM, origin: .manualDefault)
        guard reading.valid else { return }
        // A check adds to a reading. Without one, or without a width, there is nothing to add to.
        guard !check || (!mode.trial && width != nil && !readings(slot).isEmpty) else { return }
        if width == nil {
            // The photographed curve is a ratio, so it outlives a corrected width but not a skipped nail.
            profiles?[target] = nil
            looks?[target] = nil
            references?[target] = nil
        }
        attempts.append(Alignment(slot: slot, target: target, screen: width,
                                  shift: shift, sideways: sideways, elapsed: elapsed,
                                  eye: mode.trial || width == nil ? nil : reading,
                                  suggestedOpening: mode.trial || width == nil ? nil : suggestion,
                                  check: check ? true : nil))
        recalculate(engine)
    }

    mutating func choose(_ arch: Arch, target: Int? = nil, engine: NailSizingEngine) {
        if let target {
            guard arches.indices.contains(target) else { return }
            profiles?[target] = nil
            looks?[target] = nil
            arches[target] = arch
        } else {
            // A curve photographed on one nail outranks the general choice for the hand.
            arches = Array(repeating: arch, count: 10)
        }
        recalculate(engine)
    }

    mutating func applyProfile(_ alpha: Double, target: Int, engine: NailSizingEngine, look: ArchLook? = nil) {
        guard estimates[target] != nil, (0...0.5).contains(alpha), look?.valid ?? true else { return }
        if profiles == nil { profiles = [:] }
        profiles?[target] = alpha
        // The notes belong to this reading. An older photo's notes never stay with a newer ratio.
        if looks == nil, look != nil { looks = [:] }
        looks?[target] = look
        recalculate(engine)
    }

    /// Kept squares of photos that this record points to.
    var photos: [String] { (looks ?? [:]).sorted { $0.key < $1.key }.compactMap(\.value.photo) }

    /// The drawing that the photographed nails point to. A hint for the fingers without a photo.
    func photographed(_ engine: NailSizingEngine) -> Arch? {
        let levels = (profiles ?? [:]).sorted { $0.key < $1.key }
            .compactMap { engine.level(alpha: $0.value, finger: $0.key % 5) }
        guard !levels.isEmpty else { return nil }
        return engine.nearest(levels.reduce(0, +) / Double(levels.count))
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
            if let width = combined(row, engine) {
                estimates[row.target] = engine.estimate(screen: width, finger: row.target % 5, arch: arches[row.target],
                                                        eye: row.eye, alpha: profiles?[row.target])
            }
        }
        for hand in 0...1 {
            sets[hand] = engine.chart.set(for: (0..<5).map { estimates[hand*5+$0]?.code })
        }
    }

    // Mean of the agreeing readings, each one carried over to the viewing distance of the newest.
    private func combined(_ row: Alignment, _ engine: NailSizingEngine) -> Double? {
        let looks = agreeing(row.slot)
        guard looks.count > 1 else { return row.screen }
        func factor(_ item: Alignment) -> Double {
            engine.flattening(finger: item.target % 5, distance: item.eye?.mm ?? engine.eyeMM)
        }
        let total = looks.reduce(0) { $0 + ($1.screen ?? 0) * factor($1) / factor(row) }
        return min(22, max(5, total / Double(looks.count)))
    }

    static let header = "session,time_utc,mode,device,points,pixels,ppi,pt_per_mm,manual,ppi_revision,rules,chart,buffer_mm,attempt,slot,hand,finger,seconds,sideways,shift_mm,screen_mm,latest,arch,flat_mm,arc_mm,code,review,one_tick_boundary,eye_mm,eye_source,arch_ratio,arch_factor,baseline_arc_mm,reference_arc_mm,error_mm,personal_pd,check,readings," + ArchLook.columns + ",app_build"

    /// One line for every attempt, newest facts on the attempt that counts.
    var lines: [String] {
        func number(_ value: Double?) -> String {
            value.map { String(format: "%.4f", locale: Locale(identifier: "en_US_POSIX"), $0) } ?? ""
        }
        func field(_ value: String) -> String { "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\"" }
        var lines = [String]()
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
            fields += [row.check == true ? "true" : "", estimate == nil ? "" : String(agreeing(row.slot).count)]
            fields += ArchLook.fields(estimate == nil ? nil : looks?[row.target]) + [build ?? ""]
            lines.append(fields.map(field).joined(separator: ","))
        }
        return lines
    }

    var csv: String { ([Self.header] + lines).joined(separator: "\r\n") }

    /// Every record in one table, newest first as stored.
    static func csv(_ sessions: [SizingSession]) -> String {
        ([header] + sessions.flatMap(\.lines)).joined(separator: "\r\n")
    }

    var complete: Bool { rows.count == mode.targets.count }
    var valid: Bool { consistent && complete }
    // Everything a stored run must satisfy, finished or not.
    var consistent: Bool {
        arches.count == 10 && display.pointsPerMM != nil &&
        (tipWidths ?? [:]).values.allSatisfy { (1...50).contains($0) } &&
        (profiles ?? [:]).allSatisfy { estimates[$0.key] != nil && (0...0.5).contains($0.value) } &&
        (references ?? [:]).allSatisfy { estimates[$0.key] != nil && (1...40).contains($0.value) } &&
        (looks ?? [:]).allSatisfy { profiles?[$0.key] != nil && $0.value.valid } &&
        attempts.allSatisfy { mode.targets.indices.contains($0.slot) && mode.targets[$0.slot] == $0.target &&
            ($0.eye?.valid ?? true) }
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
        // A record keeps its place when its curve or reference changes later.
        if let index = sessions.firstIndex(where: { $0.id == session.id }) { sessions[index] = session }
        else { sessions.insert(session, at: 0) }
        try write(sessions)
    }

    func delete(_ id: UUID) throws {
        var sessions = try load()
        sessions.removeAll { $0.id == id }
        try write(sessions)
    }

    private func write(_ sessions: [SizingSession]) throws {
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(sessions).write(to: file, options: [.atomic, .completeFileProtection])
    }
}

/// The one unfinished run. A call or a closed app never costs the fingers already measured.
struct SizingDraft {
    var file = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("screen-draft.json")

    /// Only a run on the same ruler and rules can go on.
    func load(display: PhysicalDisplay, engine: NailSizingEngine) -> SizingSession? {
        guard let data = try? Data(contentsOf: file),
              let session = try? JSONDecoder().decode(SizingSession.self, from: data),
              Self.keeps(session), session.display == display, session.revision == engine.revision else { return nil }
        return session
    }

    func save(_ session: SizingSession) throws {
        guard Self.keeps(session) else { return }
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(session).write(to: file, options: [.atomic, .completeFileProtection])
    }

    func clear() { try? FileManager.default.removeItem(at: file) }

    private static func keeps(_ session: SizingSession) -> Bool {
        !session.mode.trial && session.consistent && !session.complete && session.measured > 0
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
