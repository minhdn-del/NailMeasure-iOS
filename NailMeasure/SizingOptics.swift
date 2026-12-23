import Foundation

// Camera measurements are estimates. Only scalar results leave the capture pipeline.
struct EyeReading: Codable, Equatable {
    enum Origin: String, Codable { case camera, fallback, manualDefault, simulation }
    let mm: Double
    let origin: Origin
    var customIPD: Bool? = nil
    var valid: Bool { (200...500).contains(mm) && (customIPD != true || origin == .camera) }
}

enum PupilDistance {
    static func parse(_ text: String) -> Double? {
        let input = text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: ".")
        guard input.allSatisfy({ $0.isNumber || $0 == "." }),
              let value = Double(input), (40...85).contains(value) else { return nil }
        return (value * 10).rounded() / 10
    }
}

struct EyeFilter {
    private var values = [Double]()
    private var last: TimeInterval?

    static func distance(focalPixels: Double, separationPixels: Double, ipd: Double,
                         yaw: Double, pitch: Double) -> Double? {
        guard focalPixels.isFinite, focalPixels > 0,
              separationPixels.isFinite, separationPixels >= 20,
              (40...85).contains(ipd), abs(yaw) <= .pi/12, abs(pitch) <= .pi/12 else { return nil }
        let mm = focalPixels * ipd / separationPixels
        // Don't claim a boundary reading for an out-of-range face.
        return (200...500).contains(mm) ? mm : nil
    }

    mutating func add(_ mm: Double?, at time: TimeInterval) -> Double? {
        guard let mm, (200...500).contains(mm), time.isFinite else {
            self = Self()
            return nil
        }
        if let last, time <= last || time-last > 0.65 { values.removeAll() }
        last = time
        values.append(mm)
        if values.count > 5 { values.removeFirst() }
        let sorted = values.sorted()
        let median = sorted[sorted.count/2]
        guard sorted.count >= 3, sorted[sorted.count-1]-sorted[0] <= median*0.08 else { return nil }
        return median
    }

    static func reading(distance: Double?, timestamp: TimeInterval, now: TimeInterval,
                        enabled: Bool, fallback: Double, simulated: Bool = false) -> EyeReading {
        if enabled, let distance, (200...500).contains(distance), (0...0.8).contains(now-timestamp) {
            return EyeReading(mm: distance, origin: simulated ? .simulation : .camera)
        }
        return EyeReading(mm: fallback, origin: enabled ? .fallback : .manualDefault)
    }
}

// Coordinates are fractions of a square photo viewport, y increases downwards.
struct ArchProfile {
    enum Issue: String, Error {
        case incomplete = "Chọn lần lượt mép trái, mép phải rồi mép trên của móng."
        case order = "Chọn mép trái trước, sau đó mép phải."
        case narrow = "Hai mép quá gần. Hãy phóng to ảnh trước khi đặt mốc."
        case offCenter = "Kéo mốc 3 về gần giữa hai mép, vẫn nằm trên mép trên của móng."
        case inverted = "Mốc 3 phải nằm phía trên đường nối hai mép."
        case tooHigh = "Vòm vượt quá nửa vòng tròn. Kiểm tra lại ba mốc."
    }

    /// Height over width of the circle through all three marks. The third mark only has to lie on
    /// the upper edge near the middle, so a rolled photo or a tap beside the highest point costs nothing.
    static func ratio(_ points: [CGPoint]) throws -> Double {
        guard points.count == 3, points.allSatisfy({ (0...1).contains($0.x) && (0...1).contains($0.y) })
        else { throw Issue.incomplete }
        let a = points[0], b = points[1], c = points[2]
        let dx = Double(b.x-a.x), dy = Double(b.y-a.y)
        let px = Double(c.x-a.x), py = Double(c.y-a.y)
        guard dx > 0 else { throw Issue.order }
        let squared = dx*dx + dy*dy
        guard squared >= 0.20*0.20 else { throw Issue.narrow }
        // Along and square to the chord, in chord lengths, so zoom and roll drop out.
        let along = (px*dx+py*dy)/squared
        // Towards an end the same slip of a finger moves the result twice as far.
        guard (0.32...0.68).contains(along) else { throw Issue.offCenter }
        let above = (dy*px-dx*py)/squared
        guard above >= -1e-9 else { throw Issue.inverted }
        let alpha = rise(along: along, above: above)
        guard alpha <= 0.5+1e-9 else { throw Issue.tooHigh }
        return min(0.5,max(0,alpha))
    }

    /// Middle height of the circle through both ends of a chord of length one and a point above it.
    static func rise(along u: Double, above y: Double) -> Double {
        guard y > 1e-12, u > 0, u < 1 else { return 0 }
        let centre = (y*y - u*(1-u)) / (2*y)
        let reach = (0.25 + centre*centre).squareRoot()
        // A nearly flat nail has a huge circle. This form never subtracts two large numbers.
        return centre < 0 ? 0.25/(reach-centre) : centre+reach
    }

