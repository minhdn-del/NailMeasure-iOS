import Foundation

// A touch is a noisy feature, never a direct measure of the nail.
struct TouchFit {
    struct Sample: Codable, Equatable {
        let target: Int
        let radius, width: Double
    }
    struct Profile: Codable {
        let display: PhysicalDisplay
        let revision: String
        let samples: [Sample]

        static func restore(_ data: Data, display: PhysicalDisplay, engine: NailSizingEngine) -> [Sample] {
            guard let p = try? JSONDecoder().decode(Self.self, from: data),
                  p.display == display, p.revision == engine.revision,
                  p.samples.count <= 10, Set(p.samples.map(\.target)).count == p.samples.count,
                  p.samples.allSatisfy({ TouchFit.accepts($0, engine: engine) }) else { return [] }
            return p.samples
        }
    }

    // Round only after rejecting missing/noisy data. The cutoffs are pilot guardrails.
    static func radius(points: Double, tolerance: Double, unit: Double) -> Double? {
        guard (4...9).contains(unit), tolerance >= 0, tolerance <= points * 0.6,
              (1...12).contains(points / unit) else { return nil }
        return (points / unit * 10).rounded() / 10
    }

    static func stableRadius(_ values: [Double]) -> Double? {
        let sorted = values.sorted()
        guard let low = sorted.first, let high = sorted.last, low >= 1, high <= 12,
              high <= low * 1.35 else { return nil }
        return sorted[sorted.count / 2]
    }

    static func accepts(_ sample: Sample, engine: NailSizingEngine) -> Bool {
        guard (0..<10).contains(sample.target), (1...12).contains(sample.radius),
              (5...22).contains(sample.width) else { return false }
        let finger = engine.fingers[sample.target % 5]
        return (0.75...1.25).contains(sample.width / finger.start)
    }

    // Never turn an unchanged prediction into a new training label.
    static func label(target: Int, radius: Double?, width: Double?, suggestion: Double?,
                      engine: NailSizingEngine) -> Sample? {
        guard let radius, let width else { return nil }
        if let suggestion, abs(width - suggestion) < 0.05 { return nil }
        let sample = Sample(target: target, radius: radius, width: width)
        return accepts(sample, engine: engine) ? sample : nil
    }

    let samples: [Sample]

    // Distance-weighted k-nearest-neighbour regression over user-confirmed examples.
    // Learn relative opening, so a thumb never transfers its absolute width to a pinky.
    func predict(target: Int, radius: Double, engine: NailSizingEngine) -> Double? {
        guard (0..<10).contains(target), (1...12).contains(radius) else { return nil }
        let base = engine.fingers[target % 5].start
        var neighbours: [(distance: Double, scale: Double, target: Int)] = []
        for s in samples where Self.accepts(s, engine: engine) {
            let reference = engine.fingers[s.target % 5].start
            let contact = log(radius / s.radius)
            guard abs(contact) <= log(1.9) else { continue }
            let kind = s.target == target ? 0.0 : (s.target % 5 == target % 5 ? 0.12 : 0.42)
            let gap = log(base / reference)
            let distance = sqrt(contact * contact + gap * gap + kind * kind)
            neighbours.append((distance, s.width / reference, s.target))
        }
        let closest = neighbours.sorted { $0.distance < $1.distance }.prefix(4)
        guard Set(closest.map(\.target)).count >= 2,
              let low = closest.map(\.scale).min(), let high = closest.map(\.scale).max(),
              high - low <= 0.20 else { return nil }
        var weight = 0.0, sum = 0.0
        for sample in closest {
            let w = 1 / (0.025 + sample.distance * sample.distance)
            weight += w
            sum += w * sample.scale
        }
        let width = (base * sum / weight * 10).rounded() / 10
        guard engine.estimate(screen: width, finger: target % 5, arch: .normal)?.outside == false else { return nil }
        return width
    }
}
