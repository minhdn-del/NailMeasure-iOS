import Foundation

struct PhysicalDisplay: Codable, Equatable {
    let model: String
    let points, pixels: Double
    let ppi: Double?
    let revision: String
    var override: Double?

    // Scope manual calibration to one device geometry, including Display Zoom.
    var key: String { "screen.mm.\(model).\(points).\(pixels)" }
    var pointsPerMM: Double? {
        guard points.isFinite, pixels.isFinite, points > 0, pixels > 0 else { return nil }
        let value = override ?? ((ppi ?? 0) / 25.4 * points / pixels)
        guard (4...9).contains(value), value * 50 <= points else { return nil }
        return value
    }
}

struct PPICatalog: Decodable {
    let revision: String
    let models: [String: Double]

    func display(model: String, points: Double, pixels: Double) -> PhysicalDisplay {
        PhysicalDisplay(model: model, points: points, pixels: pixels,
                        ppi: models[model], revision: revision)
    }
}

enum Arch: String, Codable, CaseIterable { case flat, normal, high }

/// Why a finger deserves another look. Amounts are in mm.
enum SizingIssue: Equatable {
    case missing
    case readings(Double)
    case reference(Double)
    case hands(Double)
    case thumb, pinky, outside, uncharted, eye
    case boundary(String?)
}

struct NailSizingEngine: Decodable {
    struct Finger: Decodable {
        let start, height, factor, min, max: Double
    }
    struct Chart: Decodable {
        let name: String
        let buffer: Double
        let widths: [String: Double]
        let sets: [String: [String]]

        func size(arc: Double) -> String? {
            guard arc > 0, arc.isFinite else { return nil }
            return widths.filter { $0.value + 1e-9 >= arc + buffer }
                .min { $0.value < $1.value }?.key
        }

        func set(for codes: [String?]) -> String? {
            guard codes.count == 5, !codes.contains(nil) else { return nil }
            return sets.first { $0.value == codes.compactMap { $0 } }?.key
        }
    }
    struct Boundary: Codable {
        let code: String?
    }
    struct Estimate: Codable {
        let flat, arc: Double
        let code: String?
        let outside: Bool
        let boundary: Boundary?
        var baselineArc: Double?
        var factor: Double?
        // Opening on the glass behind these numbers, the mean when readings were combined.
        var opening: Double?
    }
    let revision: String
    let eyeMM: Double
    let assumedIPD: Double
    let curvature: [String: Double]
    let fingers: [Finger]
    let chart: Chart

    static func load(_ data: Data) throws -> Self {
        let rules = try JSONDecoder().decode(Self.self, from: data)
        let chart = rules.chart
        guard (200...500).contains(rules.eyeMM), (40...85).contains(rules.assumedIPD), rules.fingers.count == 5,
              rules.fingers.allSatisfy({ (5...22).contains($0.start) && (0...40).contains($0.height)
                  && (1...2).contains($0.factor) && $0.min > 0 && $0.max > $0.min }),
              Arch.allCases.allSatisfy({ (0.5...1.5).contains(rules.curvature[$0.rawValue] ?? 0) }),
              (0...2).contains(chart.buffer), !chart.widths.isEmpty,
              Set(chart.widths.values).count == chart.widths.count,
              chart.widths.values.allSatisfy({ (1...50).contains($0) }),
              chart.sets.values.allSatisfy({ $0.count == 5 && $0.allSatisfy { chart.widths[$0] != nil } })
        else { throw CocoaError(.fileReadCorruptFile) }
        return rules
    }

    // A nail lies above the glass, so its image between the lines grows as the eye comes closer.
    func flattening(finger: Int, distance: Double) -> Double {
        (distance - fingers[finger].height) / distance
    }

