import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

func screenChecks() throws {
    for target in [0, 5, 1] {
        let sideways = target != 1
        let guide = Placement(size: CGSize(width: 390, height: 450), unit: 6,
                              widthMM: 11, shiftMM: 0, target: target, sideways: sideways)
        let contact = [0: CGPoint(x: 110, y: 213), 5: CGPoint(x: 280, y: 213),
                       1: CGPoint(x: 207, y: 350)][target]!
        check(guide.suggestedShift(at: contact) == 2, "2 mm contact in each orientation")
        check(guide.suggestedShift(at: .zero) == nil, "ignore corner contact")
        check(guide.suggestedShift(at: CGPoint(x: target == 0 ? 310 : 80, y: 225)) == nil, "ignore contact outside fingertip")
        for first in [true, false] {
            let sign = first ? 1.0 : -1.0
            for travel in [-120.0, -0.12, 0.31, 120.0] {
                let fit = EdgeFit(width: 11, shift: 7.95).moving(first: first, sideways: sideways, travelMM: travel)
                let after = Placement(size: CGSize(width: 390, height: 450), unit: 6,
                                      widthMM: fit.width, shiftMM: fit.shift, target: target, sideways: sideways)
                let before = guide.center + 7.95 * (sideways ? -6 : 6) + sign * guide.half
                check(equal(after.center + sign * after.half, before), "opposite edge stays fixed")
                check((5...22).contains(fit.width) && abs(fit.shift) <= 8, "fit remains recordable")
            }
            let zone = guide.pull(first: first)
            check(zone.contains(guide.pad(first: first)) && !zone.contains(contact), "pull area holds its pad and spares the fingertip")
            // The halves meet on the centre line and share no area.
            let shared = zone.intersection(guide.pull(first: !first))
            check(shared.width * shared.height < 0.001, "each half of the glass pulls one edge")
        }
    }
    for size in [CGSize(width: 375, height: 301), CGSize(width: 402, height: 466)] {
        for (target, sideways) in [(1, false), (0, true), (5, true)] {
            let guide = Placement(size: size, unit: 6.4, widthMM: 11, shiftMM: 0, target: target, sideways: sideways)
            for first in [true, false] {
                let zone = guide.pull(first: first), pad = guide.pad(first: first)
                check(CGRect(origin: .zero, size: size).contains(zone), "pull area stays on the glass")
                check(zone.contains(CGPoint(x: pad.x - 30, y: pad.y - 30)) && zone.contains(CGPoint(x: pad.x + 30, y: pad.y + 30)),
                      "whole pad responds")
                let corners = [CGPoint(x: zone.minX, y: zone.minY), CGPoint(x: zone.maxX, y: zone.maxY),
                               CGPoint(x: zone.midX, y: zone.midY)]
                check(corners.allSatisfy { guide.suggestedShift(at: $0) == nil }, "a pull never reads as a resting fingertip")
            }
        }
    }
    check(EdgeFit(width: 11, shift: 0).moving(first: true, sideways: false, travelMM: 0.11)
        == EdgeFit(width: 10.9, shift: 0.05), "one fine step")
    func data(_ name: String) throws -> Data {
        try Data(contentsOf: URL(fileURLWithPath: "NailMeasure/"+name+".json"))
    }
    let catalog = try JSONDecoder().decode(PPICatalog.self, from: data("device_ppi_db"))
    check(catalog.models.count == 41 && catalog.models["iPhone14,4"] == 476 && catalog.models["iPhone14,3"] == 458, "device table")
    let display = catalog.display(model: "iPhone15,4", points: 393, pixels: 1179)
    let zoom = catalog.display(model: display.model, points: 393/1.15, pixels: 1179)
    for d in [display,zoom] {
        for mm in [5.0,10,22,50] {
            let physical = mm * (d.pointsPerMM ?? 0) * d.pixels / d.points * 25.4 / 460
            check(equal(physical,mm), "physical width \(mm) at \(d.points) pt")
        }
    }
    check(display.key != zoom.key, "calibration changes with Display Zoom")
    var unknown = catalog.display(model: "?", points: 390, pixels: 1170)
    check(unknown.pointsPerMM == nil, "no guessed PPI")
    unknown.override = 6.1
    check(unknown.pointsPerMM == 6.1, "local calibration")
    unknown.override = .nan
    check(unknown.pointsPerMM == nil, "reject invalid manual calibration")
    check(catalog.display(model: display.model, points: 390, pixels: 0).pointsPerMM == nil, "invalid native width")
    let json = try data("nail_size_charts")
    let engine = try NailSizingEngine.load(json)
    let journal = SizingSession(mode:.left,display:display,engine:engine)
    check(journal.widths(matching:nil)["1"] == 16 && journal.widths(matching:nil)["9"] == 8,
          "journal freezes actual chart widths")
    var oldJournal = try JSONSerialization.jsonObject(with:JSONEncoder().encode(journal)) as! [String:Any]
    oldJournal.removeValue(forKey:"tipWidths")
    func historical() throws -> SizingSession {
        try JSONDecoder().decode(SizingSession.self,from:JSONSerialization.data(withJSONObject:oldJournal))
    }
    let original = try historical()
    check(original.widths(matching:engine)["1"] == 16,"compatible older journal uses matching chart")
    oldJournal["revision"] = "unknown"
    let different = try historical()
    check(different.widths(matching:engine).isEmpty,"unknown archived chart never receives a guessed size")
    try personalFitChecks(engine, display, zoom)
    try secondLookChecks(engine, display, zoom)
    let broken = String(decoding: json, as: UTF8.self).replacingOccurrences(of: "330", with: "0")
    check((try? NailSizingEngine.load(Data(broken.utf8))) == nil, "reject invalid rules")
    for (i,arch) in Arch.allCases.enumerated() {
        let e = engine.estimate(screen: 11, finger: 1, arch: arch)!
        check(equal(e.flat,10.633333) && equal(e.arc,[11.5159,12.122,12.84932][i])
            && e.code == ["5","4","3"][i], "index parallax, arc and size \(arch)")
    }
    let thumbDefault = engine.estimate(screen: 14, finger: 0, arch: .normal)
    check(thumbDefault?.code == "1" && thumbDefault?.boundary?.code == "2", "one tick can change nominal thumb size")
    check(engine.estimate(screen: 11, finger: 1, arch: .normal)?.boundary == nil, "no misleading boundary warning")
    let edge = engine.estimate(screen: 15.8, finger: 0, arch: .normal)
    check(edge?.code == "0" && edge?.boundary != nil && edge?.boundary?.code == nil, "one tick beyond chart")
    check(engine.estimate(screen: .nan, finger: 2, arch: .normal) == nil &&
          engine.estimate(screen: 12, finger: -1, arch: .flat) == nil, "bad input")
    check(engine.estimate(screen: 22, finger: 4, arch: .high)?.outside == true, "finger limits")
    check(NailSizingEngine.curvatureFactor(height: 0, chord: 10) == 1, "flat arch")
    check(equal(NailSizingEngine.curvatureFactor(height: 5, chord: 10)!, .pi/2), "semicircle")
    check(NailSizingEngine.curvatureFactor(height: 2, chord: 10) == NailSizingEngine.curvatureFactor(height: 4, chord: 20), "scale invariant")
    check(NailSizingEngine.curvatureFactor(height: 2, chord: 0) == nil, "reject empty chord")
    for finger in 0..<5 {
        for arch in Arch.allCases {
            let drawn = NailSizingEngine.curvatureFactor(height: engine.rise(arch, finger: finger), chord: 1)!
            check(equal(drawn, engine.fingers[finger].factor * engine.curvature[arch.rawValue]!), "drawn curve matches the calculated one")
        }
    }
    check(abs(engine.rise(.flat, finger: 2) - 0.179) < 0.001 && abs(engine.rise(.high, finger: 2) - 0.288) < 0.001, "proportions of the drawings")
    check(engine.chart.size(arc: 11.75) == "5" && engine.chart.size(arc: 11.7501) == "4", "threshold without premature rounding")
    check(engine.chart.size(arc: 16.751) == nil, "no undersized fallback")
    for (name,codes) in engine.chart.sets {
        check(engine.chart.set(for: codes) == name, "exact match \(name)")
    }
    check(engine.chart.set(for: ["1","5","4","6",nil]) == nil, "incomplete hand")
    check(NailSizingEngine.review([0:10,2:10,3:9,4:9,5:12.1]) == [0,2,3,4,5], "review inverted and unequal pairs")
    check(NailSizingEngine.review([0:12,5:14]).isEmpty, "two mm difference allowed")
    var s = SizingSession(mode: .both, display: display, engine: engine)
    for i in 0..<10 {
        let width = [15.0,10.5,11.4,9.5,7.5][i%5]
        s.record(slot: i, width: width, shift: 0, sideways: false, elapsed: 2, engine: engine)
    }
    check(s.valid && s.estimates.count == 10 && s.seconds == 20, "ten finger session")
    let other = s.estimates[6]?.arc
    s.choose(.flat, target: 1, engine: engine)
    check(s.estimates[1]?.arc != other && s.estimates[6]?.arc == other, "individual arch")
    s.record(slot: 1, width: nil, shift: 0, sideways: false, elapsed: 1, engine: engine)
    check(s.estimates[1] == nil && s.rows.count == 10 && s.attempts.count == 11, "keep prior attempt and remove stale size")
    check(s.csv.contains("\"iPhone15,4\"") && s.csv.components(separatedBy: "\r\n").count == 12, "quoted CSV")
    var trial = SizingSession(mode: .trialA, display: display, engine: engine)
    trial.record(slot: 0, width: 11, shift: 1, sideways: false, elapsed: 1, engine: engine)
    check(trial.attempts.isEmpty, "fixed center in trial A")
    for slot in 0..<9 {
        trial.record(slot: slot, width: slot == 3 ? nil : 10+Double(slot%3)*0.2, shift: 0, sideways: false, elapsed: 1, engine: engine)
    }
    check(trial.valid && trial.estimates.isEmpty && equal(trial.spread(target: 0)!, 0.4) && trial.spread(target: 1) == nil, "blind trial and incomplete groups")
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: file) }
    let oldPhoto = Data("""
    [{"id":"7E1EF71E-4422-42F0-9E3F-78986B0D3D21","date":100,"left":true,"chart":"test","simulated":false,
      "rows":[{"finger":1,"flat":10,"arc":11,"review":false},{"finger":2,"flat":11,"arc":12,"review":false},
              {"finger":3,"flat":9,"arc":10,"review":false},{"finger":4,"flat":8,"arc":9,"review":false}]}]
    """.utf8)
    try oldPhoto.write(to: file)
    let decodedPhoto = try ArchivedMeasurement.load(file: file)
    check(decodedPhoto.first?.rows.first?.flat == 10, "read old photo sizes")
    check(try Data(contentsOf: file) == oldPhoto, "preserve old photo file exactly")
    try FileManager.default.removeItem(at: file)
    let store = SizingStore(file: file)
    try store.save(s)
    try store.save(s)
    try store.save(trial)
    let saved = try store.load()
    check(saved.count == 2 && saved.last?.csv == s.csv, "separate history and idempotent save")
    let bad = Data("unreadable".utf8)
    try bad.write(to: file)
    let rejected = (try? store.save(s)) == nil
    let unchanged = try Data(contentsOf: file)
    check(rejected && unchanged == bad, "never overwrite unreadable file")
}

