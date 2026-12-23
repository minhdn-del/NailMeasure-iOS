import Foundation

struct FingerAxis {
    var finger: Int // 0 thumb ... 4 little
    var tip, joint: Point
}

struct Proposal {
    var marks: Marks
    var outline: [Point]
    var finger: Int?
}

// Segment probability islands, then measure cross-sections perpendicular to each finger.
// Metric scale is deliberately absent here: the network proposes edges only.
enum Regions {
    static func find(mask: [Float], side: Int, aspect: Double, axes: [FingerAxis], closeUp: Bool = false) -> [Proposal] {
        guard side > 0, mask.count == side*side else { return [] }
        var seen = [Bool](repeating: false, count: mask.count)
        var proposed = [Proposal]()
        for start in mask.indices where !seen[start] && mask[start] >= 0.5 {
            seen[start] = true
            var queue = [start]
            var i = 0
            while i < queue.count {
                let v = queue[i], x = v%side, y = v/side
                i += 1
                for (nx,ny) in [(x+1,y),(x-1,y),(x,y+1),(x,y-1)] {
                    guard (0..<side).contains(nx), (0..<side).contains(ny) else { continue }
                    let j = ny*side + nx
                    if !seen[j] && mask[j] >= 0.5 {
                        seen[j] = true
                        queue.append(j)
                    }
                }
            }
            guard queue.count >= max(12, mask.count/6500), queue.count < mask.count/(closeUp ? 2 : 10) else { continue }
            if closeUp {
                // A partial mask can measure as a perfectly stable but narrow nail.
                guard !queue.contains(where: {
                    $0%side < 2 || $0%side >= side-2 || $0/side < 2 || $0/side >= side-2
                }) else { continue }
                let mean = queue.reduce(0.0) { $0 + Double(mask[$1]) } / Double(queue.count)
                guard mean > 0.72 else { continue }
            }
            guard let p = fit(queue, side: side, aspect: aspect, axes: axes,
                              tolerance: closeUp ? 0.15 : 0.055) else { continue }
            if closeUp && !supportsDepthPatch(p.marks, component:queue, side:side) { continue }
            proposed.append(p)
        }
        return proposed.sorted { $0.marks.center.x < $1.marks.center.x }
    }

    // A crescent or two regions joined by glare can produce plausible outer
    // endpoints. Verify that the central depth patch lies on this same island.
    private static func supportsDepthPatch(_ marks: Marks, component: [Int], side: Int) -> Bool {
        let members = Set(component)
        let mid = (marks.center + (marks.tip + marks.base)*0.5)*0.5
        let a = marks.right-marks.left, b = marks.base-marks.tip
        var inside = 0, total = 0
        for y in -4...4 {
            for x in -4...4 where x*x+y*y <= 16 {
                let p = mid + a*(Double(x)*0.065) + b*(Double(y)*0.065)
                total += 1
                let i = Int(floor(p.x*Double(side))), j = Int(floor(p.y*Double(side)))
                if (0..<side).contains(i), (0..<side).contains(j), members.contains(j*side+i) {
                    inside += 1
                }
            }
        }
        return inside*4 >= total*3
    }