    func estimate(screen: Double, finger: Int, arch: Arch,
                  eye: EyeReading? = nil, alpha: Double? = nil) -> Estimate? {
        guard fingers.indices.contains(finger), (5...22).contains(screen),
              let k = curvature[arch.rawValue] else { return nil }
        let f = fingers[finger]
        let distance = eye?.mm ?? eyeMM
        guard (200...500).contains(distance) else { return nil }
        let factor: Double
        if let alpha {
            guard let measured = Self.curvatureFactor(height: alpha, chord: 1) else { return nil }
            factor = measured
        } else { factor = f.factor * k }
        let flat = screen * flattening(finger: finger, distance: distance)
        let baseline = screen * (eyeMM - f.height) / eyeMM * f.factor * k
        let arc = flat * factor
        let code = chart.size(arc: arc)
        // Check the two reachable one-tick positions without rounding the estimated arc.
        let alternative = [screen - 0.1, screen + 0.1]
            .filter { (5...22).contains($0) }
            .map { Boundary(code: chart.size(arc: arc * $0 / screen)) }
            .first { $0.code != code }
        return Estimate(flat: flat, arc: arc, code: code,
                        outside: !(f.min...f.max).contains(arc), boundary: alternative,
                        baselineArc: baseline, factor: factor, opening: screen)
    }

    // Circular cross-section model. The flat limit avoids division by zero.
    static func curvatureFactor(height: Double, chord: Double) -> Double? {
        guard chord.isFinite, height.isFinite, chord > 0, height >= 0, height <= chord/2 else { return nil }
        let t = 2 * (height/chord)
        return t < 1e-8 ? 1 : (1 + t*t) * atan(t) / t
    }

    // Height over width of the arc a hand-picked curve stands for. Drawings use it, so the shape a
    // person compares with their own nail is the shape behind the number.
    func rise(_ arch: Arch, finger: Int) -> Double {
        let wanted = fingers[finger].factor * (curvature[arch.rawValue] ?? 1)
        var low = 0.0, high = 0.5
        for _ in 0..<40 {
            let middle = (low + high) / 2
            if (Self.curvatureFactor(height: middle, chord: 1) ?? 1) < wanted { low = middle } else { high = middle }
        }
        return (low + high) / 2
    }

    /// How strongly a photographed nail arches next to the usual nail of that finger. The middle drawing is one.
    func level(alpha: Double, finger: Int) -> Double? {
        guard fingers.indices.contains(finger),
              let measured = Self.curvatureFactor(height: alpha, chord: 1) else { return nil }
        return measured / fingers[finger].factor
    }

    /// The drawing closest to a level.
    func nearest(_ level: Double) -> Arch {
        func gap(_ arch: Arch) -> Double { abs((curvature[arch.rawValue] ?? 1) - level) }
        return Arch.allCases.min { gap($0) < gap($1) } ?? .normal
    }

    /// Further outside the three drawings than they lie apart. The marks deserve a second look.
    func unusual(_ level: Double) -> Bool {
        let known = Arch.allCases.compactMap { curvature[$0.rawValue] }
        guard let low = known.min(), let high = known.max(), high > low else { return false }
        let step = (high - low) / 2
        return level < low - step || level > high + step
    }

    /// A photographed curve that deserves a second look: far outside the three drawings, or less than
    /// half as high as the flattest drawing for that finger. The second rule reaches the thumb, whose
    /// flattest possible nail still lies within one step of the drawings.
    func unusual(alpha: Double, finger: Int) -> Bool {
        guard let level = level(alpha: alpha, finger: finger) else { return false }
        return unusual(level) || alpha < rise(.flat, finger: finger)/2
    }

    // Sizes that do not fit the rest of the same person's hands.
    static func doubts(_ values: [Int: Double]) -> [Int: [SizingIssue]] {
        var found = [Int: [SizingIssue]]()
        func add(_ issue: SizingIssue, _ targets: Int...) { for t in targets { found[t, default: []].append(issue) } }
        for i in 0..<5 {
            if let l = values[i], let r = values[i+5], abs(l-r) > 2 { add(.hands(abs(l-r)), i, i+5) }
        }
        for base in [0, 5] {
            if let thumb = values[base], let middle = values[base+2], thumb <= middle { add(.thumb, base, base+2) }
            if let ring = values[base+3], let pinky = values[base+4], pinky >= ring { add(.pinky, base+3, base+4) }
        }
        return found
    }

    static func review(_ values: [Int: Double]) -> Set<Int> { Set(doubts(values).keys) }
}
