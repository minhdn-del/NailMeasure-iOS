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
        case incomplete = "Chọn lần lượt hai mép và đỉnh vòm."
        case order = "Chọn mép trái trước, sau đó mép phải."
        case narrow = "Hai mép quá gần. Hãy phóng to ảnh trước khi đặt mốc."
        case offCenter = "Đặt đỉnh gần giữa hai mép. Nếu ảnh xiên, hãy chụp lại."
        case inverted = "Đỉnh phải nằm trên đường nối hai mép."
        case tooHigh = "Vòm vượt quá nửa vòng tròn. Kiểm tra lại ba điểm."
    }

    static func ratio(_ points: [CGPoint]) throws -> Double {
        guard points.count == 3, points.allSatisfy({ (0...1).contains($0.x) && (0...1).contains($0.y) })
        else { throw Issue.incomplete }
        let a = points[0], b = points[1], c = points[2]
        let dx = Double(b.x-a.x), dy = Double(b.y-a.y)
        let px = Double(c.x-a.x), py = Double(c.y-a.y)
        guard dx > 0 else { throw Issue.order }
        let squared = dx*dx + dy*dy
        guard squared >= 0.20*0.20 else { throw Issue.narrow }
        guard (0.32...0.68).contains((px*dx+py*dy)/squared) else { throw Issue.offCenter }
        // Perpendicular distance divided by chord length, invariant under zoom and roll.
        let alpha = (dy*px-dx*py)/squared
        guard alpha >= -1e-9 else { throw Issue.inverted }
        guard alpha <= 0.5+1e-9 else { throw Issue.tooHigh }
        return min(0.5,max(0,alpha))
    }
}