// A check is averaged with the reading it confirms. A plain new measurement still replaces it.
private func secondLookChecks(_ engine: NailSizingEngine, _ display: PhysicalDisplay, _ zoom: PhysicalDisplay) throws {
    func arc(_ width: Double, _ finger: Int) -> Double { engine.estimate(screen: width, finger: finger, arch: .normal)!.arc }
    var s = SizingSession(mode: .left, display: display, engine: engine)
    func add(_ slot: Int, _ width: Double?, check: Bool = false, suggestion: Double? = nil, eye: EyeReading? = nil) {
        s.record(slot: slot, width: width, shift: 0, sideways: false, elapsed: 2, engine: engine, eye: eye,
                 suggestion: suggestion, check: check)
    }
    add(0, 14, check: true)
    check(s.attempts.isEmpty, "nothing to check before a first reading")
    add(0, 14)
    check(s.next == 1 && s.measured == 1 && !s.complete && s.consistent && !s.valid, "unfinished run is consistent")
    check(s.issues(0) == [.boundary("2")] && s.unsettled == [0], "one tick from another code asks for a second look")
    check(s.checkOpening(0, engine: engine) == 14.8 && s.checkOpening(1, engine: engine) == nil, "check opens away from the reading")
    add(0, 14.2, check: true, suggestion: 14.8)
    check(equal(s.estimates[0]!.arc, arc(14.1, 0)) && s.settled(0) && s.unsettled.isEmpty, "two close readings are averaged")
    check(s.readings(0).map(\.screen) == [14, 14.2] && s.latest(0)?.screen == 14.2, "both readings stay in the record")
    check(s.checkOpening(0, engine: engine) == 13.4, "the next look closes in from the other side")
    add(0, 14.9, check: true)
    check(equal(s.estimates[0]!.arc, arc(14.9, 0)) && !s.settled(0) && s.unsettled == [0], "a far reading stands alone and asks again")
    if case .readings(let gap)? = s.issues(0).first { check(equal(gap, 0.7), "gap between the last two readings") }
    else { check(false, "disagreement comes first") }
    add(0, 14.8, check: true)
    check(equal(s.estimates[0]!.arc, arc(14.85, 0)) && s.settled(0), "two of four agree with the newest")
    add(0, nil, check: true)
    check(s.latest(0)?.screen == 14.8, "skipping a check keeps the reading")
    add(0, 14.4)
    check(s.estimates[0]?.arc == arc(14.4, 0) && s.readings(0).count == 1, "measuring again starts over")
    add(1, 11)
    check(s.issues(1).isEmpty && s.unsettled.isEmpty, "a clear size needs no second look")
    add(1, 10.5, check: true)
    check(equal(s.estimates[1]!.arc, arc(10.75, 1)), "half a millimetre still agrees")
    add(2, 15.5)
    check(s.issues(0).first == .thumb && s.issues(2).first == .thumb && s.issues(2).contains(.outside), "reasons name the odd pair")
    add(2, nil)
    check(s.issues(2) == [.missing] && !s.unsettled.contains(2) && s.measured == 2, "skipped finger is missing, not doubtful")
    add(3, 9.5)
    add(4, 9.6)
    check(s.issues(4).first == .pinky && s.complete && s.valid && s.next == nil, "pinky wider than ring")
    let lines = s.csv.components(separatedBy: "\r\n")
    let names = lines[0].components(separatedBy: ",")
    func cells(_ line: String) -> [String: String] {
        let values = String(line.dropFirst().dropLast()).components(separatedBy: "\",\"")
        return Dictionary(uniqueKeysWithValues: zip(names, values))
    }
    func has(_ row: [String: String], _ wanted: [String: String]) -> Bool { wanted.allSatisfy { row[$0.key] == $0.value } }
    func width(_ line: String) -> Int { String(line.dropFirst().dropLast()).components(separatedBy: "\",\"").count }
    let rows: [[String: String]] = lines.dropFirst().map(cells)
    check(lines.dropFirst().allSatisfy { width($0) == names.count }, "every CSV line has a value for every column")
    check(Array(names.suffix(3)) == ["arch_marks", "arch_photo", "app_build"] && has(rows[1], ["check": "true", "readings": ""]), "CSV marks a check")
    check(rows.contains { has($0, ["screen_mm": "10.5000", "latest": "true", "check": "true", "readings": "2"]) },
          "CSV counts the readings behind a size")

    // The same nail looks wider on glass from a closer eye. Compare like with like.
    var near = SizingSession(mode: .right, display: display, engine: engine)
    near.record(slot: 1, width: 11.5, shift: 0, sideways: false, elapsed: 1, engine: engine, eye: EyeReading(mm: 250, origin: .camera))
    near.record(slot: 1, width: 11.3, shift: 0, sideways: false, elapsed: 1, engine: engine, eye: EyeReading(mm: 400, origin: .camera), check: true)
    check(equal(near.estimates[6]!.flat, (11.5*239/250 + 11.3*389/400)/2), "average at a common viewing distance")
    let twoHands = NailSizingEngine.doubts([1: 10, 6: 12.5])
    check(twoHands == [1: [.hands(2.5)], 6: [.hands(2.5)]], "difference between hands")

    // Lessons survive a pause. A width accepted as proposed is not a lesson.
    var run = SizingSession(mode: .both, display: display, engine: engine)
    run.record(slot: 0, width: 14.4, shift: 0, sideways: false, elapsed: 1, engine: engine)
    run.record(slot: 1, width: 11.2, shift: 0, sideways: false, elapsed: 1, engine: engine, suggestion: 11.2)
    run.record(slot: 2, width: 12, shift: 0, sideways: false, elapsed: 1, engine: engine, suggestion: 11.8)
    check(run.lessons == [PersonalFit.Sample(target: 0, width: 14.4), PersonalFit.Sample(target: 2, width: 12)], "lessons after a pause")

    let draft = SizingDraft(file: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString))
    defer { draft.clear() }
    check(draft.load(display: display, engine: engine) == nil, "no draft at first")
    try draft.save(run)
    let resumed = draft.load(display: display, engine: engine)
    check(resumed?.id == run.id && resumed?.next == 3 && resumed?.csv == run.csv, "resume exactly where the run stopped")
    check(draft.load(display: zoom, engine: engine) == nil, "never resume on another ruler")
    try draft.save(s)
    check(draft.load(display: display, engine: engine)?.id == run.id, "a finished run is a record, not a draft")
    draft.clear()
    check(draft.load(display: display, engine: engine) == nil, "draft cleared")

    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: file) }
    let store = SizingStore(file: file)
    try store.save(s)
    var second = SizingSession(mode: .right, display: display, engine: engine)
    for slot in 0..<5 { second.record(slot: slot, width: 11, shift: 0, sideways: false, elapsed: 1, engine: engine) }
    try store.save(second)
    s.applyProfile(0.2, target: 3, engine: engine)
    let photographed = s.estimates[3]?.arc
    s.choose(.high, engine: engine)
    check(s.estimates[3]?.arc == photographed && equal(s.estimates[4]!.arc, arc(9.6, 4)*1.06), "general choice keeps a photographed curve")
    add(3, 9.7)
    check(s.profiles?[3] == 0.2, "a corrected width keeps the photographed curve")
    try store.save(s)
    let listed = try store.load()
    check(listed.map(\.id) == [second.id, s.id] && listed[1].profiles?[3] == 0.2, "an updated record keeps its place")
    try store.delete(second.id)
    let left = try store.load()
    check(left.map(\.id) == [s.id], "delete one record only")

    // How a photographed curve was read stays with the record, and goes when the curve goes.
    let look = ArchLook(reading: .pinned, coverage: 0.97, scatter: 0.0031, circle: 0.18, refusal: "double", lean: -6,
                        zoom: 3.2, seconds: 14.5, marks: [0.2, 0.6, 0.8, 0.6, 0.5, 0.41], photo: "vom-20261224-101500-000-L4.png")
    s.applyProfile(0.19, target: 3, engine: engine, look: look)
    check(s.looks?[3] == look && s.photos == ["vom-20261224-101500-000-L4.png"] && s.valid, "a record keeps how its curve was read")
    let noted: [[String: String]] = s.csv.components(separatedBy: "\r\n").dropFirst().map(cells).filter { $0["arch_reading"] == "pinned" }
    let wanted = ["finger": "3", "latest": "true", "arch_refusal": "double", "arch_lean_deg": "-6.0000", "arch_circle": "0.1800",
                  "arch_cover": "0.9700", "arch_marks": "0.2000 0.6000 0.8000 0.6000 0.5000 0.4100",
                  "arch_photo": "vom-20261224-101500-000-L4.png"]
    check(noted.count == 1 && has(noted[0], wanted), "CSV carries the notes on the line of the finger that counts")
    try store.save(s)
    check(try store.load().first?.looks?[3] == look, "notes survive the store")
    var bad = look; bad.marks = [0.2, 0.6, 0.8]
    s.applyProfile(0.21, target: 3, engine: engine, look: bad)
    check(s.profiles?[3] == 0.19 && s.looks?[3] == look, "notes that make no sense change nothing")
    for name in ["../a.png", ".hidden.png", "a/b.png", "", "ảnh.png", "a b.png"] {
        bad = look; bad.photo = name
        check(!bad.valid, "photo name \(name.debugDescription) is refused")
    }
    bad = look; bad.scatter = .nan
    check(!bad.valid, "notes with a value that is not a number are refused")
    s.applyProfile(0.2, target: 3, engine: engine)
    check(s.profiles?[3] == 0.2 && s.looks?[3] == nil, "a curve applied without notes drops the old notes")
    s.applyProfile(0.19, target: 3, engine: engine, look: look)
    s.choose(.flat, target: 3, engine: engine)
    check(s.profiles?[3] == nil && s.looks?[3] == nil && s.valid, "choosing a drawing drops the photo and its notes")
    s.applyProfile(0.19, target: 3, engine: engine, look: look)
    add(3, nil)
    check(s.looks?[3] == nil && s.valid, "a skipped finger drops its notes")

    // Records written before the notes existed still open, and every record fits one table.
    let plain = try JSONSerialization.jsonObject(with: JSONEncoder().encode(second)) as? [String: Any] ?? [:]
    var older = plain
    older["looks"] = nil; older["build"] = nil
    let reopened = try JSONDecoder().decode(SizingSession.self, from: JSONSerialization.data(withJSONObject: older))
    check(reopened.valid && reopened.looks == nil && reopened.build == nil && reopened.csv == second.csv, "a record from an older build opens as it was")
    let table = SizingSession.csv([second, s]).components(separatedBy: "\r\n")
    let headings = table.filter { $0 == SizingSession.header }.count
    check(table[0] == SizingSession.header && table.count == 1 + second.lines.count + s.lines.count && headings == 1,
          "several records share one table and one heading")

    // The log of a field trial: every marked photo, applied or not, and the square that was looked at.
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    defer { try? FileManager.default.removeItem(at: folder) }
    let log = TrialLog(folder: folder)
    check(log.load().isEmpty && log.photos([]).isEmpty, "no trial at first")
    let moment = Date(timeIntervalSince1970: 1_798_107_300.25)
    check(TrialLog.name(moment, target: 3) == "vom-20261224-101500-250-L4.png" && TrialLog.name(moment, target: 9).hasSuffix("-R5.png"),
          "a kept square is named by its time and finger")
    var kept = look; kept.photo = TrialLog.name(moment, target: 3)
    try log.add(TrialLog.Entry(time: moment, target: 3, applied: 0.19, look: kept, build: "29"), png: Data([1, 2, 3]))
    var refused = look; refused.reading = .traced; refused.photo = nil; refused.coverage = nil; refused.scatter = nil
    try log.add(TrialLog.Entry(time: moment.addingTimeInterval(60), target: 8, applied: nil, look: refused, build: "29"), png: nil)
    let entries = log.load()
    check(entries.count == 2 && entries[0].look == kept && entries[1].applied == nil, "a trial keeps applied photos and those left behind")
    let squares: [String] = log.photos(entries).map(\.lastPathComponent)
    let bytes: Data? = log.photos(entries).first.flatMap { try? Data(contentsOf: $0) }
    check(squares == ["vom-20261224-101500-250-L4.png"] && bytes == Data([1, 2, 3]), "the square is kept byte for byte")
    let trial = TrialLog.csv(entries).components(separatedBy: "\r\n")
    let columns = trial[0].components(separatedBy: ",").count
    check(trial.count == 3 && trial[0].hasPrefix("time_utc,hand,finger,outcome,arch_ratio,arch_reading") && trial[0].hasSuffix("arch_photo,app_build"),
          "the trial table has its own heading")
    check(trial[1].contains("\"left\",\"3\",\"applied\",\"0.1900\",\"pinned\"") && trial[2].contains("\"right\",\"3\",\"left\",\"\",\"traced\""),
          "the trial table says which photos were applied and which were left")
    check(trial.dropFirst().allSatisfy { width($0) == columns }, "every line of the trial table has a value for every column")
    let out = folder.appendingPathComponent("out", isDirectory: true)
    let files = try log.export([second, s], to: out)
    let sent: [String] = files.map(\.lastPathComponent)
    check(sent == ["Do-mong-ho-so.csv", "Do-mong-anh-vom.csv", "vom-20261224-101500-250-L4.png"], "one set of files for one message")
    let written = try Data(contentsOf: files[0])
    check(written == Data([0xEF, 0xBB, 0xBF]) + Data(SizingSession.csv([second, s]).utf8), "the records table starts with the mark a spreadsheet needs")
    let bare: [String] = try log.export([], to: out).map(\.lastPathComponent)
    check(bare == ["Do-mong-anh-vom.csv", "vom-20261224-101500-250-L4.png"], "no records, no empty table")
    var sneaky = look; sneaky.photo = "../outside.png"
    try log.add(TrialLog.Entry(time: moment, target: 1, applied: nil, look: sneaky, build: nil), png: Data([9]))
    let escaped = FileManager.default.fileExists(atPath: folder.deletingLastPathComponent().appendingPathComponent("outside.png").path)
    check(log.load().count == 2 && !escaped, "a name that leads out of the folder is never written or read back")
    for n in 0..<(TrialLog.limit + 3) {
        var next = look; next.photo = TrialLog.name(moment.addingTimeInterval(Double(100 + n)), target: 2)
        try log.add(TrialLog.Entry(time: moment.addingTimeInterval(Double(100 + n)), target: 2, applied: nil, look: next, build: nil), png: Data([7]))
    }
    let capped = log.load()
    let first = FileManager.default.fileExists(atPath: folder.appendingPathComponent("vom-20261224-101500-250-L4.png").path)
    check(capped.count == TrialLog.limit && !first && log.photos(capped).count == TrialLog.limit, "the oldest entries and their squares make room")
    log.clear()
    check(log.load().isEmpty && !FileManager.default.fileExists(atPath: folder.path), "clearing a trial leaves nothing behind")
    check(try store.load().map(\.id) == [s.id], "clearing a trial leaves the records alone")
}