    static func fit(_ indices: [Int], side: Int, aspect: Double, axes: [FingerAxis], tolerance: Double = 0.055) -> Proposal? {
        let step = 1/Double(side)
        func scale(_ p: Point) -> Point { Point(p.x * aspect, p.y) }
        func normalize(_ p: Point) -> Point { Point(p.x/aspect, p.y) }
        let pixels = indices.map { i in
            scale(Point((Double(i%side)+0.5)*step, (Double(i/side)+0.5)*step))
        }
        let center = pixels.reduce(Point(0,0), +) * (1 / Double(pixels.count))
        let nearby = axes.map { axis -> (FingerAxis, Double) in
            let target = axis.tip * 0.7 + axis.joint * 0.3
            return (axis,(scale(target) - center).length)
        }.min { $0.1 < $1.1 }
        let aligned = nearby.flatMap { $0.1 < tolerance ? $0.0 : nil }
        var down = Point(0,1)
        if let axis = aligned {
            let v = scale(axis.joint - axis.tip)
            if v.length > 0.01 { down = v * (1 / v.length) }
        }
        let across = Point(down.y, -down.x)
        let offsets = pixels.map { ($0-center).dot(down) }
        guard let y0 = offsets.min(), let y1 = offsets.max(), y1-y0 > step*3 else { return nil }
        let n = max(4, Int((y1-y0)/step)+1)
        var lo = [Double](repeating: .infinity, count: n)
        var hi = [Double](repeating: -.infinity, count: n)
        var top = Double.infinity, bottom = -Double.infinity
        for (i, p) in pixels.enumerated() {
            let x = (p-center).dot(across)
            let j = min(n-1, Int((offsets[i]-y0)/step))
            lo[j] = min(lo[j], x-step*aspect/2)
            hi[j] = max(hi[j], x+step*aspect/2)
            if abs(x) < step {
                top = min(top, offsets[i]-step/2)
                bottom = max(bottom, offsets[i]+step/2)
            }
        }
        guard bottom > top else { return nil }
        var outlineL = [Point](), outlineR = [Point]()
        var best = 0.0
        var ends: (Point,Point)?
        for j in 0..<n where hi[j] > lo[j] {
            let dy = y0 + Double(j)*step
            let mid = center + down*dy
            let l = normalize(mid + across*lo[j])
            let r = normalize(mid + across*hi[j])
            outlineL.append(l)
            outlineR.append(r)
            guard j >= 1, j < n-1, dy > top, dy < bottom else { continue }
            let xs = [lo[j-1],lo[j],lo[j+1]].sorted()
            let xe = [hi[j-1],hi[j],hi[j+1]].sorted()
            let w = xe[1]-xs[1]
            // Prefer the middle of a plateau rather than the first equally wide row.
            let score = w - abs(dy)*0.07
            if score > best {
                best = score
                ends = (normalize(mid + across*xs[1]), normalize(mid + across*xe[1]))
            }
        }
        guard let (left,right) = ends else { return nil }
        let w = scale(right-left).length
        guard (0.24...2.5).contains(w/(bottom-top)), w > 0.009 else { return nil }
        let marks = Marks(left: left, right: right, tip: normalize(center + down*top),
                          base: normalize(center + down*bottom))
        guard marks.points.allSatisfy({ (0.003...0.997).contains($0.x) && (0.003...0.997).contains($0.y) }) else { return nil }
        return Proposal(marks: marks, outline: outlineL + outlineR.reversed(), finger: aligned?.finger)
    }
}

// Nudge one end of a measured axis onto a nearby contrast edge. Points are
// normalized, the search runs in pixels of the analysed image.
struct EdgeSearch {
    let width, height: Int
    let sample: (Point) -> Double

    private func strength(_ q: Point, _ dir: Point, _ length: Double) -> Double {
        let along = Point(dir.y,-dir.x)
        var slopes = [Double]()
        for row in -4...4 {
            let p = q + along*(Double(row)*max(1,length*0.022))
            let inner = sample(p-dir*1.5) + sample(p-dir*3)
            let outer = sample(p+dir*1.5) + sample(p+dir*3)
            slopes.append((inner-outer)*0.5)
        }
        return abs(slopes.sorted()[4])
    }

    private func pixel(_ p: Point) -> Point { Point(p.x*Double(width),p.y*Double(height)) }

    func snap(_ start: Point, opposing: Point) -> Point {
        let s = pixel(start), diff = s-pixel(opposing)
        guard diff.length > 16 else { return start }
        return strongest(from:s,diff:diff,outward:nil) ?? start
    }

    // The finger outline against the desk often beats the nail edge. Skin always
    // separates a real side edge from that outline, so a long outward move needs
    // another edge beyond it. Otherwise stay close to the segmented nail.
    func snapInsideFinger(_ start: Point, opposing: Point) -> Point {
        let s = pixel(start), diff = s-pixel(opposing)
        guard diff.length > 16 else { return start }
        let dir = diff*(1/diff.length)
        let free = snap(start,opposing:opposing)
        let q = pixel(free)
        guard (q-s).dot(dir) > diff.length*0.04 else { return free }
        for gap in stride(from:max(6,diff.length*0.06),through:diff.length*0.36,by:1) {
            if strength(q+dir*gap,dir,diff.length) >= 14 { return free }
        }
        return strongest(from:s,diff:diff,outward:max(1,Int(diff.length*0.04))) ?? start
    }

