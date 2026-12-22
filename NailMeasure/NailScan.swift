import Foundation

struct NailTarget: Hashable, Identifiable {
    let hand, finger: Int
    var id: Int { hand*5+finger }

    // Use the unzoomed image to point the rear camera towards the requested
    // fingertip. A different finger at the center must not reuse any samples.
    func alignment(hand observed: Int, axes: [FingerAxis], window: NailWindow) -> ScanHint? {
        guard observed == hand else { return .wrongHand }
        func offset(_ axis: FingerAxis) -> Point {
            window.local(axis.tip*0.7 + axis.joint*0.3) - Point(0.5,0.5)
        }
        guard let wanted = axes.first(where: { $0.finger == finger }) else {
            return axes.contains { offset($0).length < 0.2 } ? .wrongFinger : .showHand
        }
        let d = offset(wanted)
        if axes.contains(where: { $0.finger != finger && offset($0).length < min(d.length,0.2) }) {
            return .wrongFinger
        }
        if d.length >= 0.36 {
            if abs(d.x) > abs(d.y) { return d.x < 0 ? .moveLeft : .moveRight }
            return d.y < 0 ? .moveUp : .moveDown
        }
        let direction = window.local(wanted.joint)-window.local(wanted.tip)
        guard direction.y > direction.length*0.6 else { return .upright }
        return nil
    }

    static func handSide(index: Point, little: Point, wrist: Point) -> Int? {
        let across = index-little
        let down = wrist-(index+little)*0.5
        let cross = across.x*down.y-across.y*down.x
        guard across.length > 0.045, down.length > 0.04,
              abs(cross) > 0.38*across.length*down.length else { return nil }
        return cross > 0 ? 0 : 1
    }

    static let all = (0..<10).map { NailTarget(hand:$0/5,finger:$0%5) }
}

// Normalized upright square. Only this crop goes to the nail model. The full
// frame goes to hand pose and calibration. Neither uses display coordinates.
struct NailWindow {
    let aspect, fraction: Double

    // Keep the model's field of view approximately constant as the phone moves.
    // These values describe the surrounding crop, never a nail dimension.
    static func square(width: Int, height: Int, lens: Calibration, cm: Int?, finger: Int) -> NailWindow {
        let aspect = Double(width) / Double(height)
        let span = (lens.ray(Point(0.55,0.5))-lens.ray(Point(0.45,0.5))).length
        var fraction = 0.20
        if let cm, (16...46).contains(cm), span.isFinite, span > 0 {
            let fieldMM = span * 10 * Double(cm * 10)
            let contextMM = finger == 0 ? 44.0 : (finger == 4 ? 30.0 : 36.0)
            fraction = min(0.30,max(0.09,contextMM / fieldMM))
        }
        let pixels = (Double(width) * fraction / 2).rounded() * 2
        return NailWindow(aspect:aspect,fraction:pixels / Double(width))
    }

    func global(_ local: Point) -> Point {
        Point(0.5 + (local.x-0.5)*fraction, 0.5 + (local.y-0.5)*fraction*aspect)
    }
    func local(_ global: Point) -> Point {
        Point(0.5 + (global.x-0.5)/fraction, 0.5 + (global.y-0.5)/(fraction*aspect))
    }
    func global(_ marks: Marks) -> Marks {
        Marks(left:global(marks.left),right:global(marks.right),tip:global(marks.tip),base:global(marks.base))
    }
}

struct NailSample {
    let target: NailTarget
    let reading: Reading
    let center: Point
    let tilt: NailTilt
    var windowFraction = 0.20
}

enum ScanSignal {
    case issue(ScanHint)
    case sample(NailSample)
}

enum ScanHint: Equatable {
    case moveLeft, moveRight, moveUp, moveDown
    case seek, centerNail, upright, showHand, wrongHand, wrongFinger, closer, farther, focus, light, glare
    case still, depth, flat, rollLeft, rollRight, ease, slow, model
}

struct AngleCoverage: Equatable {
    var front = 0.0, left = 0.0, right = 0.0
    var total: Double { (front+left+right)/3 }
}

// A new scan is created per digit. No wall-clock based completion, mixing of
// angled widths or extrapolation of a curved width from a projected chord.
struct NailScan {
    let target: NailTarget
    private(set) var hint = ScanHint.seek
    private(set) var result: Reading?
    private var front = [NailSample]()
    private var left = [Double]()
    private var right = [Double]()
    private var lastSeen: Double?
    private var lastAccepted: Double?
    private var previous: NailSample?
    private let frontCount = 4
    private let sideCount = 3

    init(target: NailTarget) { self.target = target }

    var coverage: AngleCoverage {
        AngleCoverage(front:Double(front.count)/Double(frontCount),
                      left:Double(left.count)/Double(sideCount),
                      right:Double(right.count)/Double(sideCount))
    }

    // Lock zoom after the front measurements and leave room to turn the finger.
    var previewFraction: Double {
        guard front.count == frontCount else { return 0.28 }
        return min(0.28,max(0.12,median(front.map(\.windowFraction))*1.13))
    }

    private func median(_ values: [Double]) -> Double {
        let s = values.sorted()
        return (s[(s.count-1)/2]+s[s.count/2])/2
    }

