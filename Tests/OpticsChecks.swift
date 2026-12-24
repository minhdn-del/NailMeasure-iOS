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
    check(ArchProfile.pitch(gravity: 0) == 0 && equal(ArchProfile.pitch(gravity: -0.5), 30) && equal(ArchProfile.pitch(gravity: 0.5), -30)
          && equal(ArchProfile.pitch(gravity: -1.2), 90) && equal(ArchProfile.pitch(gravity: 1.2), -90)
          && equal(abs(ArchProfile.pitch(gravity: 0.3)), ArchProfile.lean(gravity: 0.3)), "a lens that dips reads above zero, one that looks up below")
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
    check(!engine.unusual(alpha: 0.19, finger: 0) && !engine.unusual(alpha: 0.07, finger: 0) &&
          engine.unusual(alpha: 0.05, finger: 0) && engine.unusual(alpha: 0, finger: 0), "a nearly flat thumb draws the question")
    check(engine.unusual(alpha: 0.08, finger: 1) && !engine.unusual(alpha: 0.10, finger: 1) &&
          engine.unusual(alpha: 0.45, finger: 1) && !engine.unusual(alpha: 0.6, finger: 1), "other fingers keep their limits")
    check(!ArchProfile.leaning(15, was: false) && ArchProfile.leaning(16, was: false) && ArchProfile.leaning(14, was: true) &&
          !ArchProfile.leaning(13, was: true) && !ArchProfile.leaning(nil, was: true), "the tilt limit has two degrees of slack")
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

/// A nail seen end-on, drawn from a known curve, to compare the traced edge with the truth.
struct ArchPicture {
    var side = 320
    var left = (x: 0.20, y: 0.62)
    var right = (x: 0.80, y: 0.62)
    var nail = (r: 226.0, g: 170.0, b: 150.0)
    var ground = (r: 40.0, g: 44.0, b: 52.0)
    var blur = 1
    var noise = 0.0
    var shade = 0.0
    /// A dark line across the ground above the nail, as a table edge would leave.
    var stripe = false
    let height: (Double) -> Double

    /// Length of the curve over its chord, from the curve itself.
    var truth: Double {
        var length = 0.0, last = (0.0, height(0))
        for i in 1...20000 {
            let u = Double(i)/20000, p = (u, height(u))
            length += ((p.0-last.0)*(p.0-last.0) + (p.1-last.1)*(p.1-last.1)).squareRoot()
            last = p
        }
        return length
    }

    var pixels: ArchTrace.Pixels {
        let n = side, s = Double(side)
        let ax = left.x*s, ay = left.y*s, bx = right.x*s, by = right.y*s
        let chord = ((bx-ax)*(bx-ax) + (by-ay)*(by-ay)).squareRoot()
        let ex = (bx-ax)/chord, ey = (by-ay)/chord
        func covered(_ x: Double, _ y: Double) -> Bool {
            let u = ((x-ax)*ex + (y-ay)*ey)/chord
            let v = ((x-ax)*ey - (y-ay)*ex)/chord
            guard v > -0.9 else { return false }
            // Beside the nail the finger falls away steeply, as the folds of skin do.
            if u < 0 { return v < 4*u }
            if u > 1 { return v < 4*(1-u) }
            return v < height(u)
        }
        var cover = [Double](repeating: 0, count: n*n)
        for y in 0..<n {
            for x in 0..<n {
                var inside = 0
                for sy in 0..<4 { for sx in 0..<4 where covered(Double(x)+(Double(sx)+0.5)/4, Double(y)+(Double(sy)+0.5)/4) { inside += 1 } }
                cover[y*n+x] = Double(inside)/16
            }
        }
        for _ in 0..<blur {
            var next = cover
            for y in 1..<n-1 { for x in 1..<n-1 {
                var sum = 0.0
                for dy in -1...1 { for dx in -1...1 { sum += cover[(y+dy)*n+x+dx] } }
                next[y*n+x] = sum/9
            } }
            cover = next
        }
        var seed: UInt64 = 0x9E3779B97F4A7C15
        func random() -> Double {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return Double(seed >> 11)/Double(1 << 53)
        }
        var bytes = [UInt8](repeating: 255, count: n*n*4)
        for y in 0..<n {
            for x in 0..<n {
                let k = cover[y*n+x]
                let light = 1 + shade*(Double(x)/s - 0.5)
                let dark = stripe && abs(y - Int(0.12*s)) < 2 ? 0.25 : 1.0
                let base = [ground.r*dark*(1-k) + nail.r*k, ground.g*dark*(1-k) + nail.g*k, ground.b*dark*(1-k) + nail.b*k]
                for c in 0..<3 {
                    // Twelve uniform draws stand in for sensor grain.
                    var grain = 0.0
                    if noise > 0 { for _ in 0..<12 { grain += random() }; grain = (grain-6)*noise }
                    bytes[(y*n+x)*4+c] = UInt8(min(255,max(0,(base[c]*light + grain).rounded())))
                }
            }
        }
        return ArchTrace.Pixels(side: n, bytes: bytes)
    }