    /// Height of that circle over the chord at a place along it. Drawings use the same curve as the number.
    static func height(_ ratio: Double, at u: Double) -> Double {
        guard ratio > 1e-6 else { return 0 }
        let radius = (0.25 + ratio*ratio)/(2*ratio)
        return max(0,radius*radius-(u-0.5)*(u-0.5)).squareRoot() - radius + ratio
    }

    /// A camera that looks down on a nail sees its curve lowered by the cosine of the lean.
    /// Up to this many degrees a medium curve reads less than one percent short.
    static let steady = 15.0

    /// Degrees between the back camera's line of sight and the horizon, from the share of gravity
    /// along that line. Zero when the phone stands upright, whichever way it is turned.
    static func lean(gravity z: Double) -> Double {
        asin(min(1,max(0,abs(z)))) * 180 / .pi
    }

    /// Whether the shutter waits for the phone to stand up. Two degrees of slack keep a hand that
    /// hovers at the limit from stopping and starting the countdown.
    static func leaning(_ lean: Double?, was: Bool) -> Bool {
        guard let lean else { return false }
        return lean > (was ? steady - 2 : steady)
    }
}

extension ArchProfile {
    /// Middle height of the circle whose arc is this many chords long. Records keep a traced edge as
    /// this one number, so drawings, levels and older builds read it like any other curve.
    static func rise(factor: Double) -> Double {
        guard factor > 1 else { return 0 }
        var low = 0.0, high = 0.5
        for _ in 0..<48 {
            let middle = (low + high) / 2
            if (NailSizingEngine.curvatureFactor(height: middle, chord: 1) ?? 1) < factor { low = middle } else { high = middle }
        }
        return (low + high) / 2
    }
}

/// Follows the upper edge of a nail photographed end-on, between the two marks where it meets the skin.
/// The length of that edge over the straight distance between its ends is the arc factor. No shape is
/// assumed, so a squarer nail is not read as a circle, and many points along the edge carry the
/// result where a single third mark did. The person still sees the line on the photo and decides.
struct ArchTrace {
    /// The square cut of the photo that the marks sit on. Four bytes a pixel, red first, top row first.
    struct Pixels {
        let side: Int
        let bytes: [UInt8]
        var valid: Bool { side >= 96 && bytes.count == side*side*4 }
    }

    enum Issue: String, Error {
        case order = "Chọn mép trái trước, sau đó mép phải."
        case narrow = "Hai mép quá gần. Hãy phóng to ảnh trước khi đặt mốc."
        case faint = "Mép móng chưa tách rõ khỏi nền. Chụp trên nền trơn khác màu ngón, hoặc tự đặt mốc 3."
        case ragged = "Mép dò được không liền nét. Chụp lại cho rõ, hoặc tự đặt mốc 3."
        case shape = "Đường dò được không giống vòm móng. Xem lại hai mốc, hoặc tự đặt mốc 3."
    }

    /// Length of the edge over the distance between its ends.
    let factor: Double
    /// Greatest height of the edge over the line between its ends, in chord lengths.
    let rise: Double
    /// The edge from its left end to its right end, in viewport fractions.
    let outline: [CGPoint]
    /// Share of the probes that met the edge.
    let coverage: Double
    /// Typical gap between the probes and the smooth line through them, in chord lengths.
    let scatter: Double

    /// The rise of the circle with the same arc factor.
    var alpha: Double { ArchProfile.rise(factor: factor) }
    /// The highest point of the edge, where a third mark would sit.
    var peak: CGPoint {
        guard let a = outline.first, let b = outline.last else { return .zero }
        let dx = Double(b.x-a.x), dy = Double(b.y-a.y)
        return outline.max { (dy*Double($0.x-a.x) - dx*Double($0.y-a.y)) < (dy*Double($1.x-a.x) - dx*Double($1.y-a.y)) } ?? a
    }

    private static let probes = 64
    /// How many neighbouring probes shape the line at one place.
    private static let neighbours = 11

