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
    // Nil when the patch is too small or noisy to fit. Not a reason to discard
    // a sample whose scale is sound.
    let tilt: NailTilt?
    var verified = true
    var marks: Marks?
    // How far the surface around the finger lies behind the nail, in mm.
    var relief: Double?
}

enum ScanSignal {
    case issue(ScanHint)
    case sample(NailSample)
}

enum ScanHint: Hashable {
    case moveLeft, moveRight, moveUp, moveDown
    case seek, centerNail, upright, showHand, wrongHand, wrongFinger, closer, farther, focus, light, glare
    case still, depth, flat, slow, model, calibration, sparse, uneven, unstable, outline

    // A different subject, range or a stalled stream voids earlier samples.
    // Every other reason is the passing failure of one frame.
    var interrupts: Bool {
        switch self {
        case .moveLeft, .moveRight, .moveUp, .moveDown, .upright, .showHand, .wrongHand, .wrongFinger,
             .closer, .farther, .slow, .model, .calibration: return true
        default: return false
        }
    }
}

// How one scan attempt went, for the on-device report. Counts only: no
// images, depth maps or identifiers are kept.
struct ScanTally: Equatable {
    private(set) var frames = 0
    private(set) var accepted = 0
    private(set) var issues = [ScanHint:Int]()
    private(set) var best = 0
    private(set) var tilted = 0
    private(set) var nearby = 0
    private(set) var steepest = 0.0
    private(set) var widest = 0.0
    private(set) var nearest = Double.infinity
    private(set) var farthest = 0.0
    // LiDAR has few true returns on one finger. A background that reads level
    // with the nail means the finger was not resolved from it.
    private(set) var relief: ClosedRange<Double>?

    mutating func note(_ reason: ScanHint) {
        frames += 1
        issues[reason,default:0] += 1
    }
    mutating func note(_ sample: NailSample, agreeing: Int) {
        frames += 1
        accepted += 1
        best = max(best,agreeing)
        if let tilt = sample.tilt {
            tilted += 1
            steepest = max(steepest,abs(tilt.pitch),abs(tilt.roll))
        }
        if sample.reading.source == .nearby { nearby += 1 }
        widest = max(widest,sample.reading.spread)
        nearest = min(nearest,sample.reading.distance)
        farthest = max(farthest,sample.reading.distance)
        if let behind = sample.relief, behind.isFinite {
            relief = min(relief?.lowerBound ?? behind,behind)...max(relief?.upperBound ?? behind,behind)
        }
    }
    // Most frequent first. Equal counts keep a fixed order between runs.
    var leading: [(reason: ScanHint, count: Int)] {
        issues.map { (reason:$0.key,count:$0.value) }.sorted {
            $0.count != $1.count ? $0.count > $1.count : String(describing:$0.reason) < String(describing:$1.reason)
        }
    }
}

// The displayed dimensions are frontal projections. Fresh samples of the same
// nail must agree with each other; one failed frame does not discard the
// others. Never infer roll, curvature or size from elapsed time.
struct NailScan {
    let target: NailTarget
    static let required = 4
    static let previewFraction = 0.24
    // Accepted samples stay comparable for this long.
    static let memory = 2.4
    // Closer than this the wide camera may not focus and LiDAR loses returns.
    static let centimeters = 22...42
    static let suggested = 30
    // Adult plate widths by digit (Jung et al. 2015), mean of both sexes with
    // about 3.5 SD either way. Outside it the ends are more likely misplaced.
    static let typical: [ClosedRange<Double>] = [9.5...19,7.5...16,8...16,7...15.5,5...13.5]
    static let range = Double(centimeters.lowerBound*10)...Double(centimeters.upperBound*10)
    private(set) var hint = ScanHint.seek
    private(set) var result: Reading?
    private(set) var marks: Marks?
    private(set) var tally = ScanTally()
    private var recent = [(time: Double, sample: NailSample)]()
    private var agreed = [NailSample]()
    private var lastSeen: Double?
    // Enough agreeing samples that are still outvoted show as one short.
    var count: Int { result != nil ? Self.required : min(agreed.count,Self.required-(settled ? 0 : 1)) }
    // A selected finger is not a detected identity. Close-ups without enough
    // hand context must be confirmed even if only one frame was uncertain.
    var needsConfirmation: Bool { result != nil && (unusual || agreed.contains { !$0.verified }) }
    var unusual: Bool { result.map { !Self.typical[target.finger].contains($0.width) } ?? false }
    // The pose seen from above. Width is unaffected by a fingertip that dips.
    var slope: Double? {
        let known = agreed.compactMap { $0.tilt.map { abs($0.pitch) } }
        return known.isEmpty ? nil : median(known)
    }