    func trace(nudgeLeft: Double = 0, nudgeRight: Double = 0) throws -> ArchTrace {
        // A positive nudge lifts a mark off the edge into the ground. Negative pushes it into the finger.
        try ArchTrace.follow(pixels, left: CGPoint(x: left.x, y: left.y - nudgeLeft),
                             right: CGPoint(x: right.x, y: right.y - nudgeRight))
    }
}

/// An end-on photo of a whole fingertip, with what a real photo has around it: the far edge of the
/// table, a shadow on the wall, fingers either side, a glint, and the face of the nail.
struct TipPicture {
    var side = 320
    var cx = 0.5, cy = 0.62, wide = 0.36, tall = 0.27
    /// Half the distance between the two marks.
    var mark = 0.27
    var skin = (r: 226.0, g: 170.0, b: 150.0)
    var ground = (r: 40.0, g: 44.0, b: 52.0)
    /// The far edge of the table: below this height the ground has the colour of the table.
    var horizon: Double?
    var table = (r: 120.0, g: 96.0, b: 70.0)
    /// How dark the shadow of the finger falls on the ground, and where.
    var shadow = 0.0
    var cast = (x: 0.10, y: 0.02)
    /// Fingers either side, this far away.
    var gap: Double?
    /// A band of another colour in the finger, between two depths under its upper edge.
    var band: (from: Double, to: Double, span: Double, r: Double, g: Double, b: Double)?
    /// The face of the nail seen over its front edge: how deep at the middle, and its colour.
    var face: (depth: Double, r: Double, g: Double, b: Double)?
    var blur = 1
    var noise = 0.0

    func top(_ x: Double) -> Double { cy - tall*max(0, 1 - (x-cx)*(x-cx)/(wide*wide)).squareRoot() }
    var left: CGPoint { CGPoint(x: cx-mark, y: top(cx-mark)) }
    var right: CGPoint { CGPoint(x: cx+mark, y: top(cx+mark)) }
    /// The front edge of the nail. It is the outline, unless the face of the nail shows above it.
    func front(_ x: Double) -> Double { top(x) + (face?.depth ?? 0)*(1 - (x-cx)*(x-cx)/(mark*mark)) }
    /// Length of the front edge over the distance between the marks.
    var truth: Double {
        var length = 0.0, last = (cx-mark, front(cx-mark))
        for i in 1...20000 {
            let x = cx - mark + 2*mark*Double(i)/20000, p = (x, front(x))
            length += ((p.0-last.0)*(p.0-last.0) + (p.1-last.1)*(p.1-last.1)).squareRoot()
            last = p
        }
        return length/(2*mark)
    }

    private func cover(passes: Int, _ inside: (Double, Double) -> Bool) -> [Double] {
        let n = side, s = Double(side)
        var cover = [Double](repeating: 0, count: n*n)
        for y in 0..<n {
            for x in 0..<n {
                var k = 0
                for sy in 0..<4 { for sx in 0..<4 where inside((Double(x)+(Double(sx)+0.5)/4)/s, (Double(y)+(Double(sy)+0.5)/4)/s) { k += 1 } }
                cover[y*n+x] = Double(k)/16
            }
        }
        for _ in 0..<passes {
            var next = cover
            for y in 1..<n-1 { for x in 1..<n-1 {
                var sum = 0.0
                for dy in -1...1 { for dx in -1...1 { sum += cover[(y+dy)*n+x+dx] } }
                next[y*n+x] = sum/9
            } }
            cover = next
        }
        return cover
    }

