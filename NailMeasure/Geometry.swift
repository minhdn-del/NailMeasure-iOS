import Foundation

// Points are normalized to the upright color image. No UIKit/preview coordinates here.
struct Point: Equatable, Codable {
    var x, y: Double
    init(_ x: Double, _ y: Double) { self.x = x; self.y = y }
    static func + (a: Point, b: Point) -> Point { Point(a.x + b.x, a.y + b.y) }
    static func - (a: Point, b: Point) -> Point { Point(a.x - b.x, a.y - b.y) }
    static func * (a: Point, b: Double) -> Point { Point(a.x * b, a.y * b) }
    var length: Double { hypot(x, y) }
    func dot(_ b: Point) -> Double { x * b.x + y * b.y }
    var inside: Bool { (0...1).contains(x) && (0...1).contains(y) }
    var clamped: Point { Point(min(1, max(0, x)), min(1, max(0, y))) }
}

struct Marks: Equatable {
    var left, right, tip, base: Point
    var points: [Point] { [left, right, tip, base] }
    var center: Point { (left + right) * 0.5 }
    mutating func set(_ index: Int, _ point: Point) {
        switch index {
        case 0: left = point
        case 1: right = point
        case 2: tip = point
        default: base = point
        }
    }
}

struct Calibration {
    var width, height, fx, fy, cx, cy: Double
    var center: Point
    var table: [Float]
    var rotated: Bool

    func native(_ p: Point) -> Point { rotated ? Point(p.y, 1 - p.x) : p }
    func ray(_ p: Point) -> Point {
        let origin = native(p)
        var pixel = Point(origin.x * width, origin.y * height)
        if table.count >= 2 {
            let corner = hypot(max(center.x, width - center.x), max(center.y, height - center.y))
            let delta = pixel - center
            let f = min(1, delta.length / corner) * Double(table.count - 1)
            let i = min(Int(f), table.count - 2)
            let t = f - Double(i)
            let factor = Double(table[i]) * (1-t) + Double(table[i+1]) * t
            pixel = pixel + delta * factor
        }
        return Point((pixel.x - cx) / fx, (pixel.y - cy) / fy)
    }
}

// Where the scale of a reading came from. `nearby` means the middle of the
// nail returned no usable depth and the same fingertip right around it did.
enum DepthSource: String, Codable {
    case center, interior, nearby
    var rank: Int { self == .center ? 0 : (self == .interior ? 1 : 2) }
}

struct Reading: Equatable {
    var width, length, distance, spread: Double
    var samples: Int
    var filtered: Bool
    var source = DepthSource.center
}

enum MeasurementError: String, Error {
    case marks = "Chỉnh bốn mốc để hai đường giao nhau gần vuông góc trên móng."
    case coverage = "LiDAR thiếu điểm quanh móng. Giữ tay phẳng, giữ máy cách móng khoảng 30 cm và chụp lại."
    case range = "Khoảng cách ngoài vùng thử. Giữ máy cách móng khoảng 25–35 cm."
    case uneven = "Độ sâu không ổn định. Đặt phẳng ngón, hướng camera thẳng xuống và chụp lại."
    case size = "Kích thước ngoài vùng thử. Kiểm tra lại vị trí bốn mốc."
}

struct DepthGrid {
    let width, height: Int
    let meters: [Float]
    let lens: Calibration
    let filtered: Bool

