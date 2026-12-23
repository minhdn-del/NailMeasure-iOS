import Foundation

// Ten nails of one person vary together. A wide thumb predicts a wide middle finger, and the
// same finger on the other hand is closer still. Every confirmed finger conditions the rest.
// The result only says where to open the caliper. It never replaces an alignment by eye.
struct PersonalFit {
    struct Sample: Codable, Equatable {
        let target: Int
        let width: Double
        // Confirmed centre minus the centre of the touch, in mm.
        var offset: Double?
        // Remembered from an earlier session of the same person.
        var carried: Bool?
    }
    struct Guess: Equatable {
        let width: Double
        // One standard deviation of the opening the person is expected to confirm.
        let spread: Double
        let learned: Int
    }
    struct Profile: Codable {
        let display: PhysicalDisplay
        let revision: String
        let samples: [Sample]

        static func restore(_ data: Data, display: PhysicalDisplay, engine: NailSizingEngine) -> [Sample] {
            guard let p = try? JSONDecoder().decode(Self.self, from: data),
                  p.display == display, p.revision == engine.revision,
                  p.samples.count <= 10, Set(p.samples.map(\.target)).count == p.samples.count,
                  p.samples.allSatisfy({ PersonalFit.accepts($0) }) else { return [] }
            return p.samples.map { Sample(target: $0.target, width: $0.width, offset: nil, carried: true) }
        }
    }

    // Spread of a nail around the starting width, as a fraction of that width, and how it
    // splits between the person, the finger on either hand, and the single nail.
    // Jung 2015 gives about 1 mm per finger within one sex and 1.2 to 1.45 mm for both.
    // Finger breadths in Greiner 1991 correlate 0.55 to 0.68 between fingers. Nails of the
    // two hands differ by about 0.6 mm. Replace these priors once the app has field records.
    static let relative = 0.115
    static let person = 0.66, kind = 0.22, nail = 0.12
    // How closely a careful person repeats an alignment on glass, in mm.
    static let sighting = 0.3
    static let carriedNoise = 0.4

    let samples: [Sample]

    static func accepts(_ sample: Sample) -> Bool {
        (0..<10).contains(sample.target) && (5...22).contains(sample.width)
            && (sample.offset.map { abs($0) <= 16 } ?? true)
    }

    private static func share(_ a: Int, _ b: Int, same: Bool) -> Double {
        let part = person + (a % 5 == b % 5 ? kind : 0) + (same ? nail : 0)
        return relative * relative * part
    }

    // Posterior of one nail given the others, as a fraction of its starting width.
    private func posterior(target: Int, engine: NailSizingEngine) -> (mean: Double, variance: Double, count: Int)? {
        guard (0..<10).contains(target), engine.fingers.count == 5 else { return nil }
        // A finger measured again in this session must not vouch for itself.
        let seen = samples.filter { Self.accepts($0) && ($0.target != target || $0.carried == true) }
        let prior = Self.share(target, target, same: true)
        guard !seen.isEmpty else { return (0, prior, 0) }
        let n = seen.count
        var k = [[Double]](repeating: [Double](repeating: 0, count: n), count: n)
        var cross = [Double](repeating: 0, count: n), y = cross
        for (i, a) in seen.enumerated() {
            let base = engine.fingers[a.target % 5].start
            y[i] = a.width / base - 1
            cross[i] = Self.share(target, a.target, same: a.target == target)
            for (j, b) in seen.enumerated() {
                k[i][j] = Self.share(a.target, b.target, same: a.target == b.target)
            }
            let noise = (a.carried == true ? Self.carriedNoise : Self.sighting) / base
            k[i][i] += noise * noise
        }
        guard let weights = Self.solve(k, cross) else { return nil }
        var mean = 0.0, explained = 0.0
        for i in 0..<n {
            mean += weights[i] * y[i]
            explained += weights[i] * cross[i]
        }
        return (mean, max(0, prior - explained), n)
    }

    func guess(target: Int, engine: NailSizingEngine) -> Guess? {
        guard let p = posterior(target: target, engine: engine) else { return nil }
        let base = engine.fingers[target % 5].start
        let width = min(22, max(5, (base * (1 + p.mean) * 10).rounded() / 10))
        return Guess(width: width, spread: hypot(p.variance.squareRoot() * base, Self.sighting), learned: p.count)
    }

    // How many standard deviations a confirmed opening sits from the person's other nails.
    func surprise(target: Int, width: Double, engine: NailSizingEngine) -> Double? {
        guard (5...22).contains(width), let p = posterior(target: target, engine: engine),
              p.count >= 2 else { return nil }
        let base = engine.fingers[target % 5].start
        let sigma = hypot(p.variance.squareRoot() * base, Self.sighting)
        return abs(width - base * (1 + p.mean)) / sigma
    }

    // People sight from slightly off the vertical, so every finger tends to need the same nudge.
    func offset() -> Double {
        let values = samples.filter { $0.carried != true }.compactMap(\.offset).sorted()
        guard values.count >= 2, let low = values.first, let high = values.last, high - low <= 1.2 else { return 0 }
        let median = values.count % 2 == 1 ? values[values.count / 2]
            : (values[values.count / 2 - 1] + values[values.count / 2]) / 2
        return min(2, max(-2, (median * 20).rounded() / 20))
    }

    // Symmetric positive definite systems of at most twenty rows.
    static func solve(_ matrix: [[Double]], _ right: [Double]) -> [Double]? {
        let n = right.count
        guard matrix.count == n, matrix.allSatisfy({ $0.count == n }) else { return nil }
        var a = matrix, b = right
        for column in 0..<n {
            var pivot = column
            for row in column+1..<n where abs(a[row][column]) > abs(a[pivot][column]) { pivot = row }
            guard abs(a[pivot][column]) > 1e-12 else { return nil }
            a.swapAt(column, pivot)
            b.swapAt(column, pivot)
            for row in column+1..<n {
                let factor = a[row][column] / a[column][column]
                guard factor != 0 else { continue }
                for i in column..<n { a[row][i] -= factor * a[column][i] }
                b[row] -= factor * b[column]
            }
        }
        var x = [Double](repeating: 0, count: n)
        for row in stride(from: n-1, through: 0, by: -1) {
            var sum = b[row]
            for i in row+1..<n { sum -= a[row][i] * x[i] }
            x[row] = sum / a[row][row]
        }
        return x.allSatisfy(\.isFinite) ? x : nil
    }
}

// Ties the caliper to the resting fingertip. Small wander is ignored so the two lines stay
// still while the person sights along them. A real slide or a new placement moves both lines.
struct ContactFollower {
    static let wander = 0.5, settle = 0.3

    private(set) var anchor: Double?
    private var sliding = false
    private var last = 0.0

    // Returns how far the centre of the caliper has to move, in mm.
    mutating func place(_ mm: Double, at time: TimeInterval) -> Double {
        defer { anchor = mm; last = time; sliding = false }
        return anchor.map { mm - $0 } ?? 0
    }

    mutating func move(_ mm: Double, at time: TimeInterval) -> Double {
        guard let from = anchor else { return 0 }
        if sliding && time - last > Self.settle { sliding = false }
        guard sliding || abs(mm - from) > Self.wander else { return 0 }
        sliding = true
        last = time
        anchor = mm
        return mm - from
    }

    mutating func lift() { sliding = false }
    mutating func reset() { self = Self() }
}