    private func consensus() -> Reading {
        let values = front.map(\.reading)
        return Reading(width:median(values.map(\.width)),length:median(values.map(\.length)),
                       distance:median(values.map(\.distance)),spread:values.map(\.spread).max() ?? 0,
                       samples:values.map(\.samples).min() ?? 0,filtered:values.contains { $0.filtered })
    }

    private mutating func discard() {
        front.removeAll()
        left.removeAll()
        right.removeAll()
        previous = nil
        lastAccepted = nil
    }

    private mutating func reject(_ reason: ScanHint) {
        if reason == .wrongHand || reason == .wrongFinger { discard() }
        if front.count < frontCount { front.removeAll() }
        if left.count < sideCount { left.removeAll() }
        if right.count < sideCount { right.removeAll() }
        hint = reason
    }

    mutating func ingest(_ signal: ScanSignal, at time: Double) {
        guard result == nil, time.isFinite else { return }
        if let lastSeen, time-lastSeen < 0.075 { return }
        lastSeen = time
        if let lastAccepted, time-lastAccepted > 1.8 { discard() }
        switch signal {
        case .issue(let reason):
            reject(reason)
        case .sample(let sample):
            accept(sample, at:time)
        }
    }

    private mutating func accept(_ sample: NailSample, at time: Double) {
        guard sample.target.hand == target.hand else { reject(.wrongHand); return }
        guard sample.target.finger == target.finger else { reject(.wrongFinger); return }
        let r = sample.reading, tilt = sample.tilt
        guard r.distance.isFinite, r.samples >= 6, (0...6).contains(r.spread),
              (3...30).contains(r.width), (2...45).contains(r.length),
              tilt.pitch.isFinite, tilt.roll.isFinite, sample.center.inside else { reject(.depth); return }
        guard r.distance >= 190 else { reject(.farther); return }
        guard r.distance <= 380 else { reject(.closer); return }
        guard abs(tilt.pitch) <= 0.24 else { reject(.flat); return }
        let roll = tilt.roll
        guard abs(roll) <= 0.65 else { reject(.ease); return }
        if let previous, let lastAccepted, time-lastAccepted < 0.35 {
            let delta = (sample.center-previous.center).length
            if delta > 0.035 || abs(r.distance-previous.reading.distance) > 17 {
                self.previous = nil
                reject(.slow)
                return
            }
        }

        if front.count < frontCount {
            guard abs(roll) <= 0.13, abs(tilt.pitch) <= 0.16 else { reject(.flat); return }
            if front.contains(where: { first in
                abs(first.reading.width-r.width) > 0.45 ||
                abs(first.reading.length-r.length) > 0.60 ||
                abs(first.reading.distance-r.distance) > 9 ||
                (first.center-sample.center).length > 0.016
            }) { front.removeAll() }
            front.append(sample)
            lastAccepted = time
            previous = sample
            hint = front.count == frontCount ? .rollLeft : .still
            return
        }

        let base = consensus()
        let relative = roll - median(front.map { $0.tilt.roll })
        // Compatibility bounds allow foreshortening. Never use these oblique
        // projections as the reported width or length.
        guard (0.74...1.09).contains(r.width/base.width),
              abs(r.length-base.length) <= max(1.1,base.length*0.15),
              abs(r.distance-base.distance) <= 38 else {
            discard()
            reject(.flat)
            return
        }
        lastAccepted = time
        previous = sample
        let toLeft = roll <= -0.15 && relative <= -0.22
        let toRight = roll >= 0.15 && relative >= 0.22
        if !toLeft && left.count < sideCount { left.removeAll() }
        if !toRight && right.count < sideCount { right.removeAll() }
        if toLeft && left.count < sideCount {
            if left.contains(where:{abs($0-roll) > 0.21}) { left.removeAll() }
            left.append(roll)
        }
        if toRight && right.count < sideCount {
            if right.contains(where:{abs($0-roll) > 0.21}) { right.removeAll() }
            right.append(roll)
        }
        if left.count == sideCount && right.count == sideCount {
            result = base
        } else if (toLeft && left.count < sideCount) || (toRight && right.count < sideCount) {
            hint = .still
        } else {
            hint = left.count < sideCount ? .rollLeft : .rollRight
        }
    }
}

// A route advances automatically only after the history write succeeds. UUIDs
// refer to this session's entries so that previous measurements never fill gaps.
struct ScanRoute {
    let targets: [NailTarget]
    private(set) var remaining: [NailTarget]
    private(set) var completed = [NailTarget:UUID]()
    private(set) var saved: UUID?
    var current: NailTarget? { remaining.first }
    var next: NailTarget? { remaining.dropFirst().first }

    init(single: NailTarget?) {
        targets = single.map { [$0] } ?? NailTarget.all
        remaining = targets
    }
    mutating func confirm(_ id: UUID, for target: NailTarget) {
        guard current == target, saved == nil else { return }
        saved = id
        completed[target] = id
    }
    mutating func advance(after id: UUID) {
        guard saved == id else { return }
        saved = nil
        remaining.removeFirst()
    }
    mutating func skip() {
        guard saved == nil, !remaining.isEmpty else { return }
        remaining.removeFirst()
    }
    mutating func revisit(_ target: NailTarget) {
        guard targets.contains(target), current == nil else { return }
        remaining = [target]
    }
}