private func personalFitChecks(_ engine: NailSizingEngine, _ display: PhysicalDisplay, _ zoom: PhysicalDisplay) throws {
    typealias Sample = PersonalFit.Sample
    func guess(_ samples: [Sample], _ target: Int) -> PersonalFit.Guess? {
        PersonalFit(samples: samples).guess(target: target, engine: engine)
    }
    func surprise(_ samples: [Sample], _ target: Int, _ width: Double) -> Double? {
        PersonalFit(samples: samples).surprise(target: target, width: width, engine: engine)
    }
    let first = guess([], 0)
    check(first?.width == 14 && first?.learned == 0 && equal(first?.spread ?? 0, 1.637712),
          "first finger opens at the starting width")
    check(guess([], 4)?.width == 8.5 && equal(guess([], 4)?.spread ?? 0, 1.0225), "narrow fingers vary less in mm")
    check(guess([], 10) == nil && guess([], -1) == nil, "reject unknown fingers")
    let thumb = Sample(target: 0, width: 15.4)
    let index = guess([thumb], 1), mirror = guess([thumb], 5)
    check(index?.width == 11.7 && index?.learned == 1 && equal(index?.spread ?? 0, 1.008245),
          "one wide thumb opens the index wider")
    check(mirror?.width == 15.2 && equal(mirror?.spread ?? 0, 0.861473), "same finger on the other hand follows closely")
    check((guess([Sample(target: 0, width: 12.6)], 1)?.width ?? 99) < 11, "a narrow thumb closes the index")
    check(guess([Sample(target: 0, width: 14)], 3)?.width == 10.5, "an average thumb leaves the others at their start")
    let hand = [15.0, 11.8, 12.4, 11.2, 9.1].enumerated().map { Sample(target: $0.offset, width: $0.element) }
    let other = (5..<10).map { guess(hand, $0) }
    check(other[0]?.width == 15 && other[2]?.width == 12.3 && other[3]?.width == 11.2 && other[4]?.width == 9.1
          && other.allSatisfy { $0?.learned == 5 }, "second hand opens near the first")
    check(equal(other[1]?.spread ?? 0, 0.679071) && equal(other[4]?.spread ?? 0, 0.570004), "five fingers narrow the doubt")
    check(guess([thumb, Sample(target: 1, width: 9)], 1) == index, "a finger measured again never vouches for itself")
    let remembered = Sample(target: 1, width: 12, offset: nil, carried: true)
    check(guess([remembered], 1)?.width == 11.9 && equal(guess([remembered], 1)?.spread ?? 0, 0.485239),
          "a remembered nail opens almost where it was")
    check(guess([thumb, Sample(target: 1, width: 9), remembered], 1)?.learned == 2, "memory still counts while measuring again")
    check(guess([Sample(target: 0, width: 40)], 1)?.learned == 0 && guess([Sample(target: 12, width: 11)], 1)?.learned == 0,
          "ignore impossible samples")
    check(guess([Sample(target: 0, width: 22), Sample(target: 5, width: 22)], 1)?.width ?? 0 <= 22, "stay on the ruler")
    check(surprise([thumb], 1, 16) == nil, "one finger is not enough to question another")
    check(equal(surprise(hand, 6, 11.9) ?? 0, 0.208539), "an expected opening raises no question")
    check(equal(surprise(hand, 6, 14.5) ?? 0, 4.037297) && equal(surprise(hand, 9, 12) ?? 0, 5.134512),
          "finger outline instead of nail edge stands out")
    check(surprise(hand, 6, 30) == nil && surprise(hand, 11, 12) == nil, "no verdict on bad input")
    check(PersonalFit.solve([[2, 1], [1, 3]], [3, 5]).map { equal($0[0], 0.8) && equal($0[1], 1.4) } == true, "solve small systems")
    check(PersonalFit.solve([[1, 1], [1, 1]], [1, 2]) == nil && PersonalFit.solve([[1]], [1, 2]) == nil, "refuse singular systems")

    func lean(_ offsets: [Double?]) -> Double {
        PersonalFit(samples: offsets.enumerated().map { Sample(target: $0.offset, width: 11, offset: $0.element) }).offset()
    }
    check(lean([]) == 0 && lean([0.7]) == 0 && lean([nil, nil]) == 0, "no habit from one finger")
    check(lean([0.4, 0.6]) == 0.5 && lean([0.4, 0.9, 0.5]) == 0.5, "carry the usual sideways nudge")
    check(lean([-0.6, 0.9]) == 0, "no habit when fingers disagree")
    check(lean([2.6, 3.4]) == 2 && lean([-3, -2.4]) == -2, "bounded nudge")
    check(PersonalFit(samples: [Sample(target: 0, width: 14, offset: 1, carried: true),
                                Sample(target: 1, width: 11, offset: 1, carried: true)]).offset() == 0,
          "an old session says nothing about today's viewpoint")

    var follower = ContactFollower()
    check(follower.anchor == nil && follower.move(1, at: 0) == 0, "nothing to follow before a fingertip rests")
    check(follower.place(2, at: 0) == 0 && follower.anchor == 2, "first contact ties the lines")
    check(follower.move(2.4, at: 0.1) == 0 && follower.anchor == 2, "ignore the wander of a resting finger")
    check(equal(follower.move(2.7, at: 0.2), 0.7) && follower.anchor == 2.7, "a slide moves the lines")
    check(equal(follower.move(2.8, at: 0.3), 0.1), "keep following during the slide")
    check(follower.move(2.9, at: 0.7) == 0 && equal(follower.anchor ?? 0, 2.8), "settle once the finger rests")
    follower.lift()
    check(equal(follower.place(-1, at: 2), -3.8) && follower.anchor == -1, "a new placement carries the lines along")
    follower.reset()
    check(follower.anchor == nil && follower.place(5, at: 3) == 0, "next finger starts fresh")

    let model = PersonalFit.Profile(display: display, revision: engine.revision,
                                    samples: [thumb, Sample(target: 1, width: 11.2, offset: 0.4)])
    let encoded = try JSONEncoder().encode(model)
    let restored = PersonalFit.Profile.restore(encoded, display: display, engine: engine)
    check(restored.map(\.width) == [15.4, 11.2] && restored.allSatisfy { $0.carried == true && $0.offset == nil },
          "restore widths as memory, without the old viewpoint")
    check(PersonalFit.Profile.restore(encoded, display: zoom, engine: engine).isEmpty, "isolate display changes")
    check(PersonalFit.Profile.restore(Data(), display: display, engine: engine).isEmpty, "empty profile safe")
    // Build 24 and earlier stored the touch radius with every sample.
    var old = try JSONSerialization.jsonObject(with: encoded) as! [String: Any]
    let earlier: [[String: Any]] = [["target": 0, "radius": 4.5, "width": 14.2], ["target": 1, "radius": 4.5, "width": 11.2]]
    old["samples"] = earlier
    let legacy = PersonalFit.Profile.restore(try JSONSerialization.data(withJSONObject: old), display: display, engine: engine)
    check(legacy.map(\.width) == [14.2, 11.2] && guess(legacy, 0)?.width == 14.2 && guess(legacy, 2)?.width == 11.6,
          "keep samples confirmed in earlier builds")
    let twice: [[String: Any]] = [["target": 0, "width": 14.2], ["target": 0, "width": 14.4]]
    old["samples"] = twice
    check(PersonalFit.Profile.restore(try JSONSerialization.data(withJSONObject: old), display: display, engine: engine).isEmpty,
          "reject a profile with one finger twice")
    var s = SizingSession(mode: .left, display: display, engine: engine)
    s.record(slot: 2, width: 11.9, shift: 0, sideways: false, elapsed: 2, engine: engine, suggestion: 11.7)
    check(s.latest(2)?.suggestedOpening == 11.7 && s.latest(2)?.screen == 11.9, "keep prediction separate from choice")
    s.record(slot: 2, width: nil, shift: 0, sideways: false, elapsed: 2, engine: engine, suggestion: 11.7)
    check(s.latest(2)?.suggestedOpening == nil, "skip discards prediction")
}
