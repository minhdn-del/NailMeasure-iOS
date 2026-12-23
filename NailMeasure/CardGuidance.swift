import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

// Camera, Vision and artwork share the full, upright image coordinates.
// The guide is a positioning aid only. It must never calibrate a measurement.
struct CardLayout {
    let left: Bool
    let aspect: Double
    init(left: Bool, aspect: Double = 0.75) {
        self.left = left
        self.aspect = aspect
    }

    private static let cardFraction = 0.6848

    // Fit the real 85.6 mm reference without asking the user to move inside
    // the lens' minimum focus distance. Only used to configure framing once.
    static func framingZoom(fieldOfView: Double, aspect: Double, minimumFocusMM: Int) -> Double {
        guard (15...125).contains(fieldOfView), (0.5...1).contains(aspect) else { return 1 }
        let distance = max(170,Double(minimumFocusMM)*1.15)
        let portraitWidth = 2*distance*tan(fieldOfView * .pi/360)*aspect
        return min(2.25,max(1,portraitWidth*cardFraction/CardPlane.width))
    }

    var corners: [Point] {
        let h = Self.cardFraction * aspect * CardPlane.height / CardPlane.width
        let x = (1-Self.cardFraction)/2
        return [Point(x,0.07), Point(1-x,0.07),
                Point(1-x,0.07+h), Point(x,0.07+h)]
    }

    func plate(_ i: Int) -> CGRect {
        let j = left ? i : 3-i
        let x = 0.20 + 0.20*Double(i)
        let y = [0.685,0.583,0.53,0.59][j]
        let w = [0.075,0.088,0.096,0.092][j]
        return CGRect(x: x-w/2, y: y, width: w, height: w*0.98)
    }

    func center(_ i: Int) -> Point {
        let r = plate(i)
        return Point(r.midX,r.midY)
    }

    // Width and top edge are in portrait frame coordinates. The upper
    // semicircle has a physical radius of half the guide width on both axes.
    static let fingerWidth = 0.154
    func fingerTop(_ i: Int) -> Double {
        center(i).y - Self.fingerWidth*0.81*aspect
    }

    func contains(_ p: Point, at i: Int) -> Bool {
        let target = center(i)
        let radius = Self.fingerWidth/2
        let capY = fingerTop(i) + radius*aspect
        let dy = max(0,capY-p.y)/aspect
        return hypot(p.x-target.x,dy) <= radius && abs(p.y-target.y) < 0.14 &&
            p.y > corners[2].y+0.035 && p.y < 0.91
    }

    func cost(_ quad: [Point]) -> Double {
        guard quad.count == 4 else { return .infinity }
        return zip(quad,corners).reduce(0) { $0 + ($1.0-$1.1).length }
    }
}

enum CardCue: String {
    case search = "Đưa thẻ vào khung trên"
    case closer = "Hạ máy gần thẻ hơn"
    case farther = "Nâng máy lên một chút"
    case left = "Dịch máy sang trái"
    case right = "Dịch máy sang phải"
    case up = "Dịch máy về phía đầu ngón"
    case down = "Dịch máy về phía cổ tay"
    case level = "Giữ máy song song với thẻ"
    case rotate = "Xoay nhẹ để thẻ nằm ngang"
    case hand = "Đưa 4 móng vào hình bên dưới"
    case side = "Kiểm tra lại tay trái và phải"
    case multiple = "Chỉ để một tay trong khung"
    case light = "Tăng ánh sáng cho bàn tay"
    case glare = "Tránh ánh sáng phản chiếu"
    case focus = "Giữ máy để lấy nét"
    case steady = "Giữ yên tay và điện thoại"
    case manual = "Căn theo khung rồi bấm chụp"
}

struct CardObservation {
    let cue: CardCue
    let corners: [Point]
    let hits: [Bool]
    let positions: [Point]
    let aligned: Bool
    let time: Double
    var ready: Bool { cue == .steady && aligned && hits.count == 4 && hits.allSatisfy { $0 } }

    static func inspect(_ layout: CardLayout, rectangles: [[Point]], axes: [FingerAxis],
                        masks: [Point] = [], multiple: Bool = false,
                        quality: CardCue? = nil, at time: Double) -> CardObservation {
        let quad = rectangles.filter { $0.count == 4 && $0.allSatisfy(\.inside) }
            .min { layout.cost($0) < layout.cost($1) } ?? []
        let order = CardPlane.order(left:layout.left)
        let fingers = axes.filter { (1...4).contains($0.finger) && $0.tip.inside && $0.joint.inside }
            .sorted { $0.tip.x < $1.tip.x }
        let digits = fingers.map(\.finger)
        let reversed = fingers.count >= 3 && (layout.left ? digits == digits.sorted() : digits == digits.sorted(by:>))
        var hits = Array(repeating:false,count:4)
        var positions = [Point]()
        let sorted = masks.filter(\.inside).sorted { $0.x < $1.x }
        for i in 0..<4 {
            let matches = fingers.filter { $0.finger == order[i] }
            let p: Point
            if matches.count == 1, let f = matches.first, f.joint.y > f.tip.y {
                p = f.tip*0.7 + f.joint*0.3
            } else if sorted.count == 4 && matches.isEmpty {
                p = sorted[i]
            } else { continue }
            guard layout.contains(p,at:i) else { continue }
            hits[i] = true
            positions.append(p)
        }
        func frame(_ cue: CardCue, aligned: Bool = false) -> CardObservation {
            CardObservation(cue:cue,corners:quad,hits:hits,positions:positions,aligned:aligned,time:time)
        }
        guard quad.count == 4 else { return frame(quality == .light ? .light : .search) }
        let w = (quad[1].x-quad[0].x + quad[2].x-quad[3].x)/2
        if w < 0.61 { return frame(.closer) }
        if w > 0.76 { return frame(.farther) }
        if abs(quad[1].y-quad[0].y) > 0.036 { return frame(.rotate) }
        guard CardPlane(quad,aspect:layout.aspect) != nil else { return frame(.level) }
        let offset = (quad.reduce(Point(0,0),+) - layout.corners.reduce(Point(0,0),+))*0.25
        if abs(offset.x) > 0.047 { return frame(offset.x < 0 ? .left : .right) }
        if abs(offset.y) > 0.038 { return frame(offset.y < 0 ? .up : .down) }
        if multiple { return frame(.multiple,aligned:true) }
        if reversed { return frame(.side,aligned:true) }
        if let quality { return frame(quality,aligned:true) }
        guard positions.count == 4, zip(positions,positions.dropFirst()).allSatisfy({ $1.x-$0.x > 0.075 })
        else { return frame(.hand,aligned:true) }
        return frame(.steady,aligned:true)
    }
}