    // Estimate a robust local scale inside each nail. Never use raw edge depth
    // (mixed nail/skin/background). Width and length are frontal projections.
    func read(_ m: Marks) throws -> Reading {
        guard isComplete else { throw MeasurementError.coverage }
        guard m.points.allSatisfy(\.inside) else { throw MeasurementError.marks }
        let px = lens.ray(m.right) - lens.ray(m.left)
        let py = lens.ray(m.base) - lens.ray(m.tip)
        guard px.length > 0, py.length > 0,
              abs(px.dot(py)) < px.length * py.length * 0.50 else { throw MeasurementError.marks }
        let a = m.right - m.left, b = m.base - m.tip
        func cross(_ x: Point, _ y: Point) -> Double { x.x * y.y - x.y * y.x }
        let det = cross(a, b)
        guard abs(det) > 1e-8 else { throw MeasurementError.marks }
        let t = cross(m.tip - m.left, b) / det
        let u = cross(m.tip - m.left, a) / det
        guard (0.18...0.82).contains(t), (0.06...0.94).contains(u) else { throw MeasurementError.marks }

        let mid = (m.center + (m.tip + m.base) * 0.5) * 0.5
        let n = lens.native(mid)
        let radius = Int(ceil(max(a.length, b.length) * Double(max(width, height)) * 0.64)) + 1
        let sx = Int(n.x * Double(width)), sy = Int(n.y * Double(height))
        var depths = [Double]()
        var total = 0
        var wider = [Double]()
        var widerTotal = 0
        var around = [Double]()
        var aroundTotal = 0
        for y in max(0,sy-radius)...min(height-1,sy+radius) {
            for x in max(0,sx-radius)...min(width-1,sx+radius) {
                let sensor = Point((Double(x)+0.5)/Double(width), (Double(y)+0.5)/Double(height))
                let p = lens.rotated ? Point(1-sensor.y, sensor.x) : sensor
                let v = p - mid
                let u = cross(v,b)/det, t = cross(a,v)/det
                // The plate ends at 0.5. A slightly larger disc reaches the folds beside it.
                guard hypot(u,t) <= 0.62 else { continue }
                aroundTotal += 1
                let depth = Double(meters[y*width+x]) * 1000
                let valid = depth.isFinite && depth > 0
                if valid { around.append(depth) }
                guard hypot(u/0.39,t/0.34) <= 1 else { continue }
                widerTotal += 1
                if valid { wider.append(depth) }
                if hypot(u,t) <= 0.30 {
                    total += 1
                    if valid { depths.append(depth) }
                }
            }
        }
        // Prefer the core, then the central ellipse already checked for tilt.
        // A hollow center (glossy plate, dropped returns) may borrow the scale of
        // this same fingertip, never of the surface it rests on.
        var source = DepthSource.center
        if depths.count < 6 || depths.count*2 < total {
            if depths.count >= 3, depths.count*3 >= total, wider.count >= 6, wider.count*2 >= widerTotal {
                depths = wider
                source = .interior
            } else if let nearest = Self.surface(around,of:aroundTotal) {
                depths = nearest
                source = .nearby
            } else { throw MeasurementError.coverage }
        }
        depths.sort()
        let z = depths[depths.count/2]
        guard (160...460).contains(z) else { throw MeasurementError.range }
        let spread = depths[depths.count*9/10] - depths[depths.count/10]
        guard spread <= 8 else { throw MeasurementError.uneven }
        let w = px.length * z, h = py.length * z
        guard (3...30).contains(w), (2...45).contains(h) else { throw MeasurementError.size }
        return Reading(width: w, length: h, distance: z, spread: spread, samples: depths.count,
                       filtered: filtered, source: source)
    }

    // Mixed nail, skin and desk depths. Keep the nearest band holding a real
    // share of the samples: a finger is nearer than whatever it rests on. If
    // that band is not the front of the patch, the evidence is ambiguous.
    static func surface(_ values: [Double], of total: Int, band: Double = 5) -> [Double]? {
        guard values.count >= 8, values.count*4 >= total else { return nil }
        let sorted = values.sorted()
        let needed = max(6,(sorted.count*3+9)/10)
        var end = 0
        for start in sorted.indices {
            guard start*10 <= sorted.count else { return nil }
            while end < sorted.count, sorted[end]-sorted[start] <= band { end += 1 }
            if end-start >= needed { return Array(sorted[start..<end]) }
        }
        return nil
    }
}

// Derive orientation from a small patch inside the mask, not from screen motion.
// x runs left to right across the nail, y from free edge to cuticle, z away from lens.
struct NailTilt: Equatable {
    let roll, pitch: Double  // mm of depth change per mm of projected distance
}

extension DepthGrid {
    var isComplete: Bool {
        width > 0 && height > 0 && width <= Int.max / height && meters.count == width * height
    }

    // Coarse guidance only. Ignore isolated depth spikes, never use it as a nail measurement.
    var centerCentimeters: Int? {
        guard isComplete else { return nil }
        return Self.guidanceDistance(width:width,height:height) { x,y in meters[y*width+x] }
    }

    static func guidanceDistance(width: Int, height: Int, get: (Int,Int) -> Float) -> Int? {
        guard width > 0, height > 0 else { return nil }
        var near = [Float]()
        let radius = max(2, min(width,height) / 48)
        var count = 0
        for y in max(0,height/2-radius)...min(height-1,height/2+radius) {
            for x in max(0,width/2-radius)...min(width-1,width/2+radius) {
                count += 1
                let z = get(x,y)
                if z.isFinite && (0.10...0.65).contains(z) { near.append(z) }
            }
        }
        guard near.count >= 5, near.count * 2 > count else { return nil }
        near.sort()
        let mid = near[near.count/2]
        guard near[near.count*3/4] - near[near.count/4] < 0.04 else { return nil }
        return Int((mid*100).rounded())
    }