    static func follow(_ image: Pixels, left: CGPoint, right: CGPoint) throws -> ArchTrace {
        let side = Double(image.side)
        let ax = Double(left.x)*side, ay = Double(left.y)*side
        let bx = Double(right.x)*side, by = Double(right.y)*side
        guard image.valid, bx > ax else { throw Issue.order }
        let chord = ((bx-ax)*(bx-ax) + (by-ay)*(by-ay)).squareRoot()
        guard chord >= 0.20*side else { throw Issue.narrow }
        // Unit steps along the chord and square to it, away from the finger.
        let ex = (bx-ax)/chord, ey = (by-ay)/chord
        let nx = ey, ny = -ex

        // First look: straight up from the chord, to learn roughly how high the nail arches.
        var rises = [Double]()
        let coarse = 40
        var central = 0
        for i in 0..<coarse {
            let u = (Double(i)+0.5)/Double(coarse)
            guard (0.15...0.85).contains(u) else { continue }
            central += 1
            let px = ax + ex*u*chord, py = ay + ey*u*chord
            guard let height = edge(image, fromX: px + nx*0.60*chord, y: py + ny*0.60*chord,
                                    towardsX: -nx, y: -ny, length: 0.68*chord) else { continue }
            let above = 0.60 - height/chord
            if above > 0.01 { rises.append(ArchProfile.rise(along: u, above: above)) }
        }
        guard rises.count*10 >= central*6 else { throw Issue.faint }
        rises.sort()
        let first = min(0.5,max(0.04,rises[rises.count/2]))

        // Second look: square to the circle through both marks, so every probe crosses the edge
        // squarely and the steep ends are found as surely as the top.
        let radius = (0.25 + first*first)/(2*first)
        let depth = radius - first
        let cx = (ax+bx)/2 - nx*depth*chord, cy = (ay+by)/2 - ny*depth*chord
        let half = atan2(0.5,depth)
        let reach = 0.16
        var xs = [Double](), gaps = [Double]()
        for j in 0..<probes {
            let x = 2*(Double(j)+0.5)/Double(probes) - 1
            let angle = x*half
            let dx = sin(angle)*ex + cos(angle)*nx, dy = sin(angle)*ey + cos(angle)*ny
            let start = (radius+reach)*chord
            guard let travelled = edge(image, fromX: cx + dx*start, y: cy + dy*start,
                                       towardsX: -dx, y: -dy, length: 2*reach*chord) else { continue }
            xs.append(x)
            gaps.append((start-travelled)/(radius*chord) - 1)
        }
        let coverage = Double(xs.count)/Double(probes)
        guard coverage >= 0.8 else { throw Issue.faint }

        // A smooth line through the probes. Each place leans on its own neighbours, so a flat top or
        // full sides are followed as they are. Probes far from the line are strays and are left out.
        var active = Array(xs.indices)
        var scatter = 0.0
        for round in 0..<4 {
            let ax = active.map { xs[$0] }, ay = active.map { gaps[$0] }
            let errors = xs.indices.map { gaps[$0] - smooth(ax, ay, at: xs[$0]) }
            let kept = active.map { abs(errors[$0]) }.sorted()
            let spread = 1.4826*kept[kept.count/2]
            scatter = (active.reduce(0) { $0 + errors[$1]*errors[$1] } / Double(active.count)).squareRoot() * radius
            guard round < 3 else { break }
            let limit = max(3*spread, 0.004/radius)
            let next = xs.indices.filter { abs(errors[$0]) <= limit }
            guard next.count*10 >= probes*7 else { throw Issue.ragged }
            if next == active { break }
            active = next
        }
        guard scatter <= 0.012 else { throw Issue.ragged }
        let keptX = active.map { xs[$0] }, keptY = active.map { gaps[$0] }

        var outline = [CGPoint]()
        var length = 0.0
        var last: (x: Double, y: Double)?
        let pieces = 128
        var line = [(x: Double, y: Double)]()
        for i in 0...pieces {
            let x = 2*Double(i)/Double(pieces) - 1
            let angle = x*half
            let r = radius*chord*(1 + smooth(keptX, keptY, at: x))
            let p = (x: cx + (sin(angle)*ex + cos(angle)*nx)*r, y: cy + (sin(angle)*ey + cos(angle)*ny)*r)
            if let last { length += ((p.x-last.x)*(p.x-last.x) + (p.y-last.y)*(p.y-last.y)).squareRoot() }
            last = p
            line.append(p)
            outline.append(CGPoint(x: p.x/side, y: p.y/side))
        }
        let a = line[0], b = line[pieces]
        let span = ((b.x-a.x)*(b.x-a.x) + (b.y-a.y)*(b.y-a.y)).squareRoot()
        // The traced ends stay with the marks. Far from them the probes followed something else.
        let slip = max(((a.x-ax)*(a.x-ax) + (a.y-ay)*(a.y-ay)).squareRoot(),
                       ((b.x-bx)*(b.x-bx) + (b.y-by)*(b.y-by)).squareRoot())
        guard span > 0, slip <= 0.08*chord else { throw Issue.shape }
        let heights = line.map { ((b.y-a.y)*($0.x-a.x) - (b.x-a.x)*($0.y-a.y))/(span*span) }
        let rise = heights.max() ?? 0
        let factor = length/span
        guard (1.0...1.5908).contains(factor), (0.03...0.52).contains(rise),
              (heights.min() ?? 0) > -0.02 else { throw Issue.shape }
        return ArchTrace(factor: factor, rise: rise, outline: outline, coverage: coverage, scatter: scatter)
    }