    private func finger(_ x: Double, _ y: Double, at centre: Double) -> Bool {
        let u = (x-centre)/wide
        return abs(u) < 1 && y > cy - tall*(1-u*u).squareRoot()
    }

    var pixels: ArchTrace.Pixels {
        let n = side, s = Double(side)
        let body = cover(passes: blur) { x, y in
            if finger(x, y, at: cx) { return true }
            if let gap { return finger(x, y, at: cx-2*wide-gap) || finger(x, y, at: cx+2*wide+gap) }
            return false
        }
        let stripe = band.map { band in cover(passes: blur) { x, y in
            abs(x-cx) < band.span && y - top(x) >= band.from && y - top(x) < band.to } } ?? []
        let plate = face == nil ? [] : cover(passes: blur) { x, y in abs(x-cx) < mark && y >= top(x) && y < front(x) }
        let dark = shadow > 0 ? cover(passes: 8) { x, y in finger(x-cast.x, y-cast.y, at: cx) } : []
        var seed: UInt64 = 0x9E3779B97F4A7C15
        func random() -> Double {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return Double(seed >> 11)/Double(1 << 53)
        }
        var bytes = [UInt8](repeating: 255, count: n*n*4)
        for y in 0..<n {
            for x in 0..<n {
                let k = body[y*n+x]
                var g = ground
                if let horizon {
                    // The far edge of the table is a soft line two pixels deep.
                    let t = min(1,max(0,(Double(y)/s - horizon)*s/2 + 0.5))
                    g = (ground.r*(1-t)+table.r*t, ground.g*(1-t)+table.g*t, ground.b*(1-t)+table.b*t)
                }
                let dim = shadow > 0 ? 1 - shadow*dark[y*n+x] : 1
                var f = skin
                if let band { let m = stripe[y*n+x]; f = (f.r*(1-m)+band.r*m, f.g*(1-m)+band.g*m, f.b*(1-m)+band.b*m) }
                if let face { let m = plate[y*n+x]; f = (f.r*(1-m)+face.r*m, f.g*(1-m)+face.g*m, f.b*(1-m)+face.b*m) }
                let base = [g.r*dim*(1-k) + f.r*k, g.g*dim*(1-k) + f.g*k, g.b*dim*(1-k) + f.b*k]
                for c in 0..<3 {
                    var grain = 0.0
                    if noise > 0 { for _ in 0..<12 { grain += random() }; grain = (grain-6)*noise }
                    bytes[(y*n+x)*4+c] = UInt8(min(255,max(0,(base[c] + grain).rounded())))
                }
            }
        }
        return ArchTrace.Pixels(side: n, bytes: bytes)
    }

    func trace(through: CGPoint? = nil) throws -> ArchTrace {
        try ArchTrace.follow(pixels, left: left, right: right, through: through)
    }
    /// How far the traced length is from the front edge, as a share.
    func off() throws -> Double { try trace().factor/truth - 1 }
    var issue: ArchTrace.Issue? {
        do { _ = try trace(); return nil } catch { return error as? ArchTrace.Issue }
    }
}

