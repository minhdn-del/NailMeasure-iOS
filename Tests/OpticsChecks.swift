import Foundation

func opticsChecks() throws {
    for unit in [5.4, 6.04, 6.42] {
        for shift in [-8.0, 0, 8] {
            for target in [0, 1, 5, 9] {
                let screen = CGSize(width: 320, height: 280)
                let guide = Placement(size: screen, unit: unit, widthMM: 22, shiftMM: shift, target: target, sideways: true)
                check(guide.entry == (target == 0 ? .left : target == 5 ? .right : .bottom), "only thumbs enter from the side")
                check(guide.center - guide.half > 0 && guide.center + guide.half < guide.breadth, "both edges stay visible")
                check(equal(2 * guide.half / unit, 22) && guide.tip <= guide.depth - 18 * unit + 0.0001, "physical opening and fingertip clearance")
                let up = Placement(size: CGSize(width: 390, height: 450), unit: unit, widthMM: 11, shiftMM: shift, target: target, sideways: false)
                check(up.entry == .bottom && equal(up.center, 195 + unit * shift) && up.tip >= 35 * unit, "bottom entry for either hand")
            }
        }
    }
    check(PupilDistance.parse(" 63,5 ") == 63.5 && PupilDistance.parse("60.5") == 60.5, "local decimal PD")
    check(["", "nan", "6e1", "-60", "39.9", "86", "3.5.4"].allSatisfy { PupilDistance.parse($0) == nil }, "reject invalid PD")
    check(EyeFilter.distance(focalPixels: 900, separationPixels: 186, ipd: 65, yaw: 0, pitch: 0) == 900.0*65/186, "personal PD changes distance")
    check(!EyeReading(mm: 330, origin: .fallback, customIPD: true).valid, "do not attribute PD to fallback")
    func distance(_ pixels: Double, yaw: Double = 0, pitch: Double = 0) -> Double? {
        EyeFilter.distance(focalPixels: 900, separationPixels: pixels, ipd: 62, yaw: yaw, pitch: pitch)
    }
    check(distance(186) == 300, "pinhole distance")
    check(distance(186, yaw: 0.3) == nil && distance(186, pitch: -0.3) == nil, "yaw and pitch gate")
    check(distance(100) == nil && distance(300) == nil && distance(.nan) == nil, "reject invalid range and landmarks")
    var filter = EyeFilter()
    check(filter.add(301, at: 1) == nil && filter.add(300, at: 1.2) == nil, "no single frame distance")
    check(filter.add(299, at: 1.4) == 300, "median of stable samples")
    check(filter.add(400, at: 1.6) == nil, "unstable distance")
    check(filter.add(nil, at: 1.8) == nil && filter.add(300, at: 1.9) == nil, "occlusion resets window")
    _ = filter.add(300, at: 2.1)
    check(filter.add(300, at: 3) == nil, "long gap resets window")
    func eye(_ now: Double, enabled: Bool = true) -> EyeReading {
        EyeFilter.reading(distance: 300, timestamp: 3, now: now, enabled: enabled, fallback: 330)
    }
    check(eye(3.1).mm == 300 && eye(3.1).origin == .camera, "fresh camera data")
    check(eye(3.9).mm == 330 && eye(2.5).origin == .fallback, "timeout and future frames")
    check(eye(3.1,enabled: false).origin == .manualDefault, "eye feature off")
    func ratio(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint) -> Double? { try? ArchProfile.ratio([a,b,c]) }
    let left = CGPoint(x: 0.2,y: 0.5), right = CGPoint(x: 0.8,y: 0.5), peak = CGPoint(x: 0.5,y: 0.38)
    check(equal(ratio(left,right,peak)!,0.2), "height / chord")
    check(equal(ratio(CGPoint(x: 0.2,y: 0.3), CGPoint(x: 0.6,y: 0.6), CGPoint(x: 0.46,y: 0.37))!,0.2), "ratio independent of scale and angle")
    check(ratio(left,left,peak) == nil && ratio(right,left,peak) == nil, "invalid endpoints")
    check(ratio(left,right,CGPoint(x: 0.5,y: 0.9)) == nil, "inverted arch")
    check(ratio(left,right,CGPoint(x: 0.5,y: 0.1)) == nil, "impossible height")
    check(ratio(left,right,CGPoint(x: 0.25,y: 0.4)) == nil, "off center")
    let json = try Data(contentsOf: URL(fileURLWithPath: "NailMeasure/nail_size_charts.json"))
    let engine = try NailSizingEngine.load(json)
    let screen = PhysicalDisplay(model: "test", points: 390, pixels: 1170, ppi: 460, revision: "1")
    var run = SizingSession(mode: .right, display: screen, engine: engine)
    for i in 0..<5 {
        run.record(slot: i,width: 11,shift: 0,sideways: false,elapsed: 1,engine: engine,eye: i == 1 ? eye(3.2) : nil)
    }
    let normal = run.estimates[6]!
    check(equal(normal.flat,11*289/300) && equal(normal.baselineArc!,12.122), "per-finger distance and build 13 comparison")
    check(run.estimates[5]?.arc == engine.estimate(screen: 11, finger: 0, arch: .normal)?.arc, "fallback retains original formula")
    run.applyProfile(0.2, target: 6, engine: engine)
    let scanned = run.estimates[6]!
    check(equal(scanned.arc, normal.flat*2.9*atan(0.4)), "replace both curvature factors")
    check(scanned.arc != normal.arc && scanned.baselineArc == normal.baselineArc, "independent control estimate")
    check(run.estimates[7]?.factor == 1.14, "profile does not cross fingers")
    run.setReference(scanned.arc + 0.3, target: 6)
    check(!run.referenceNeedsReview(6), "reference lower boundary inclusive")
    run.setReference(scanned.arc + 0.31, target: 6)
    check(run.referenceNeedsReview(6) && run.flags.contains(6), "short estimate merits review")
    run.setReference(scanned.arc - 0.51, target: 6)
    check(run.referenceNeedsReview(6), "long estimate merits review")
    run.setReference(scanned.arc - 0.50, target: 6)
    check(!run.referenceNeedsReview(6), "reference upper boundary inclusive")
    run.setReference(12, target: 6)
    run.setReference(.infinity, target: 6)
    check(run.references?[6] == 12 && run.csv.contains("\"camera\"") && run.csv.contains("\"0.2000\""), "CSV reference and source")
    if let path = ProcessInfo.processInfo.environment["OPTICS_TEST_EXPORT"] {
        try Data(run.csv.utf8).write(to: URL(fileURLWithPath: path))
    }
    let data = try JSONEncoder().encode(run)
    let decoded = try JSONDecoder().decode(SizingSession.self, from: data)
    check(decoded.valid && decoded.csv == run.csv, "round trip scalars only")
    var old = try JSONSerialization.jsonObject(with: data) as! [String: Any]
    old.removeValue(forKey: "references")
    old.removeValue(forKey: "profiles")
    old["attempts"] = (old["attempts"] as! [[String: Any]]).map { $0.filter { $0.key != "eye" } }
    old["estimates"] = (old["estimates"] as! [String: [String: Any]]).mapValues { $0.filter { !["factor","baselineArc"].contains($0.key) } }
    let legacy = try JSONDecoder().decode(SizingSession.self, from: JSONSerialization.data(withJSONObject: old))
    check(legacy.valid && legacy.profiles == nil && legacy.attempts[1].eye == nil, "decode build 13 schema")
    run.choose(.high, target: 6, engine: engine)
    check(run.profiles?[6] == nil && equal(run.estimates[6]!.arc, normal.arc*1.06), "manual arch supersedes scan")
    run.applyProfile(0.1,target: 6,engine: engine)
    run.record(slot: 1, width: nil, shift: 0, sideways: false, elapsed: 2, engine: engine)
    check(run.profiles?[6] == nil && run.references?[6] == nil && run.estimates[6] == nil, "skip clears scan and reference")
}
