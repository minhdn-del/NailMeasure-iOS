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

struct Reading: Equatable {
    var width, length, distance, spread: Double
    var samples: Int
    var filtered: Bool
}

enum MeasurementError: String, Error {
    case marks = "Chỉnh bốn mốc để hai đường giao nhau gần vuông góc trên móng."
    case coverage = "Thiếu điểm LiDAR ở giữa móng. Đưa ngón vào giữa ảnh và chụp lại."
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
        let radius = Int(ceil(max(a.length, b.length) * Double(max(width, height)) * 0.42)) + 1
        let sx = Int(n.x * Double(width)), sy = Int(n.y * Double(height))
        var depths = [Double]()
        var total = 0
        for y in max(0,sy-radius)...min(height-1,sy+radius) {
            for x in max(0,sx-radius)...min(width-1,sx+radius) {
                let sensor = Point((Double(x)+0.5)/Double(width), (Double(y)+0.5)/Double(height))
                let p = lens.rotated ? Point(1-sensor.y, sensor.x) : sensor
                let v = p - mid
                if hypot(cross(v,b)/det, cross(a,v)/det) > 0.30 { continue }
                total += 1
                let depth = Double(meters[y*width+x]) * 1000
                if depth.isFinite && depth > 0 { depths.append(depth) }
            }
        }
        guard depths.count >= 6, depths.count*2 >= total else { throw MeasurementError.coverage }
        depths.sort()
        let z = depths[depths.count/2]
        guard (160...460).contains(z) else { throw MeasurementError.range }
        let spread = depths[depths.count*9/10] - depths[depths.count/10]
        guard spread <= 8 else { throw MeasurementError.uneven }
        let w = px.length * z, h = py.length * z
        guard (3...30).contains(w), (2...45).contains(h) else { throw MeasurementError.size }
        return Reading(width: w, length: h, distance: z, spread: spread, samples: depths.count, filtered: filtered)
    }
}
