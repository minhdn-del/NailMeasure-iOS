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

    /// The same angle with its direction: above zero the lens looks down on the nail, below zero
    /// up at it. The screen faces the person, so gravity along the way out of the screen turns
    /// negative when the lens dips.
    static func pitch(gravity z: Double) -> Double {
        -asin(min(1,max(-1,z))) * 180 / .pi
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
        case double = "Ảnh có hai đường mép. Hạ máy ngang đầu ngón cho chỉ còn mép móng, hoặc tự đặt mốc 3."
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

    /// A place along a probe where one steady colour gives way to another.
    private struct Step { let at: Double; let level: Double }

    private static let probes = 64
    /// How many neighbouring probes shape the line at one place.
    private static let neighbours = 11

    /// Follows the upper edge from `left` to `right`. With `through`, a third mark placed by the
    /// person, the line through that mark is the edge, whatever else runs beside it.
    static func follow(_ image: Pixels, left: CGPoint, right: CGPoint, through: CGPoint? = nil) throws -> ArchTrace {
        let side = Double(image.side)
        let ax = Double(left.x)*side, ay = Double(left.y)*side
        let bx = Double(right.x)*side, by = Double(right.y)*side
        guard image.valid else { throw Issue.faint }
        guard [ax,ay,bx,by].allSatisfy({ $0.isFinite }), bx > ax else { throw Issue.order }
        let chord = ((bx-ax)*(bx-ax) + (by-ay)*(by-ay)).squareRoot()
        guard chord >= 0.20*side else { throw Issue.narrow }
        // Unit steps along the chord and square to it, away from the finger.
        let ex = (bx-ax)/chord, ey = (by-ay)/chord
        let nx = ey, ny = -ex

        // A third mark says which line is meant. It has to stand over the chord, between the other two.
        var pin: (u: Double, above: Double)?
        if let through {
            let hx = Double(through.x)*side - ax, hy = Double(through.y)*side - ay
            guard hx.isFinite, hy.isFinite else { throw Issue.order }
            let u = (hx*ex + hy*ey)/chord, above = (hx*nx + hy*ny)/chord
            guard (0.2...0.8).contains(u), above > 0.02 else { throw Issue.shape }
            pin = (u, above)
        }

        // First look: straight up from the chord. Every step in colour there lies on one circle
        // through both marks. The nail is the circle that most probes agree on, whatever else
        // crosses the ground behind it. With a third mark, the circle through all three is taken.
        var seen = [(u: Double, above: [Double])]()
        let coarse = 40
        for i in 0..<(pin == nil ? coarse : 0) {
            let u = (Double(i)+0.5)/Double(coarse)
            guard (0.15...0.85).contains(u) else { continue }
            let px = ax + ex*u*chord, py = ay + ey*u*chord
            let found = steps(image, fromX: px + nx*0.60*chord, y: py + ny*0.60*chord,
                              towardsX: -nx, y: -ny, length: 0.68*chord)
            seen.append((u, found.map { 0.60 - $0.at/chord }.filter { $0 > 0.01 }))
        }
        var best = (votes: 0, rises: [Double]())
        for probe in seen {
            for above in probe.above {
                let trial = min(0.5,max(0.04,ArchProfile.rise(along: probe.u, above: above)))
                var rises = [Double]()
                for other in seen {
                    let wanted = ArchProfile.height(trial, at: other.u)
                    guard let near = other.above.min(by: { abs($0-wanted) < abs($1-wanted) }),
                          abs(near-wanted) < 0.035 else { continue }
                    rises.append(ArchProfile.rise(along: other.u, above: near))
                }
                if rises.count > best.votes { best = (rises.count, rises) }
            }
        }
        let first: Double
        if let pin {
            first = min(0.5,max(0.04,ArchProfile.rise(along: pin.u, above: pin.above)))
        } else {
            guard best.votes*10 >= seen.count*6 else { throw Issue.faint }
            let agreed = best.rises.sorted()
            first = min(0.5,max(0.04,agreed[agreed.count/2]))
        }

        // Second look: square to that circle, so every probe crosses the edge squarely.
        let radius = (0.25 + first*first)/(2*first)
        let depth = radius - first
        let cx = (ax+bx)/2 - nx*depth*chord, cy = (ay+by)/2 - ny*depth*chord
        let half = atan2(0.5,depth)
        let reach = 0.16
        var places = [(x: Double, gaps: [Double])]()
        for j in 0..<probes {
            let x = 2*(Double(j)+0.5)/Double(probes) - 1
            let angle = x*half
            let dx = sin(angle)*ex + cos(angle)*nx, dy = sin(angle)*ey + cos(angle)*ny
            let start = (radius+reach)*chord
            let found = steps(image, fromX: cx + dx*start, y: cy + dy*start, towardsX: -dx, y: -dy, length: 2*reach*chord)
                .sorted { $0.level > $1.level }.prefix(6)
            guard !found.isEmpty else { continue }
            places.append((x, found.map { (start-$0.at)/(radius*chord) - 1 }))
        }
        let coverage = Double(places.count)/Double(probes)
        guard coverage >= 0.8 else { throw Issue.faint }

        // Where the third mark stands among the probes, and how far off the first circle.
        var anchor: (x: Double, gap: Double)?
        if let through {
            let px = Double(through.x)*side - cx, py = Double(through.y)*side - cy
            anchor = (atan2(px*ex + py*ey, px*nx + py*ny)/half, (px*px + py*py).squareRoot()/(radius*chord) - 1)
        }
        // One step from every probe: the line that bends least and ends at both marks.
        let chosen = smoothest(places, radius: radius, anchor: anchor)
        let xs = places.map { $0.x }
        let gaps = places.indices.map { places[$0].gaps[chosen[$0]] }

        // A smooth line through the chosen steps. Each place leans on its own neighbours, so a flat top or
        // full sides are followed as they are. Steps far from the line are strays and are left out.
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
        // The line has to pass the third mark. If it does not, no edge was found where the person pointed.
        if let anchor {
            guard abs(smooth(keptX, keptY, at: anchor.x) - anchor.gap)*radius <= 0.02 else { throw Issue.shape }
        }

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
        // The edge of a nail bulges outwards all the way. A line that turns inwards has left the
        // nail for something behind it, such as the far edge of the table.
        var hollow = 0.0
        let stride = pieces/16
        for i in stride...(pieces-stride) { hollow = max(hollow, heights[i+stride] - 2*heights[i] + heights[i-stride]) }
        guard (1.0...1.5908).contains(factor), (0.03...0.52).contains(rise),
              (heights.min() ?? 0) > -0.02, hollow <= 0.004 else { throw Issue.shape }
        // A second edge that runs from mark to mark like the traced one, only higher or lower, means
        // the photo shows the face of the nail as well as its front edge. Which of the two is the
        // edge is not something the colours can tell.
        var beside = [(traced: Double, above: [Double])]()
        var cursor = 0
        for probe in seen {
            while cursor < pieces-1, ((line[cursor+1].x-ax)*ex + (line[cursor+1].y-ay)*ey)/chord < probe.u { cursor += 1 }
            let traced = ((line[cursor].x-ax)*nx + (line[cursor].y-ay)*ny)/chord
            guard traced > 0.03 else { continue }
            beside.append((traced, probe.above.filter { abs($0-traced) > 0.02 }))
        }
        // With a third mark the person has already said which of two lines is meant.
        for probe in (through == nil ? beside : []) {
            for above in probe.above {
                let scale = above/probe.traced
                let votes = beside.filter { other in other.above.contains { abs($0 - scale*other.traced) < 0.02 } }.count
                if votes*10 >= seen.count*6 { throw Issue.double }
            }
        }
        return ArchTrace(factor: factor, rise: rise, outline: outline, coverage: coverage, scatter: scatter)
    }

    private static let spacing = 2/Double(probes)

    /// Picks one step for every probe. The cost of a line is how sharply it turns from probe to
    /// probe, how far its two ends lie from the marks, and how far it passes from a third mark.
    /// Heights are in chord lengths.
    private static func smoothest(_ places: [(x: Double, gaps: [Double])], radius: Double,
                                  anchor: (x: Double, gap: Double)? = nil) -> [Int] {
        let count = places.count
        guard count >= 3 else { return places.map { _ in 0 } }
        let pull = 2.0, hold = 4.0
        func height(_ j: Int, _ k: Int) -> Double { places[j].gaps[k]*radius }
        // What a step costs for where it lies: the ends belong at the marks, and the probes either
        // side of a third mark belong on it.
        func place(_ j: Int, _ k: Int) -> Double {
            var cost = j == 0 || j == count-1 ? pull*height(j,k)*height(j,k) : 0
            if let anchor, abs(places[j].x - anchor.x) <= 2.5*spacing {
                let off = (places[j].gaps[k] - anchor.gap)*radius
                cost += hold*off*off
            }
            return cost
        }
        // cost[a][b]: the best line so far that ends with step a of the probe before and step b of this one.
        var cost = places[0].gaps.indices.map { a in places[1].gaps.indices.map { b in place(0,a) + place(1,b) } }
        var came = [[[Int]]]()
        for j in 2..<count {
            let d1 = places[j-1].x-places[j-2].x, d2 = places[j].x-places[j-1].x
            var next = [[Double]](), from = [[Int]]()
            for b in places[j-1].gaps.indices {
                var row = [Double](), back = [Int]()
                for c in places[j].gaps.indices {
                    var least = Double.infinity, via = 0
                    for a in places[j-2].gaps.indices {
                        let turn = ((height(j,c)-height(j-1,b))/d2 - (height(j-1,b)-height(j-2,a))/d1)*2*spacing*spacing/(d1+d2)
                        let total = cost[a][b] + turn*turn
                        if total < least { least = total; via = a }
                    }
                    row.append(least + place(j,c)); back.append(via)
                }
                next.append(row); from.append(back)
            }
            cost = next; came.append(from)
        }
        var end = (b: 0, c: 0), least = Double.infinity
        for b in cost.indices { for c in cost[b].indices {
            if cost[b][c] < least { least = cost[b][c]; end = (b,c) }
        } }
        var chosen = [Int](repeating: 0, count: count)
        chosen[count-1] = end.c; chosen[count-2] = end.b
        var j = count-1
        while j >= 2 {
            chosen[j-2] = came[j-2][chosen[j-1]][chosen[j]]
            j -= 1
        }
        return chosen
    }

    /// Every place along a probe where the colour moves from one steady colour to another. The
    /// place is where the colour is half way between the two.
    private static func steps(_ image: Pixels, fromX x: Double, y: Double,
                              towardsX dx: Double, y dy: Double, length: Double) -> [Step] {
        let step = 0.5
        var colours = [(Double,Double,Double)]()
        var offset = 0.0
        var t = 0.0
        while t <= length {
            if let c = colour(image, x + dx*t, y + dy*t) {
                if colours.isEmpty { offset = t }
                colours.append(c)
            } else if !colours.isEmpty { break }
            t += step
        }
        let count = colours.count
        let width = 4
        guard count >= 6*width else { return [] }
        // sums[i] holds the colours before sample i, so a stretch is the difference of two entries.
        var sums = [(Double,Double,Double)](repeating: (0,0,0), count: count+1)
        for i in 0..<count { sums[i+1] = (sums[i].0+colours[i].0, sums[i].1+colours[i].1, sums[i].2+colours[i].2) }
        var change = [Double](repeating: 0, count: count)
        for i in width...(count-width) {
            let r = (sums[i+width].0-sums[i].0) - (sums[i].0-sums[i-width].0)
            let g = (sums[i+width].1-sums[i].1) - (sums[i].1-sums[i-width].1)
            let b = (sums[i+width].2-sums[i].2) - (sums[i].2-sums[i-width].2)
            change[i] = (r*r + g*g + b*b).squareRoot()/Double(width)
        }
        let quiet = change[width...(count-width)].sorted()
        let floor = max(14, 4*quiet[quiet.count/2])
        func middle(_ range: Range<Int>) -> (Double,Double,Double) {
            let r = range.map { colours[$0].0 }.sorted(), g = range.map { colours[$0].1 }.sorted(), b = range.map { colours[$0].2 }.sorted()
            return (r[r.count/2], g[g.count/2], b[b.count/2])
        }
        var peaks = [Int]()
        for i in width...(count-width) where change[i] > floor {
            var top = true
            for k in max(width,i-3)...min(count-width,i+3) where k != i {
                if change[k] > change[i] || (change[k] == change[i] && k < i) { top = false; break }
            }
            if top { peaks.append(i) }
        }
        var found = [Step]()
        // The steady colour either side of a step runs as far as the next step, so a thin strip of
        // table between the wall and the finger keeps its own colour.
        let trim = 2, far = 12
        for (n, i) in peaks.enumerated() {
            let before = n > 0 ? peaks[n-1] : 0, after = n+1 < peaks.count ? peaks[n+1] : count
            var outside = max(before+trim, i-trim-far)..<(i-trim)
            if outside.isEmpty { outside = ((before+i)/2)..<((before+i)/2+1) }
            var inside = (i+trim)..<min(after-trim, i+trim+far)
            if inside.isEmpty { inside = min(count-1,(i+after)/2)..<(min(count-1,(i+after)/2)+1) }
            let outer = middle(outside), inner = middle(inside)
            let axis = (inner.0-outer.0, inner.1-outer.1, inner.2-outer.2)
            let square = axis.0*axis.0 + axis.1*axis.1 + axis.2*axis.2
            guard square >= 22*22 else { continue }
            func share(_ k: Int) -> Double {
                ((colours[k].0-outer.0)*axis.0 + (colours[k].1-outer.1)*axis.1 + (colours[k].2-outer.2)*axis.2)/square
            }
            let low = max(before, i-2*width), high = min(after, i+2*width, count-1)
            var k = i
            while k > low+1, share(k-1) >= 0.5 { k -= 1 }
            while k < high, share(k) < 0.5 { k += 1 }
            guard k >= 1 else { continue }
            let from = share(k-1), to = share(k)
            guard to > from, from < 0.5, to >= 0.5 else { continue }
            found.append(Step(at: offset + (Double(k-1) + (0.5-from)/(to-from))*step, level: square.squareRoot()))
        }
        return found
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
