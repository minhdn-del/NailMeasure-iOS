import Foundation

// A scan asks three things of a person, in this order: reach the distance,
// bring the nail into the frame, hold still. Every camera frame names the one
// reason it was or was not usable, and shown raw those reasons change several
// times a second. The coach turns them into one step and one cue, and lets
// either change only when the evidence has lasted. It also sets the pace:
// the scanner reads the nail only on the last step, a moment after it opens,
// so each stage happens in front of the person and none behind their back.
// What counts as a sample, and how samples agree, is not its business.

enum CoachStep: Int, CaseIterable, Comparable {
    case distance, aim, hold
    static func < (a: CoachStep, b: CoachStep) -> Bool { a.rawValue < b.rawValue }
    var next: CoachStep? { CoachStep(rawValue:rawValue+1) }

    // What a step shows before a frame has said anything about it.
    var opening: CoachCue {
        switch self {
        case .distance: return .raise
        case .aim: return .find
        case .hold: return .steady
        }
    }
    // The share of the picture's width on show. Wide to find the hand, closer at each step.
    var field: Double {
        switch self {
        case .distance: return 0.40
        case .aim: return 0.30
        case .hold: return NailScan.previewFraction
        }
    }
    var name: String {
        switch self {
        case .distance: return "Khoảng cách"
        case .aim: return "Căn móng"
        // The card says how: hold still. The rail says what is happening.
        case .hold: return "Đo"
        }
    }
    // Said in place of the instruction once the step has what it asked for.
    var passed: String {
        switch self {
        case .distance: return "Đúng khoảng cách"
        case .aim: return "Đã thấy móng"
        case .hold: return "Xong"
        }
    }
}

enum CoachCue: Hashable, CaseIterable {
    case raise, farther, closer
    case find, left, right, up, down, oneNail, otherHand, otherFinger, pointUp
    case steady, shaky, glare, dark, blurry, tilted, apart, noDepth
    case stuck, reopen

    var direction: Bool {
        switch self {
        case .left, .right, .up, .down: return true
        default: return false
        }
    }
    // Something in the way, as opposed to the step's own instruction.
    var trouble: Bool {
        switch self {
        case .shaky, .glare, .dark, .blurry, .tilted, .apart, .noDepth, .stuck, .reopen: return true
        default: return false
        }
    }
    // One thing to do, in a handful of words. `digit` is the finger asked for, as in "ngón trỏ trái".
    func title(hand: Int, digit: String) -> String {
        switch self {
        case .raise: return "Đưa máy cách tay \(NailScan.suggested) cm"
        case .farther: return "Nâng máy ra xa tay"
        case .closer: return "Hạ máy lại gần tay"
        case .find: return "Đưa móng vào giữa khung"
        case .left: return "Dịch máy sang trái"
        case .right: return "Dịch máy sang phải"
        case .up: return "Dịch máy về đầu ngón"
        case .down: return "Dịch máy về cổ tay"
        case .oneNail: return "Chỉ để một móng trong khung"
        case .otherHand: return hand == 0 ? "Đổi sang tay trái" : "Đổi sang tay phải"
        case .otherFinger: return "Đổi sang \(digit)"
        case .pointUp: return "Xoay đầu ngón lên trên"
        case .steady: return "Giữ yên"
        case .shaky: return "Giữ yên thêm chút nữa"
        case .glare: return "Móng đang bị lóa"
        case .dark: return "Chỗ này thiếu sáng"
        case .blurry: return "Ảnh chưa nét"
        case .tilted: return "Máy đang nghiêng"
        case .apart: return "Tách ngón bên cạnh ra"
        case .noDepth: return "Chưa đo được tới móng"
        case .stuck: return "Máy xử lý chưa kịp"
        case .reopen: return "Camera chưa sẵn sàng"
        }
    }
    // How to clear what is in the way. Empty when the title already says it.
    var tip: String {
        switch self {
        case .shaky: return "Tựa khuỷu tay lên bàn"
        case .glare: return "Xoay tay tránh đèn chiếu thẳng"
        case .dark: return "Ra gần cửa sổ hoặc bật thêm đèn"
        case .blurry: return "Giữ máy yên một nhịp"
        case .tilted: return "Nhìn thẳng từ trên xuống móng"
        case .apart: return "Để lộ cả hai mép móng"
        case .noDepth: return "Tránh đèn chiếu thẳng vào móng"
        case .stuck: return "Bấm Chụp tay để tự đặt mốc"
        case .reopen: return "Bấm Mở lại camera"
        default: return ""
        }
    }
}

