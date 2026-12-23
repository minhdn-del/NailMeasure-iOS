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
    // Marks on a round edge of a known height: both ends and a third place along the chord,
    // in a picture that may be rolled, zoomed and moved.
    func round(_ rise: Double, at u: Double, roll: Double = 0, zoom: Double = 0.5) -> [CGPoint] {
        let radius = (0.25 + rise*rise) / (2*rise)
        let up = (radius*radius - (u-0.5)*(u-0.5)).squareRoot() - radius + rise
        func place(_ x: Double, _ y: Double) -> CGPoint {
            let across: Double = x*cos(roll) + y*sin(roll)
            let down: Double = x*sin(roll) - y*cos(roll)
            return CGPoint(x: 0.5 + zoom*across, y: 0.55 + zoom*down)
        }
        return [place(-0.5, 0), place(0.5, 0), place(u-0.5, up)]
    }
    for rise in [0.12, 0.2, 0.23, 0.29] {
        for u in [0.33, 0.42, 0.5, 0.6, 0.67] {
            for roll in [-0.3, 0, 0.26] {
                let found = try? ArchProfile.ratio(round(rise, at: u, roll: roll))
                check(abs((found ?? -1) - rise) < 1e-9, "one curve from any place on a round edge")
            }
        }
    }
    // The height of the third mark alone would read this nail 1.7 % short along its curve.
    let beside = round(0.23, at: 0.65)
    let plain = Double(beside[0].y - beside[2].y) / Double(beside[1].x - beside[0].x)
    let short = NailSizingEngine.curvatureFactor(height: plain, chord: 1)! / NailSizingEngine.curvatureFactor(height: 0.23, chord: 1)!
    check(abs(plain - 0.2127) < 0.0002 && abs(short - 0.9833) < 0.0003, "a mark beside the top lies lower than the top")
    check(abs((try ArchProfile.ratio(beside)) - 0.23) < 1e-9, "the circle through the marks finds the top again")
    // A picture rolled by 15 degrees puts its highest point there.
    let rolled = round(0.23, at: 0.5 + (0.25 + 0.23*0.23)/0.46*sin(15 * Double.pi/180), roll: 15 * Double.pi/180)
    check(abs((try ArchProfile.ratio(rolled)) - 0.23) < 1e-9 && rolled[2].y < rolled[0].y, "a rolled picture gives the same curve")
    check(ArchProfile.rise(along: 0.4, above: 0) == 0 && ratio(left, right, CGPoint(x: 0.45, y: 0.5)) == 0, "a mark on the chord is a flat nail")
    let faint = ArchProfile.rise(along: 0.4, above: 1e-7)
    check(faint.isFinite && abs(faint - 0.25e-7/0.24) < 1e-12, "a nearly flat nail stays exact")
    check(ArchProfile.rise(along: 0.5, above: 0.5) == 0.5 && equal(ArchProfile.rise(along: 0.35, above: 0.47), 0.4930), "up to half a circle")
    check(ratio(CGPoint(x: 0.2,y: 0.6), CGPoint(x: 0.8,y: 0.6), CGPoint(x: 0.41,y: 0.306)) == nil, "more than half a circle beside the middle")
    for u in [0.0, 0.33, 0.5, 0.8, 1] {
        let radius = (0.25 + 0.23*0.23) / 0.46
        check(abs(ArchProfile.height(0.23, at: u) - ((radius*radius - (u-0.5)*(u-0.5)).squareRoot() - radius + 0.23)) < 1e-12,
              "the drawn curve is the measured circle")
    }
    check(ArchProfile.height(0.23, at: 0) < 1e-12 && ArchProfile.height(0.23, at: 0.5) == 0.23 && ArchProfile.height(0, at: 0.3) == 0,
          "the drawn curve starts at the ends and peaks in the middle")
    let third = round(0.2, at: 0.61)
    let along = Double(third[2].x - third[0].x) / Double(third[1].x - third[0].x)
    check(abs(ArchProfile.height(0.2, at: along) - Double(third[0].y - third[2].y) / Double(third[1].x - third[0].x)) < 1e-9,
          "the drawn curve passes through the third mark")

    // The camera's lean is the share of gravity along its line of sight, whichever way the phone is turned.
    check(ArchProfile.lean(gravity: 0) == 0 && equal(ArchProfile.lean(gravity: -sin(15 * Double.pi / 180)), 15)
          && equal(ArchProfile.lean(gravity: 0.5), 30) && equal(ArchProfile.lean(gravity: -1.2), 90),
          "lean of the phone from gravity")
    // A camera that looks down sees the curve lowered by the cosine. This is why the shutter waits past 15 degrees.
    func shortfall(_ rise: Double, _ degrees: Double) -> Double {
        let seen: Double = NailSizingEngine.curvatureFactor(height: rise * cos(degrees * Double.pi / 180), chord: 1) ?? 0
        let real: Double = NailSizingEngine.curvatureFactor(height: rise, chord: 1) ?? 1
        return 1 - seen / real
    }
    check(shortfall(0.23, ArchProfile.steady) > 0.007 && shortfall(0.23, ArchProfile.steady) < 0.008,
          "a medium curve reads under one percent short at the steady limit")
    check(shortfall(0.29, ArchProfile.steady) < 0.012, "a high curve stays near one percent at the steady limit")
    check(shortfall(0.23, 30) > 0.028 && shortfall(0.23, 30) < 0.030, "the same curve reads about three percent short at thirty degrees")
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
    // A photo of one nail says which drawing fits the hand. It never changes another finger by itself.
    check(equal(engine.level(alpha: engine.rise(.high, finger: 1), finger: 1)!, 1.06) && engine.level(alpha: 0.2, finger: 7) == nil,
          "a photographed curve next to the usual one of its finger")
    check(Arch.allCases.allSatisfy { engine.nearest(engine.curvature[$0.rawValue]!) == $0 }
          && engine.nearest(0.974) == .flat && engine.nearest(0.976) == .normal && engine.nearest(1.031) == .high,
          "the closest of the three drawings")
    check(!engine.unusual(0.9) && engine.unusual(0.89) && !engine.unusual(1.11) && engine.unusual(1.12), "a curve far outside the drawings")
    check(run.photographed(engine) == .flat && equal(engine.level(alpha: 0.2, finger: 1)!, 0.96795), "one photo names a drawing for the hand")
    run.applyProfile(engine.rise(.high, finger: 4), target: 9, engine: engine)
    check(run.photographed(engine) == .normal && run.arches[7] == .normal && run.estimates[7]?.factor == 1.14, "two photos share one hint")
    run.choose(.normal, target: 9, engine: engine)
    check(run.photographed(engine) == .flat && SizingSession(mode: .left, display: screen, engine: engine).photographed(engine) == nil,
          "the hint follows the photos that are left")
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
