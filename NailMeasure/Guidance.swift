import Foundation

struct GuideTarget {
    let finger: Int
    let center: Point
    let width, height: Double
}

enum ShotStep: Int, CaseIterable, Identifiable {
    case leftFour, leftThumb, rightFour, rightThumb
    var id: Int { rawValue }
    var hand: Int { rawValue / 2 }
    var thumb: Bool { rawValue % 2 == 1 }
    var next: ShotStep? { ShotStep(rawValue: rawValue+1) }
    var title: String {
        (thumb ? "Ngón cái " : "4 ngón tay ") + (hand == 0 ? "trái" : "phải")
    }
    var hint: String { thumb ? "Xoay mặt móng cái lên, hướng đầu ngón lên trên." :
        "Úp tay trên bàn, tách nhẹ các ngón theo hình." }
    var fingers: [Int] { thumb ? [0] : [1,2,3,4] }
    // A preview crop only. Photos, depth and intrinsics retain their full frame.
    var zoom: Double { thumb ? 2.75 : 1.84 }
    func display(_ source: Point) -> Point {
        (source-Point(0.5,0.5))*zoom + Point(0.5,0.5)
    }
    func source(_ display: Point) -> Point {
        (display-Point(0.5,0.5))*(1/zoom) + Point(0.5,0.5)
    }
    var targets: [GuideTarget] {
        if thumb { return [GuideTarget(finger:0,center:Point(0.5,0.36),width:0.208,height:0.161)] }
        func slot(_ id: Int,_ x: Double,_ y: Double,_ width: Double) -> GuideTarget {
            GuideTarget(finger:id,center:Point(hand == 0 ? x : 1-x,y),width:width,height:width*0.86)
        }
        return [slot(4,0.183,0.386,0.100),slot(3,0.375,0.270,0.112),
                slot(2,0.569,0.221,0.118),slot(1,0.794,0.287,0.114)]
    }
}

enum Prompt: Equatable {
    case missing, partial, wrongHand, level, near, far, left, right, up, down, spread, close
    case straight, adjust, depth, hold, manual, light, glare, focus
    func text(_ step: ShotStep) -> String {
        switch self {
        case .missing: return step.thumb ? "Đặt móng cái vào ô" : "Đặt 4 ngón theo hình"
        case .partial: return "Để lộ đủ 4 đầu ngón"
        case .wrongHand: return step.hand == 0 ? "Đặt úp tay trái" : "Đặt úp tay phải"
        case .level: return "Giữ máy song song mặt bàn"
        case .near: return "Nâng máy xa tay hơn"
        case .far: return "Hạ máy gần tay hơn"
        case .left: return "Dịch máy sang trái"
        case .right: return "Dịch máy sang phải"
        case .up: return "Dịch máy về đầu ngón"
        case .down: return "Dịch máy về cổ tay"
        case .spread: return "Tách các ngón thêm một chút"
        case .close: return "Khép các ngón một chút"
        case .straight: return "Hướng đầu ngón lên trên"
        case .adjust: return "Căn ngón vào ô chưa khớp"
        case .depth: return "Đang tìm độ sâu LiDAR"
        case .hold: return "Đã khớp · Giữ yên"
        case .light: return "Thêm ánh sáng dịu"
        case .glare: return "Tránh ánh đèn phản chiếu"
        case .focus: return "Giữ yên để lấy nét"
        case .manual: return "Căn theo hình rồi bấm chụp"
        }
    }
    var symbol: String {
        switch self {
        case .left: return "arrow.left"
        case .right: return "arrow.right"
        case .up: return "arrow.up"
        case .down: return "arrow.down"
        case .near: return "arrow.up.left.and.arrow.down.right"
        case .far: return "arrow.down.right.and.arrow.up.left"
        case .level: return "level"
        case .hold: return "checkmark.circle.fill"
        case .depth: return "viewfinder"
        case .manual: return "camera"
        case .wrongHand: return "arrow.triangle.2.circlepath"
        default: return "hand.raised"
        }
    }
}

struct GuideResult {
    var prompt: Prompt = .missing
    var locations: [Int:Point] = [:]
    var matched: Set<Int> = []
    var offset = Point(0,0)