extension ScanHint {
    // The step a frame with this reason belongs to and what to show for it.
    // Poor light, blur and a struggling camera can stop the search as well as
    // the reading, so those name no step and stay on the one in hand.
    var coaching: (step: CoachStep?, cue: CoachCue) {
        switch self {
        case .closer: return (.distance,.closer)
        case .farther: return (.distance,.farther)
        case .seek, .centerNail: return (.aim,.find)
        case .moveLeft: return (.aim,.left)
        case .moveRight: return (.aim,.right)
        case .moveUp: return (.aim,.up)
        case .moveDown: return (.aim,.down)
        case .showHand: return (.aim,.oneNail)
        case .wrongHand: return (.aim,.otherHand)
        case .wrongFinger: return (.aim,.otherFinger)
        case .upright: return (.aim,.pointUp)
        case .still: return (.hold,.steady)
        case .unstable: return (.hold,.shaky)
        case .flat: return (.hold,.tilted)
        case .uneven, .outline: return (.hold,.apart)
        case .depth, .sparse: return (.hold,.noDepth)
        case .glare: return (nil,.glare)
        case .light: return (nil,.dark)
        case .focus: return (nil,.blurry)
        case .slow, .model: return (nil,.stuck)
        case .calibration: return (nil,.reopen)
        }
    }
}

struct ScanCoach: Equatable {
    private(set) var step = CoachStep.distance
    private(set) var cue = CoachCue.raise
    // The step has what it asked for and shows its tick before the next one opens.
    private(set) var cleared = false

    // Seconds. Forward is quick and back is slow, so one bad frame cannot undo a step.
    // A step stays long enough to be seen even when everything is already in place.
    static let dwell = 0.7, forward = 0.3, tick = 0.45, back = 0.9
    // With no distance reading the first step waits this long, then lets the search begin.
    static let patience = 4.0
    // After the last step opens, the hand gets this long to come to rest before a frame counts.
    static let settle = 0.35

    private var entered: Double?
    private var shown = 0.0
    private var clearedAt = 0.0
    private var ahead: Double?
    private var behind: Double?
    private var blind: Double?
    private var candidate: CoachCue?
    private var candidateSince = 0.0
    private var differing: Double?

    init() {}

    // A fixed picture of one moment, for previews and screen checks.
    init(step: CoachStep, cue: CoachCue, cleared: Bool = false) {
        self.step = step
        self.cue = cue
        self.cleared = cleared
    }

    // The nail is read on the last step only, once the hand has had a moment to stop.
    func reading(at time: Double) -> Bool {
        step == .hold && time-(entered ?? time) >= Self.settle
    }

    // `time` must not run backwards. The caller's own clock, not the frame's.
    mutating func update(_ hint: ScanHint, cm: Int?, at time: Double) {
        guard time.isFinite else { return }
        if entered == nil {
            entered = time
            shown = time
        }
        var reading = hint.coaching
        if cm != nil {
            blind = nil
        } else if step == .distance && hint == .seek {
            // Nothing in view and no distance: most likely the phone is not over the hand yet.
            let since = blind ?? time
            blind = since
            if time-since < Self.patience { reading = (.distance,.raise) }
        }
        // A reading that names no step still proves the distance once there is one.
        let wanted = reading.step ?? (step == .distance && cm != nil ? .aim : step)
        if wanted > step {
            behind = nil
            let since = ahead ?? time
            ahead = since
            if !cleared && time-since >= Self.forward {
                cleared = true
                clearedAt = time
            }
            if cleared, time-clearedAt >= Self.tick, time-(entered ?? time) >= Self.dwell, let next = step.next {
                // A step opens on its own instruction. Trouble is named only once it has lasted.
                enter(next,cue:wanted == next && !reading.cue.trouble ? reading.cue : next.opening,at:time)
            }
        } else if wanted < step {
            ahead = nil
            cleared = false
            let since = behind ?? time
            behind = since
            if time-since >= Self.back { enter(wanted,cue:reading.cue,at:time) }
        } else {
            ahead = nil
            behind = nil
            cleared = false
            adopt(reading.cue,at:time)
        }
    }

    private mutating func adopt(_ raw: CoachCue, at time: Double) {
        guard raw != cue else {
            candidate = nil
            differing = nil
            return
        }
        if candidate != raw {
            candidate = raw
            candidateSince = time
        }
        let apart = differing ?? time
        differing = apart
        // An arrow must not point the wrong way. Trouble has to last before it replaces
        // the instruction, and then stays long enough to be read.
        let need: (evidence: Double, shown: Double)
        if raw.direction && cue.direction { need = (0.25,0.25) }
        else if raw.trouble && !cue.trouble { need = (0.9,0.6) }
        else if cue.trouble { need = (0.35,1.2) }
        else { need = (0.4,1.0) }
        // Frames that keep disagreeing with the card, each for a different reason, still count.
        guard time-shown >= need.shown,
              time-candidateSince >= need.evidence || time-apart >= 1.5 else { return }
        show(raw,at:time)
    }

    private mutating func show(_ next: CoachCue, at time: Double) {
        cue = next
        shown = time
        candidate = nil
        differing = nil
    }

    private mutating func enter(_ next: CoachStep, cue first: CoachCue, at time: Double) {
        step = next
        entered = time
        cleared = false
        ahead = nil
        behind = nil
        show(first,at:time)
    }
}