func traceChecks() throws {
    func circle(_ rise: Double) -> (Double) -> Double { { ArchProfile.height(rise, at: $0) } }
    func off(_ picture: ArchPicture, _ trace: ArchTrace) -> Double { trace.factor/picture.truth - 1 }
    func issue(_ picture: ArchPicture) -> ArchTrace.Issue? {
        do { _ = try picture.trace(); return nil } catch { return error as? ArchTrace.Issue }
    }

    for rise in [0.12, 0.23, 0.30, 0.38] {
        let picture = ArchPicture(height: circle(rise))
        let trace = try picture.trace()
        let wanted = NailSizingEngine.curvatureFactor(height: rise, chord: 1)!
        check(abs(picture.truth/wanted - 1) < 1e-6, "picture of a circle \(rise) has the circle's length")
        check(abs(off(picture,trace)) < 0.003, "traced circle \(rise) within 0.3 % (\(off(picture,trace)*100))")
        check(abs(trace.alpha - rise) < 0.004 && abs(trace.rise - rise) < 0.006, "traced circle \(rise) keeps its rise")
        check(trace.coverage > 0.95 && trace.scatter < 0.003, "traced circle \(rise) is clean")
        check(trace.outline.count == 129 && abs(Double(trace.outline[0].x) - 0.20) < 0.01 &&
              abs(Double(trace.peak.x) - 0.5) < 0.03, "outline runs from the left mark over the middle")
    }
    check(equal(ArchProfile.rise(factor: NailSizingEngine.curvatureFactor(height: 0.23, chord: 1)!), 0.23) &&
          ArchProfile.rise(factor: 1) == 0 && equal(ArchProfile.rise(factor: 1.9), 0.5), "rise of a factor undoes the factor of a rise")

    // Curves that are not circles: the edge is measured, where three marks assume a circle.
    func power(_ rise: Double, _ p: Double) -> (Double) -> Double { { rise*(1 - pow(abs(2*$0-1), p)) } }
    for (name, curve, rise) in [("squarer", power(0.24, 3.0), 0.24), ("pointed", power(0.24, 1.6), 0.24), ("parabola", power(0.30, 2.0), 0.30)] {
        let picture = ArchPicture(height: curve)
        let trace = try picture.trace()
        let assumed = NailSizingEngine.curvatureFactor(height: rise, chord: 1)!/picture.truth - 1
        check(abs(off(picture,trace)) < 0.005, "traced \(name) nail within 0.5 % (\(off(picture,trace)*100))")
        check(abs(off(picture,trace)) < abs(assumed) || abs(assumed) < 0.003,
              "tracing the \(name) nail beats a circle through its top (\(assumed*100) %)")
    }
    var lopsided = ArchPicture { u in 0.22*(1 - pow(abs(2*u-1), 2.4)) * (1 + 0.25*(u-0.5)) }
    check(abs(off(lopsided, try lopsided.trace())) < 0.005, "traced lopsided nail within 0.5 %")

    // The photo itself: rolled, soft, grainy, unevenly lit, either way round in brightness.
    var rolled = ArchPicture(height: circle(0.23))
    rolled.left = (0.22, 0.56); rolled.right = (0.80, 0.68)
    check(abs(off(rolled, try rolled.trace())) < 0.003, "rolled photo traces the same")
    var soft = ArchPicture(height: circle(0.23))
    soft.blur = 4; soft.noise = 6; soft.shade = 0.3
    check(abs(off(soft, try soft.trace())) < 0.006, "soft, grainy and unevenly lit photo within 0.6 % (\(off(soft, try soft.trace())*100))")
    var pale = ArchPicture(height: circle(0.23))
    pale.ground = (238, 236, 230); pale.nail = (150, 104, 92)
    check(abs(off(pale, try pale.trace())) < 0.003, "dark finger on a light ground traces the same")
    var small = ArchPicture(height: circle(0.23))
    small.left = (0.34, 0.60); small.right = (0.66, 0.60)
    check(abs(off(small, try small.trace())) < 0.006, "a nail a third of the picture wide still traces")
    lopsided.blur = 3; lopsided.noise = 5
    check(abs(off(lopsided, try lopsided.trace())) < 0.008, "soft lopsided nail within 0.8 %")

    // End marks beside the edge move the ends of the trace along it. Three marks would also lower or
    // raise the whole curve, so the same slip costs them about twice as much.
    let plain = ArchPicture(height: circle(0.23))
    func threeMarks(_ nudge: Double) -> Double {
        let marks = [CGPoint(x: 0.20, y: 0.62-nudge), CGPoint(x: 0.80, y: 0.62-nudge), CGPoint(x: 0.5, y: 0.62-0.23*0.6)]
        let rise = (try? ArchProfile.ratio(marks)) ?? 0
        return NailSizingEngine.curvatureFactor(height: rise, chord: 1)!/plain.truth - 1
    }
    for nudge in [0.012, -0.012, 0.006, -0.006] {
        let slip = off(plain, try plain.trace(nudgeLeft: nudge, nudgeRight: nudge))
        check(abs(slip) < 0.014 && abs(slip) < 0.7*abs(threeMarks(nudge)),
              "end marks \(nudge) off the edge cost the trace \(slip*100) %, three marks \(threeMarks(nudge)*100) %")
    }
    check(abs(off(plain, try plain.trace(nudgeLeft: 0.012, nudgeRight: -0.010))) < 0.004,
          "end marks off the edge in opposite ways cost under 0.4 %")

    // Photos that cannot be trusted are refused, so the three marks take over.
    var dim = ArchPicture(height: circle(0.23))
    dim.nail = (52, 54, 60)
    check(issue(dim) == .faint, "finger the colour of the ground is refused")
    // The line of the first pictures crosses no probe. The checks of what lies behind the nail are
    // in tipChecks, on a picture of the whole fingertip.
    var striped = ArchPicture(height: circle(0.23))
    striped.stripe = true
    check(abs(off(striped, try striped.trace())) < 0.003, "a line far above the nail changes nothing")
    var noisy = ArchPicture(height: circle(0.23))
    noisy.noise = 40
    if let trace = try? noisy.trace() {
        check(abs(off(noisy,trace)) < 0.015, "heavy grain stays within 1.5 % when it is accepted")
    } else {
        check(true, "heavy grain is refused")
    }
    let image = plain.pixels
    func refused(_ a: CGPoint, _ b: CGPoint) -> ArchTrace.Issue? {
        do { _ = try ArchTrace.follow(image, left: a, right: b); return nil } catch { return error as? ArchTrace.Issue }
    }
    check(refused(CGPoint(x: 0.8, y: 0.62), CGPoint(x: 0.2, y: 0.62)) == .order, "trace needs the left mark first")
    check(refused(CGPoint(x: 0.45, y: 0.62), CGPoint(x: 0.55, y: 0.62)) == .narrow, "trace needs marks apart")
    check(refused(CGPoint(x: 0.20, y: 0.20), CGPoint(x: 0.80, y: 0.20)) != nil, "marks in the open ground find no nail")
    check(refused(CGPoint(x: 0.25, y: 0.90), CGPoint(x: 0.75, y: 0.90)) != nil, "marks inside the finger find no nail")
    check((try? ArchTrace.follow(ArchTrace.Pixels(side: 320, bytes: []), left: CGPoint(x: 0.2, y: 0.6), right: CGPoint(x: 0.8, y: 0.6))) == nil,
          "an empty picture is refused")
}