    static func assess(_ step: ShotStep, axes: [FingerAxis], cm: Int?, level: Bool,
                       available: Bool = true) -> GuideResult {
        var result = GuideResult()
        func say(_ message: Prompt) -> GuideResult {
            result.prompt = message
            return result
        }
        if !available { return say(.manual) }
        let targets = step.targets
        var upright = true
        for slot in targets {
            guard let axis = axes.first(where: { $0.finger == slot.finger }) else { continue }
            // Pose joint "tip" is at the fingertip. Aim a short distance down toward the DIP.
            let p = step.display(axis.tip*0.70 + axis.joint*0.30)
            let d = p-slot.center
            result.locations[slot.finger] = p
            result.offset = result.offset + d
            let direction = axis.joint-axis.tip
            let vertical = direction.y > 0.006 && abs(direction.x)*0.75 < direction.y*0.88
            upright = upright && vertical
            if vertical && abs(d.x) <= slot.width*0.59 && abs(d.y) <= slot.height*0.62 {
                result.matched.insert(slot.finger)
            }
        }
        if !level { return say(.level) }
        if let cm {
            if cm < 25 { return say(.near) }
            if cm > 35 { return say(.far) }
        }
        guard !result.locations.isEmpty else { return say(.missing) }
        if let i = result.locations[1], let little = result.locations[4],
           (step.hand == 0 ? i.x < little.x : i.x > little.x) {
            result.matched.removeAll()
            return say(.wrongHand)
        }
        result.offset = result.offset * (1/Double(result.locations.count))
        let d = result.offset
        let complete = result.locations.count == targets.count
        let centered = result.matched.count == targets.count
        // For the non-mirrored rear preview move the phone TOWARD the off-center subject.
        let slack = complete ? 0.038 : 0.13
        if !centered && max(abs(d.x)*0.75, abs(d.y)) > slack {
            if abs(d.x)*0.75 > abs(d.y) { return say(d.x < 0 ? .left : .right) }
            return say(d.y < 0 ? .up : .down)
        }
        guard complete else { return say(.partial) }
        if !upright { return say(.straight) }
        if !centered, let i = result.locations[1], let little = result.locations[4] {
            let span = abs(i.x-little.x)
            if span < 0.49 { return say(.spread) }
            if span > 0.73 { return say(.close) }
        }
        guard centered else { return say(.adjust) }
        return say(cm == nil ? .depth : .hold)
    }
}

// Auto capture only after consecutive, stable, fresh pose and distance observations.
struct HoldStill {
    private var start: Double?
    private var last: Double?
    private var anchor: [Int:Point] = [:]
    private var distance = 0
    private var count = 0
    private var phase: ShotStep?
    mutating func update(_ result: GuideResult, step: ShotStep, cm: Int?, time: Double) -> Double {
        guard result.prompt == .hold, let cm, result.matched == Set(step.fingers) else {
            self = HoldStill()
            return 0
        }
        let jump = result.locations.contains { id,p in (p - (anchor[id] ?? p)).length > 0.033 }
        let gap = time - (last ?? time)
        if start == nil || phase != step || jump || gap > 0.55 || gap <= 0 || abs(cm-distance) > 2 {
            start = time
            phase = step
            count = 0
            anchor = result.locations
            distance = cm
        }
        last = time
        count += 1
        return min(1, Double(count-1)/4, max(0,time-(start ?? time))/1.2)
    }
}

// A shutter may fire only on a fresh observation in the same place.
// Loss of the contour, a scale change, movement or pause cancels the hold.
struct CaptureHold {
    private var anchor: Point?
    private var span = 0.0
    private var first = 0.0
    private var last = 0.0
    private var count = 0
    mutating func update(center: Point?, width: Double, at time: Double) -> Double {
        guard let center, center.inside, width.isFinite, width > 0, time.isFinite else {
            self = CaptureHold()
            return 0
        }
        if let anchor, time > last && time-last < 0.52,
           (anchor-center).length < 0.042, abs(width/span-1) < 0.15 {
            count += 1
        } else {
            anchor = center
            span = width
            first = time
            count = 1
        }
        last = time
        return min(1,Double(count-1)/4,(time-first)/0.85)
    }
}

// Side-on shot: match a shallow, continuous rising and falling edge in
// the middle of the view. This only triggers the shutter, never sets arch points.
struct ArchContour {
    let center: Point
    let span: Double
    static func find(w:Int,h:Int,sample:(Int,Int)->Int) -> ArchContour? {
        guard w >= 48, h >= 48 else { return nil }
        let step = max(1,h/96)
        var heights = [Double]()
        var polarity = 0
        for i in -3...3 {
            let x = Int((0.50+Double(i)*0.060)*Double(w))
            var best = 0, top = 0
            for y in stride(from:h*3/10, through:h*65/100, by:step) {
                var diff = 0
                for dx in [-step,0,step] {
                    diff += sample(x+dx,y+step*2)-sample(x+dx,y-step*2)
                }
                if abs(diff) > abs(best) { best = diff; top = y }
            }
            guard abs(best) >= 36 else { return nil }
            polarity += best > 0 ? 1 : -1
            heights.append(Double(top)/Double(h))
        }
        guard abs(polarity) >= 5 else { return nil }
        let y = (heights[2]+heights[3]+heights[4])/3
        let rise = (heights[0]+heights[6])*0.5-y
        guard (0.34...0.53).contains(y), (0.018...0.18).contains(rise),
              abs(heights[0]-heights[6]) < 0.075,
              heights[0] > y, heights[6] > y else { return nil }
        for i in 1..<7 where abs(heights[i]-heights[i-1]) > 0.10 { return nil }
        return ArchContour(center:Point(0.5+(heights[0]-heights[6])*0.5,y),span:0.25+rise)
    }
}
