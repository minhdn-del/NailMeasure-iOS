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
}