/// What a real photo has around the nail. The tracer either follows the front edge of the nail or
/// says why it cannot. It must not hand back a wrong length.
func tipChecks() throws {
    let pale = (r: 215.0, g: 215.0, b: 210.0)
    let skinTable = (r: 226.0, g: 170.0, b: 150.0)
    let plain = TipPicture()
    check(abs(try plain.off()) < 0.002, "rounded fingertip, whose outline runs on past the marks, within 0.2 %")
    for mark in [0.18, 0.33] {
        var tip = TipPicture(); tip.mark = mark
        check(abs(try tip.off()) < 0.002, "marks \(mark) either side of the middle trace within 0.2 %")
    }
    for gap in [0.05, 0.0] {
        var tip = TipPicture(); tip.wide = 0.30; tip.mark = 0.23; tip.gap = gap
        check(abs(try tip.off()) < 0.002, "fingers \(gap) either side change nothing")
    }

    // The far edge of the table, wherever it crosses behind the finger.
    let ends = plain.top(0.5-0.27)
    for height in [0.20, 0.30, 0.34, 0.36, 0.38, 0.40, 0.41, 0.42, ends, ends+0.04] {
        var tip = TipPicture(); tip.horizon = height
        check(abs(try tip.off()) < 0.004, "table edge at \(height) behind the finger: within 0.4 % (\(try tip.off()*100))")
        tip.ground = pale
        check(abs(try tip.off()) < 0.004, "table edge at \(height) under a pale wall: within 0.4 % (\(try tip.off()*100))")
    }
    for mark in [0.20, 0.33] {
        var tip = TipPicture(); tip.mark = mark; tip.horizon = tip.top(0.5-mark) - 0.02
        check(abs(try tip.off()) < 0.008, "table edge just above marks \(mark): within 0.8 % (\(try tip.off()*100))")
    }
    var busy = TipPicture()
    busy.wide = 0.30; busy.mark = 0.23; busy.gap = 0.04; busy.horizon = 0.40; busy.noise = 2; busy.blur = 2
    check(abs(try busy.off()) < 0.004, "neighbours, table edge, grain and a soft focus together: within 0.4 %")
    var grainy = TipPicture(); grainy.horizon = 0.40; grainy.noise = 5; grainy.blur = 2
    check(abs(try grainy.off()) < 0.004, "table edge under heavy grain: within 0.4 %")

    // Where the table has the colour of the finger there is no edge to find beside it. The line
    // then leaves the finger along the table, which no nail does.
    for height in [0.36, 0.40, 0.42, 0.43] {
        var tip = TipPicture(); tip.horizon = height; tip.table = skinTable
        check(tip.issue != nil, "table the colour of skin, edge at \(height): refused (\(String(describing: tip.issue)))")
    }
    var near = TipPicture(); near.horizon = 0.42; near.table = (r: 190, g: 150, b: 120)
    check(abs(try near.off()) < 0.004, "table close to the colour of skin is still told from the finger")

    // The shadow of the finger on a pale wall is followed around or refused.
    for (strength, cast) in [(0.3, (0.10, 0.02)), (0.6, (0.10, 0.02)), (0.3, (0.04, -0.04)), (0.6, (-0.03, -0.03)), (0.6, (0.02, -0.015))] {
        var tip = TipPicture(); tip.ground = pale; tip.shadow = strength; tip.cast = (x: cast.0, y: cast.1)
        if let trace = try? tip.trace() {
            check(abs(trace.factor/tip.truth - 1) < 0.004, "shadow \(strength) at \(cast): within 0.4 % when accepted")
        } else {
            check(true, "shadow \(strength) at \(cast): refused")
        }
    }

    // The face of the nail showing over its front edge. The outline is then the back of the nail,
    // and its length is not the length of the edge.
    for depth in [0.02, 0.04, 0.08] {
        var tip = TipPicture(); tip.face = (depth, 240, 140, 150)
        check(tip.issue != nil, "face of the nail \(depth) deep: refused (\(String(describing: tip.issue)))")
        check(tip.truth < plain.truth - 0.01, "the front edge under a showing face is the shorter line")
        tip.ground = pale
        check(tip.issue != nil, "face of the nail \(depth) deep on a pale ground: refused")
        tip.face = (depth, 150, 30, 50)
        check(tip.issue != nil, "polished face of the nail \(depth) deep: refused")
    }
    var showing = TipPicture(); showing.face = (0.04, 240, 140, 150)
    check(showing.issue == .double, "a second edge from mark to mark is named as such")
    // Known limit: a face the colour of the skin under it cannot be seen, and the outline is taken.
    var hidden = TipPicture(); hidden.face = (0.04, 232, 160, 158)
    check((try? hidden.off()).map { $0 > 0.03 } ?? false, "known limit: a showing face the colour of skin reads long")

    // A third mark on the front edge says which of the two lines is the nail.
    for depth in [0.04, 0.05, 0.06] {
        var tip = TipPicture(); tip.face = (depth, 240, 140, 150)
        for x in [0.42, 0.5, 0.58] {
            let pointed = try? tip.trace(through: CGPoint(x: x, y: tip.front(x)))
            check(pointed.map { abs($0.factor/tip.truth - 1) < 0.007 } ?? false,
                  "face \(depth) deep, third mark on the front edge at \(x): within 0.7 %")
        }
        // A third mark a little off the edge still finds it.
        let near = try? tip.trace(through: CGPoint(x: 0.5, y: tip.front(0.5) - 0.006))
        check(near.map { abs($0.factor/tip.truth - 1) < 0.007 } ?? false, "face \(depth) deep, third mark 2 px off the front edge: within 0.7 %")
        // On the outline, the outline is followed: the person chose it.
        let outer = try? tip.trace(through: CGPoint(x: 0.5, y: tip.top(0.5)))
        check(outer.map { $0.factor > tip.truth + 0.01 } ?? false, "face \(depth) deep, third mark on the outline: the outline is followed")
    }
    // Two lines that run together near the marks, or a front edge that dips in the middle: no line
    // is made up, and the circle through the three marks is left to answer.
    for depth in [0.02, 0.03, 0.08] {
        var tip = TipPicture(); tip.face = (depth, 240, 140, 150)
        let pointed = try? tip.trace(through: CGPoint(x: 0.5, y: tip.front(0.5)))
        check(pointed.map { abs($0.factor/tip.truth - 1) < 0.01 } ?? true, "face \(depth) deep, third mark on the front edge: within 1 % or no trace")
    }
    // Seen a little from above, the face of a nail is a band of one height over its front edge, and
    // the marks sit at the two ends of that edge, inside the outline of the finger.
    let half = 0.24
    var between = TipPicture(); between.mark = half
    for (r, g, b) in [(240.0, 140.0, 150.0), (250.0, 215.0, 205.0)] {
        for lift in [0.02, 0.04, 0.06, 0.09] {
            var tip = TipPicture(); tip.band = (0, lift, half, r, g, b)
            let image = tip.pixels
            func edge(_ x: Double) -> CGPoint { CGPoint(x: x, y: tip.top(x) + lift) }
            // The front edge is the outline moved down, so it is as long as the outline between the same two places.
            let two = try? ArchTrace.follow(image, left: edge(0.5-half), right: edge(0.5+half))
            check(two.map { abs($0.factor/between.truth - 1) < 0.005 } ?? true, "band of nail \(lift) high, colour \(Int(g)): two marks are refused or within 0.5 %")
            for x in [0.44, 0.5] {
                let three = try? ArchTrace.follow(image, left: edge(0.5-half), right: edge(0.5+half), through: edge(x))
                check(three.map { abs($0.factor/between.truth - 1) < 0.005 } ?? false,
                      "band of nail \(lift) high, colour \(Int(g)): third mark at \(x) follows the front edge within 0.5 %")
            }
        }
    }
    // Known limit: a band the colour of the skin under it has no front edge to follow. Two marks read a little long or are refused.
    for lift in [0.02, 0.04, 0.06, 0.09] {
        var tip = TipPicture(); tip.band = (0, lift, half, 236, 150, 150)
        func edge(_ x: Double) -> CGPoint { CGPoint(x: x, y: tip.top(x) + lift) }
        let two = try? ArchTrace.follow(tip.pixels, left: edge(0.5-half), right: edge(0.5+half))
        check(two.map { (-0.005...0.02).contains($0.factor/between.truth - 1) } ?? true, "known limit: band the colour of skin, \(lift) high: refused or within 2 %")
    }
    // On a picture with one edge the third mark changes nothing.
    let free = try plain.trace(), pinned = try plain.trace(through: CGPoint(x: 0.46, y: plain.top(0.46)))
    check(abs(pinned.factor - free.factor) < 0.002, "one edge: a third mark on it changes nothing")
    // Where the person points and no edge shows, nothing is made up. The circle through the marks is left to answer.
    check((try? hidden.trace(through: CGPoint(x: 0.5, y: hidden.front(0.5)))) == nil, "third mark where no edge shows: no trace")
    check((try? plain.trace(through: CGPoint(x: 0.5, y: plain.top(0.5) + 0.08))) == nil, "third mark inside the finger: no trace")
    check((try? plain.trace(through: CGPoint(x: 0.5, y: plain.top(0.5) - 0.10))) == nil, "third mark on the ground: no trace")
    check((try? plain.trace(through: CGPoint(x: 0.24, y: plain.top(0.24)))) == nil, "third mark beside the nail: no trace")
    check((try? plain.trace(through: CGPoint(x: Double.nan, y: 0.4))) == nil, "third mark that is not a number: no trace")

    // Marks on the nail itself.
    for (from, to) in [(0.0, 0.10), (0.03, 0.20)] {
        var tip = TipPicture(); tip.band = (from, to, 0.24, 236, 150, 150)
        check(abs(try tip.off()) < 0.002, "nail of another colour than the skin, \(from) to \(to) deep, changes nothing")
    }
    var glint = TipPicture(); glint.band = (0.0, 0.02, 0.10, 255, 250, 240)
    check(abs(try glint.off()) < 0.003, "a small glint on the edge changes nothing")
    for span in [0.16, 0.40] {
        var tip = TipPicture(); tip.band = (0.02, 0.05, span, 255, 250, 240)
        if let trace = try? tip.trace() {
            check(abs(trace.factor/tip.truth - 1) < 0.004, "a glint \(span) wide under the edge: within 0.4 % when accepted")
        } else {
            check(true, "a glint \(span) wide under the edge: refused")
        }
    }
    var gloss = TipPicture(); gloss.ground = pale; gloss.band = (0.0, 0.08, 0.40, 215, 215, 210)
    check(gloss.issue != nil, "gloss the colour of the ground across the top: refused")

    // The guards on the marks themselves.
    let image = plain.pixels
    check((try? ArchTrace.follow(image, left: CGPoint(x: Double.nan, y: 0.4), right: plain.right)) == nil, "a mark that is not a number is refused")
    check((try? ArchTrace.follow(image, left: plain.left, right: CGPoint(x: Double.infinity, y: 0.4))) == nil, "a mark at infinity is refused")
}