// A steady reference alone is insufficient if fingers are still moving.
struct CardHold {
    private var start: CardObservation?
    private var last: Double?
    private var frames = 0
    private(set) var progress = 0.0
    private(set) var fired = false
    mutating func update(_ frame: CardObservation, now: Double, automatic: Bool) -> Bool {
        guard !fired else { return false }
        guard automatic, frame.ready, (0...0.6).contains(now-frame.time) else {
            self = CardHold()
            return false
        }
        if let a = start, let last, frame.time > last, frame.time-last <= 0.65,
           zip(a.corners,frame.corners).allSatisfy({ ($0-$1).length <= 0.022 }),
           zip(a.positions,frame.positions).allSatisfy({ ($0-$1).length <= 0.034 }) {
            frames += 1
            progress = min(1, (frame.time-a.time)/0.95)
        } else {
            start = frame
            frames = 1
            progress = 0
        }
        last = frame.time
        fired = frames >= 4 && progress >= 1
        return fired
    }
}

// A square crop in pixel space is generally not a square in normalized coordinates.
struct NailCrop {
    let rect: CGRect
    let image: CGSize

    init?(axis: FingerAxis, image: CGSize, span: Double) {
        guard (1...4).contains(axis.finger), axis.tip.inside, axis.joint.inside,
              axis.tip.y < axis.joint.y, span.isFinite, image.width >= 100, image.height >= 100 else { return nil }
        self.init(center:axis.tip*0.7 + axis.joint*0.3,image:image,span:span)
    }

    init?(center: Point, image: CGSize, span: Double) {
        guard center.inside, span.isFinite, span > 0, image.width >= 100, image.height >= 100 else { return nil }
        let size = min(min(image.width,image.height),max(80,span.rounded()))
        let x = min(image.width-size,max(0,(center.x*image.width-size/2).rounded()))
        let y = min(image.height-size,max(0,(center.y*image.height-size/2).rounded()))
        self.image = image
        rect = CGRect(x:x,y:y,width:size,height:size)
    }

    func local(_ p: Point) -> Point {
        Point((p.x*image.width-rect.minX)/rect.width,(p.y*image.height-rect.minY)/rect.height)
    }
    func global(_ p: Point) -> Point {
        Point((rect.minX+p.x*rect.width)/image.width,(rect.minY+p.y*rect.height)/image.height)
    }
    func restore(_ p: Proposal) -> Proposal {
        let m = p.marks
        return Proposal(marks:Marks(left:global(m.left),right:global(m.right),tip:global(m.tip),base:global(m.base)),
                        outline:p.outline.map(global),finger:p.finger)
    }
}

enum CardRefinement {
    static func matches(_ a: Proposal, _ b: Proposal, aspect: Double) -> Bool {
        func length(_ p: Point) -> Double { hypot(p.x*aspect,p.y) }
        let v = a.marks.right-a.marks.left, u = b.marks.right-b.marks.left
        let w = length(v), h = length(u)
        guard w > 0, h > 0, a.finger == b.finger, (0.84...1.16).contains(h/w),
              length(a.marks.center-b.marks.center) < w*0.22 else { return false }
        return (v.x*u.x*aspect*aspect+v.y*u.y)/(w*h) > 0.93
    }

    // Prefer a detailed segmentation only after agreement with the full frame.
    // A crop can also recover a missing finger when there is no conflicting region.
    static func merge(_ candidate: Proposal, into list: inout [Proposal], aspect: Double) -> Bool {
        guard let id = candidate.finger, (1...4).contains(id), candidate.marks.points.allSatisfy(\.inside) else { return false }
        let indices = list.indices.filter { list[$0].finger == id }
        if indices.count > 1 { return false }
        let width = abs(candidate.marks.right.x-candidate.marks.left.x)
        guard width > 0.01 else { return false }
        let overlap = list.contains { existing in
            existing.finger != id && abs(existing.marks.center.x-candidate.marks.center.x) < width*0.7 &&
                abs(existing.marks.center.y-candidate.marks.center.y) < width*aspect
        }
        guard !overlap else { return false }
        if let index = indices.first {
            guard matches(list[index],candidate,aspect:aspect) else { return false }
            list[index] = candidate
            return true
        }
        list.append(candidate)
        return false
    }
}