    init(target: NailTarget) { self.target = target }

    private func median(_ numbers: [Double]) -> Double {
        let s = numbers.sorted()
        return (s[(s.count-1)/2]+s[s.count/2])/2
    }

    // Two modes of equal weight (an edge flipping between the nail and the
    // finger outline) must not let either one win.
    private var settled: Bool { agreed.count*3 >= recent.count*2 }

    private mutating func drop(_ reason: ScanHint) {
        tally.note(reason)
        if reason.interrupts {
            recent.removeAll(keepingCapacity:true)
            agreed.removeAll(keepingCapacity:true)
        }
        marks = nil
        hint = reason
    }

    mutating func ingest(_ signal: ScanSignal, at time: Double) {
        guard result == nil, time.isFinite else { return }
        if let previous = lastSeen {
            guard time-previous >= 0.075 else { return }
            if time-previous > 0.75 {
                recent.removeAll(keepingCapacity:true)
                agreed.removeAll(keepingCapacity:true)
            }
        }
        lastSeen = time
        recent.removeAll { time-$0.time > Self.memory }
        switch signal {
        case .issue(let reason):
            drop(reason)
            if !reason.interrupts { regroup() }
        case .sample(let sample): accept(sample,at:time)
        }
    }

    private func agree(_ a: NailSample, _ b: NailSample) -> Bool {
        abs(a.reading.width-b.reading.width) <= 0.30 &&
        abs(a.reading.length-b.reading.length) <= 0.45 &&
        abs(a.reading.distance-b.reading.distance) <= 8 &&
        (a.center-b.center).length <= 0.024
    }

    // The largest set of recent samples around one of them. Ties go to the
    // newest. Returns whether the latest sample belongs to that set.
    @discardableResult
    private mutating func regroup() -> Bool {
        var best = [Int]()
        for pivot in recent.indices {
            let group = recent.indices.filter { agree(recent[pivot].sample,recent[$0].sample) }
            if group.count >= best.count { best = group }
        }
        agreed = best.map { recent[$0].sample }
        return best.last == recent.count-1
    }

    private mutating func accept(_ sample: NailSample, at time: Double) {
        guard sample.target.hand == target.hand else { drop(.wrongHand); return }
        guard sample.target.finger == target.finger else { drop(.wrongFinger); return }
        let r = sample.reading
        guard r.distance.isFinite, r.samples >= 6, (0...6).contains(r.spread),
              (3...30).contains(r.width), (2...45).contains(r.length), sample.center.inside,
              sample.tilt.map({ $0.pitch.isFinite && $0.roll.isFinite }) ?? true else { drop(.depth); regroup(); return }
        guard r.distance >= Self.range.lowerBound else { drop(.farther); return }
        guard r.distance <= Self.range.upperBound else { drop(.closer); return }
        // Roll shortens the width, so it stays strict. A fingertip resting on a
        // desk dips by 15-25 degrees, which only shortens the projected length.
        if let tilt = sample.tilt {
            guard abs(tilt.roll) <= 0.20, abs(tilt.pitch) <= 0.50 else { drop(.flat); regroup(); return }
        }
        recent.append((time:time,sample:sample))
        let follows = regroup()
        marks = sample.marks
        hint = follows && settled ? .still : .unstable
        tally.note(sample,agreeing:agreed.count)
        guard agreed.count >= Self.required, settled else { return }
        let values = agreed.map(\.reading)
        result = Reading(width:median(values.map(\.width)),length:median(values.map(\.length)),
                         distance:median(values.map(\.distance)),spread:values.map(\.spread).max() ?? 0,
                         samples:values.map(\.samples).min() ?? 0,filtered:values.contains { $0.filtered },
                         source:values.map(\.source).max { $0.rank < $1.rank } ?? .center)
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