    /// How far along a probe the colour stops being the ground behind the nail. The probe starts in
    /// the ground. The place is where the colour is half way to that of the finger just inside.
    private static func edge(_ image: Pixels, fromX x: Double, y: Double,
                             towardsX dx: Double, y dy: Double, length: Double) -> Double? {
        let step = 0.5
        var colours = [(Double,Double,Double)]()
        var offset = 0.0
        // A probe that begins outside the photo starts where it enters.
        var t = 0.0
        while t <= length {
            if let c = colour(image, x + dx*t, y + dy*t) {
                if colours.isEmpty { offset = t }
                colours.append(c)
            } else if !colours.isEmpty { break }
            t += step
        }
        guard colours.count >= 24 else { return nil }
        let outer = 6
        var ground = (0.0,0.0,0.0)
        for c in colours[0..<outer] { ground.0 += c.0; ground.1 += c.1; ground.2 += c.2 }
        ground = (ground.0/Double(outer), ground.1/Double(outer), ground.2/Double(outer))
        let away = colours.map { c -> Double in
            let r = c.0-ground.0, g = c.1-ground.1, b = c.2-ground.2
            return (r*r + g*g + b*b).squareRoot()
        }
        let restless = (away[0..<outer].reduce(0) { $0 + $1*$1 } / Double(outer)).squareRoot()
        let floor = max(14, 5*restless)
        let run = 6
        var start: Int?
        var streak = 0
        for i in outer..<away.count {
            streak = away[i] > floor ? streak+1 : 0
            if streak == run { start = i-run+1; break }
        }
        guard let start else { return nil }
        let inside = away[min(away.count-1,start+2)...min(away.count-1,start+18)].sorted()
        let level = inside[inside.count/2]
        guard level >= 22 else { return nil }
        var i = start
        if away[i] >= level/2 { while i > 0, away[i-1] >= level/2 { i -= 1 } }
        else { while i < away.count-1, away[i] < level/2 { i += 1 } }
        guard i > 0, away[i] > away[i-1] else { return nil }
        let part = (level/2 - away[i-1])/(away[i]-away[i-1])
        return offset + (Double(i-1) + min(1,max(0,part)))*step
    }

    private static func colour(_ image: Pixels, _ x: Double, _ y: Double) -> (Double,Double,Double)? {
        // Pixel centres sit at half steps.
        let fx = x-0.5, fy = y-0.5
        guard fx >= 0, fy >= 0, fx <= Double(image.side-1), fy <= Double(image.side-1) else { return nil }
        let x0 = min(image.side-2,Int(fx)), y0 = min(image.side-2,Int(fy))
        let tx = fx-Double(x0), ty = fy-Double(y0)
        func at(_ px: Int, _ py: Int, _ channel: Int) -> Double { Double(image.bytes[(py*image.side+px)*4+channel]) }
        func mix(_ channel: Int) -> Double {
            (at(x0,y0,channel)*(1-tx) + at(x0+1,y0,channel)*tx)*(1-ty) +
            (at(x0,y0+1,channel)*(1-tx) + at(x0+1,y0+1,channel)*tx)*ty
        }
        return (mix(0),mix(1),mix(2))
    }

    /// The height of a parabola laid through the nearest probes, the closest ones counting most.
    private static func smooth(_ xs: [Double], _ ys: [Double], at x: Double) -> Double {
        let near = xs.indices.sorted { abs(xs[$0]-x) < abs(xs[$1]-x) }.prefix(neighbours)
        guard near.count >= 5, let far = near.last else { return 0 }
        let width = abs(xs[far]-x)*1.05 + 1e-9
        var m = [[Double]](repeating: [Double](repeating: 0, count: 4), count: 3)
        for i in near {
            let d = xs[i]-x, share = abs(d)/width
            let weight = pow(1 - share*share*share, 3)
            let t = [1, d, d*d]
            for r in 0..<3 {
                for c in 0..<3 { m[r][c] += weight*t[r]*t[c] }
                m[r][3] += weight*t[r]*ys[i]
            }
        }
        for col in 0..<3 {
            guard let pivot = (col..<3).max(by: { abs(m[$0][col]) < abs(m[$1][col]) }), abs(m[pivot][col]) > 1e-14 else {
                return near.reduce(0) { $0 + ys[$1] } / Double(near.count)
            }
            m.swapAt(col,pivot)
            for r in 0..<3 where r != col {
                let k = m[r][col]/m[col][col]
                if k != 0 { for c in col...3 { m[r][c] -= k*m[col][c] } }
            }
        }
        return m[0][3]/m[0][0]
    }
}