    // Depth of what surrounds the finger, relative to the nail. Evidence only:
    // it never changes a reading.
    func relief(at m: Marks, distance: Double) -> Double? {
        guard isComplete, m.points.allSatisfy(\.inside) else { return nil }
        let a = m.right - m.left, b = m.base - m.tip
        let det = a.x*b.y - a.y*b.x
        guard abs(det) > 1e-8 else { return nil }
        let mid = (m.center + (m.tip + m.base)*0.5)*0.5
        let native = lens.native(mid)
        let radius = Int(ceil(max(a.length,b.length) * Double(max(width,height)) * 2.6)) + 1
        let sx = Int(native.x*Double(width)), sy = Int(native.y*Double(height))
        var ring = [Double]()
        for j in max(0,sy-radius)...min(height-1,sy+radius) {
            for i in max(0,sx-radius)...min(width-1,sx+radius) {
                let q = Point((Double(i)+0.5)/Double(width),(Double(j)+0.5)/Double(height))
                let p = (lens.rotated ? Point(1-q.y,q.x) : q) - mid
                let reach = hypot((p.x*b.y-p.y*b.x)/det,(a.x*p.y-a.y*p.x)/det)
                guard reach >= 1.3, reach <= 2.6 else { continue }
                let z = Double(meters[j*width+i])*1000
                if z.isFinite && z > 0 { ring.append(z) }
            }
        }
        guard ring.count >= 12 else { return nil }
        ring.sort()
        return ring[ring.count*17/20]-distance
    }

    func tilt(at m: Marks, reading: Reading) -> NailTilt? {
        guard isComplete, m.points.allSatisfy(\.inside),
              reading.width > 0, reading.length > 0 else { return nil }
        let a = m.right - m.left, b = m.base - m.tip
        let det = a.x*b.y - a.y*b.x
        guard abs(det) > 1e-8 else { return nil }
        let mid = (m.center + (m.tip + m.base)*0.5)*0.5
        let native = lens.native(mid)
        let radius = Int(ceil(max(a.length,b.length) * Double(max(width,height)) * 0.56)) + 1
        let sx = Int(native.x*Double(width)), sy = Int(native.y*Double(height))
        var patch = [(x: Double, y: Double, z: Double)]()
        var total = 0
        for j in max(0,sy-radius)...min(height-1,sy+radius) {
            for i in max(0,sx-radius)...min(width-1,sx+radius) {
                let q = Point((Double(i)+0.5)/Double(width),(Double(j)+0.5)/Double(height))
                let p = (lens.rotated ? Point(1-q.y,q.x) : q) - mid
                let u = (p.x*b.y-p.y*b.x)/det
                let v = (a.x*p.y-a.y*p.x)/det
                guard hypot(u/0.39,v/0.34) <= 1 else { continue }
                total += 1
                let z = Double(meters[j*width+i])*1000
                guard z.isFinite, abs(z-reading.distance) < 12 else { continue }
                patch.append((u*reading.width,v*reading.length,z))
            }
        }
        // Fit both gradients together. Reject missing support and incoherent depths.
        guard patch.count >= 9, patch.count*4 >= total*3 else { return nil }
        let n = Double(patch.count)
        let mx = patch.reduce(0) { $0 + $1.x } / n
        let my = patch.reduce(0) { $0 + $1.y } / n
        let mz = patch.reduce(0) { $0 + $1.z } / n
        var xx = 0.0, xy = 0.0, yy = 0.0, xz = 0.0, yz = 0.0
        for p in patch {
            let x = p.x - mx, y = p.y - my, z = p.z - mz
            xx += x*x
            xy += x*y
            yy += y*y
            xz += x*z
            yz += y*z
        }
        let d = xx*yy-xy*xy
        guard d > 1e-6, xx/n > 0.012*reading.width*reading.width,
              yy/n > 0.010*reading.length*reading.length else { return nil }
        let roll = (xz*yy - yz*xy)/d
        let pitch = (yz*xx - xz*xy)/d
        var errors = 0.0
        for p in patch {
            let e = p.z-mz - roll*(p.x-mx) - pitch*(p.y-my)
            errors += e*e
        }
        let rms = sqrt(errors/n)
        let uncertainty = sqrt(errors/(n-3) * yy/d)
        guard rms < 1.6, uncertainty < 0.105 else { return nil }
        return NailTilt(roll:roll,pitch:pitch)
    }
}