    // With an outward bound, accept local peaks only. The rising flank of an
    // edge that lies beyond the bound is not an edge of its own.
    private func strongest(from s: Point, diff: Point, outward: Int?) -> Point? {
        let dir = diff*(1/diff.length)
        let limit = max(2,min(20,Int(diff.length*0.16)))
        var best = 6.0
        var step: Double?
        for offset in -limit...min(limit,outward ?? limit) {
            let q = s + dir*Double(offset)
            let value = strength(q,dir,diff.length)
            if outward != nil, value < strength(q-dir,dir,diff.length) || value < strength(q+dir,dir,diff.length) {
                continue
            }
            let score = value * (1-0.38*Double(abs(offset))/Double(limit))
            if score > best { best = score; step = Double(offset) }
        }
        var winner = s
        if var k = step {
            // Place the edge between pixels: the vertex of a parabola through
            // the peak and its two neighbours.
            let before = strength(s+dir*(k-1),dir,diff.length), after = strength(s+dir*(k+1),dir,diff.length)
            let curve = before-2*strength(s+dir*k,dir,diff.length)+after
            if curve < 0 { k += min(0.5,max(-0.5,0.5*(before-after)/curve)) }
            winner = s + dir*k
        }
        let result = Point(winner.x/Double(width),winner.y/Double(height))
        return result.inside ? result : nil
    }
}

// A bright desk can produce a much stronger edge than the nail fold.
// Seek a second, continuous ridge inside each silhouette. Require evidence
// on both sides, a valley between each pair, and never force a width ratio.
enum NailSidewalls {
    // Prefer confirmed folds on both sides. Without them, never leave the ends
    // on the finger outline just because it has the strongest contrast.
    static func locate(_ m: Marks, search: EdgeSearch) -> Marks {
        let first = Marks(left:search.snap(m.left,opposing:m.right), right:search.snap(m.right,opposing:m.left),
                          tip:search.snap(m.tip,opposing:m.base), base:search.snap(m.base,opposing:m.tip))
        let folds = refine(first,pixels:search.width) { search.sample($0*Double(search.width)) }
        guard folds == first else { return folds }
        return Marks(left:search.snapInsideFinger(m.left,opposing:m.right),
                     right:search.snapInsideFinger(m.right,opposing:m.left),tip:first.tip,base:first.base)
    }

    static func refine(_ marks: Marks, pixels: Int, luma: (Point) -> Double) -> Marks {
        let across = marks.right-marks.left
        let down = marks.base-marks.tip
        let width = across.length * Double(pixels)
        guard width >= 32, down.length > 0 else { return marks }
        let row = down * (across.length/down.length)
        let rows = [-0.04,0.015,0.07,0.125,0.18,0.235,0.29]
        func ridge(_ edge: Point, direction: Double) -> Point? {
            let normal = across * direction
            let gap = max(1/width,0.024)
            let step = max(1/width,0.005)
            var profile = [(offset:Double, strength:Double)]()
            for offset in stride(from:-0.20,through:0.125,by:step) {
                let center = edge + normal*offset
                var contrast = [Double]()
                for y in rows {
                    let p = center + row*y
                    let inside = p-normal*gap, outside = p+normal*gap
                    guard inside.inside, outside.inside else { continue }
                    contrast.append(luma(outside)-luma(inside))
                }
                guard contrast.count >= 5 else { continue }
                contrast.sort()
                profile.append((offset,contrast[contrast.count/2]))
            }
            guard let outer = profile.filter({ $0.offset >= -0.05 }).max(by:{ abs($0.strength)<abs($1.strength) }),
                  abs(outer.strength) >= 23 else { return nil }
            let candidates = profile.filter { $0.offset <= min(-0.035,outer.offset-0.075) }
            guard let inner = candidates.max(by:{ $0.strength<$1.strength }), inner.strength >= 7,
                  profile.contains(where:{ $0.offset > inner.offset && $0.offset < outer.offset && $0.strength < 3 })
            else { return nil }
            return edge + normal*inner.offset
        }
        guard let left = ridge(marks.left,direction:-1), let right = ridge(marks.right,direction:1)
        else { return marks }
        return Marks(left:left,right:right,tip:marks.tip,base:marks.base)
    }
}
