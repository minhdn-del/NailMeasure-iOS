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
    try touchFitChecks(engine, display, zoom)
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

private func touchFitChecks(_ engine: NailSizingEngine, _ display: PhysicalDisplay, _ zoom: PhysicalDisplay) throws {
    typealias Sample = TouchFit.Sample
    check(TouchFit.radius(points: 27, tolerance: 5, unit: 6) == 4.5, "contact in display units")
    for v in [Double.nan, .infinity, -1, 0, 100] {
        check(TouchFit.radius(points: v, tolerance: 0, unit: 6) == nil, "reject bad radius")
    }
    check(TouchFit.radius(points: 27, tolerance: 20, unit: 6) == nil, "reject uncertain contact")
    check(TouchFit.stableRadius([4.2, 4.5, 4.3]) == 4.3, "use median of touch samples")
    check(TouchFit.stableRadius([2, 5]) == nil && TouchFit.stableRadius([]) == nil, "reject changing contact")
    let thumb = Sample(target: 0, radius: 4.5, width: 14.2)
    let index = Sample(target: 1, radius: 4.5, width: 11.2)
    func predict(_ samples: [Sample], _ radius: Double = 4.5) -> Double? {
        TouchFit(samples: samples).predict(target: 2, radius: radius, engine: engine)
    }
    check(predict([]) == nil && predict([thumb]) == nil && predict([thumb,thumb]) == nil, "require independent targets")
    check(predict([thumb, index]) == 11.7, "personal size for middle finger")
    check(predict([thumb, index], 9.9) == nil, "no similar touches")
    check(predict([thumb, Sample(target: 1, radius: 4.5, width: 8.4)]) == nil, "decline inconsistent examples")
    let distinct = [Sample(target: 0, radius: 5.5, width: 15), Sample(target: 1, radius: 3.5, width: 10)]
    check((predict(distinct, 5.5) ?? 0) > (predict(distinct, 3.5) ?? 22), "contact signal changes inference")
    check(TouchFit.label(target: 2, radius: 4.5, width: 11.7, suggestion: 11.7, engine: engine) == nil,
          "do not train on unchanged predictions")
    check(TouchFit.label(target: 2, radius: 4.5, width: 11.9, suggestion: 11.7, engine: engine)?.width == 11.9,
          "learn a confirmed correction")
    check(TouchFit.label(target: 1, radius: nil, width: 10, suggestion: nil, engine: engine) == nil, "no touch, no label")
    let model = TouchFit.Profile(display: display, revision: engine.revision, samples: [thumb,index])
    let encoded = try JSONEncoder().encode(model)
    check(TouchFit.Profile.restore(encoded, display: display, engine: engine) == [thumb,index], "restore personal samples")
    check(TouchFit.Profile.restore(encoded, display: zoom, engine: engine).isEmpty, "isolate display changes")
    check(TouchFit.Profile.restore(Data(), display: display, engine: engine).isEmpty, "empty profile safe")
    var s = SizingSession(mode: .left, display: display, engine: engine)
    s.record(slot: 2, width: 11.9, shift: 0, sideways: false, elapsed: 2, engine: engine, suggestion: 11.7)
    check(s.latest(2)?.suggestedOpening == 11.7 && s.latest(2)?.screen == 11.9, "keep prediction separate from choice")
    s.record(slot: 2, width: nil, shift: 0, sideways: false, elapsed: 2, engine: engine, suggestion: 11.7)
    check(s.latest(2)?.suggestedOpening == nil, "skip discards prediction")
}
