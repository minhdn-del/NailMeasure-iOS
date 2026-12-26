import SwiftUI

extension ScanHint {
    func message(for digit: NailTarget) -> String {
        switch self {
        case .moveLeft: return "Dịch máy sang trái"
        case .moveRight: return "Dịch máy sang phải"
        case .moveUp: return "Dịch máy về đầu ngón"
        case .moveDown: return "Dịch máy về cổ tay"
        case .seek: return "Đặt móng vào khung"
        case .centerNail: return "Chưa thấy trọn móng"
        case .showHand: return "Chỉ để một móng ở giữa"
        case .upright: return "Hướng đầu ngón lên trên"
        case .wrongHand: return digit.hand == 0 ? "Đổi sang tay trái" : "Đổi sang tay phải"
        case .wrongFinger: return "Đổi sang \(digit.title.lowercased())"
        case .closer: return "Đưa máy gần hơn"
        case .farther: return "Đưa máy ra xa"
        case .focus: return "Mép móng chưa rõ"
        case .light: return "Thêm ánh sáng"
        case .glare: return "Móng đang bị lóa"
        case .still: return "Giữ yên như vậy"
        case .depth: return "Độ sâu chưa ổn định"
        case .calibration: return "Thiếu dữ liệu LiDAR"
        case .sparse: return "Thiếu điểm trên móng"
        case .uneven: return "Độ sâu trên móng chưa đều"
        case .outline: return "Chưa xác định được mép"
        case .flat: return "Móng đang nghiêng"
        case .slow: return "Ảnh về quá chậm"
        case .model: return "Chưa chạy được bộ tìm móng"
        case .unstable: return "Số đo còn dao động"
        }
    }
}

private struct NailOutline: Shape {
    func path(in rect: CGRect) -> Path {
        func p(_ x: Double, _ y: Double) -> CGPoint {
            CGPoint(x:rect.minX+x*rect.width,y:rect.minY+y*rect.height)
        }
        var path = Path()
        path.move(to:p(0.5,0))
        path.addCurve(to:p(0.99,0.48),control1:p(0.95,0),control2:p(0.98,0.05))
        path.addCurve(to:p(0.50,1),control1:p(1.01,0.86),control2:p(0.95,1))
        path.addCurve(to:p(0.01,0.48),control1:p(0.05,1),control2:p(-0.01,0.86))
        path.addCurve(to:p(0.5,0),control1:p(0.02,0.05),control2:p(0.05,0))
        path.closeSubpath()
        return path
    }
}

// The measured width between two moving ends, so the dashed line follows the dots.
private struct Span: Shape {
    var a, b: CGPoint
    var animatableData: AnimatablePair<CGPoint.AnimatableData,CGPoint.AnimatableData> {
        get { AnimatablePair(a.animatableData,b.animatableData) }
        set {
            a.animatableData = newValue.first
            b.animatableData = newValue.second
        }
    }
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to:a)
        path.addLine(to:b)
        return path
    }
}

// The template is a placement aid. Mint endpoints, unlike the template,
// come exclusively from the measured frame in the unmirrored camera crop.
// `fraction` is the share of the picture on show, which narrows step by step.
private struct NailGuides: View {
    let marks: Marks?
    let finger: Int
    let side: CGFloat
    var fraction = NailScan.previewFraction
    var searching = false
    @Environment(\.accessibilityReduceMotion) private var reduced
    var body: some View {
        if let marks {
            let window = NailWindow(aspect:0.75,fraction:fraction)
            let ends = marks.points.map { p -> CGPoint in
                let q = window.local(p)
                return CGPoint(x:q.x*side,y:q.y*side)
            }
            ZStack {
                Span(a:ends[0],b:ends[1]).stroke(Color.nailMint,style:StrokeStyle(lineWidth:2,dash:[5,4]))
                ForEach(0..<4,id:\.self) { i in
                    let r: CGFloat = i < 2 ? 6 : 4
                    Circle().fill(Color.nailMint).overlay(Circle().stroke(.black.opacity(0.7),lineWidth:1.5))
                        .frame(width:r*2,height:r*2).position(ends[i])
                }
            }
            .frame(width:side,height:side)
            .shadow(color:.black.opacity(0.5),radius:2)
            .animation(reduced ? nil : .snappy(duration:0.16),value:marks)
        } else {
            // The outline is the size of a nail at this distance, so it grows as the picture closes in.
            let scale = side*CGFloat(NailScan.previewFraction/fraction)
            let template = NailOutline()
                .stroke(.white,style:StrokeStyle(lineWidth:2,lineCap:.round,dash:[6,5]))
                .shadow(color:.black,radius:2)
                .frame(width:scale*(finger == 0 ? 0.29 : (finger == 4 ? 0.17 : 0.22)),
                       height:scale*(finger == 4 ? 0.22 : 0.28))
                .animation(reduced ? nil : .smooth(duration:0.45),value:fraction)
            if searching && !reduced {
                template.phaseAnimator([false,true]) { content, wide in
                    content.scaleEffect(wide ? 1.04 : 1).opacity(wide ? 1 : 0.68)
                } animation: { _ in .easeInOut(duration:1.1) }
            } else { template }
        }
    }
}

extension View {
    // Liquid Glass where the system offers it, the earlier tint elsewhere.
    @ViewBuilder func studioGlass(in shape: some Shape, interactive: Bool = false,
                                  fallback: Color = .white.opacity(0.09)) -> some View {
        if #available(iOS 26.0, *) {
            glassEffect(.regular.interactive(interactive),in:shape)
        } else {
            background(fallback,in:shape)
        }
    }
}

extension NailScan {
    private static var model: String {
        var info = utsname()
        uname(&info)
        return withUnsafeBytes(of:&info.machine) { raw in
            String(decoding:raw.prefix(while:{ $0 != 0 }),as:UTF8.self)
        }
    }

    // Plain counts for support. No image, depth map or device identifier.
    func report(facts: String) -> [String] {
        let t = tally
        guard t.frames > 0 else { return [] }
        let info = Bundle.main.infoDictionary
        let version = (info?["CFBundleShortVersionString"] as? String ?? "?") + " (" +
            (info?["CFBundleVersion"] as? String ?? "?") + ")"
        var lines = ["Đo móng \(version) · \(Self.model) · iOS \(UIDevice.current.systemVersion)",
                     "\(target.title) · \(t.frames) khung hình · \(t.accepted) mẫu đạt · nhiều nhất \(min(t.best,Self.required))/\(Self.required) mẫu khớp nhau"]
        if t.accepted > 0 {
            lines.append("Khoảng cách \(Int((t.nearest/10).rounded()))–\(Int((t.farthest/10).rounded())) cm · độ sâu lệch nhiều nhất \(mm(t.widest)) mm")
            lines.append("Đọc được độ nghiêng \(t.tilted)/\(t.accepted) mẫu · dốc nhất \(mm(t.steepest))")
            if let behind = t.relief {
                lines.append("Nền quanh ngón thấp hơn móng \(Int(behind.lowerBound.rounded()))–\(Int(behind.upperBound.rounded())) mm")
            }
            if t.nearby > 0 { lines.append("Lấy độ sâu ở da sát móng: \(t.nearby) mẫu") }
        }
        let reasons = t.leading.prefix(5).map { "\($0.reason.message(for:target)) \($0.count)" }
        if !reasons.isEmpty { lines.append("Khung bị loại: " + reasons.joined(separator:" · ")) }
        if !facts.isEmpty { lines.append(facts) }
        return lines
    }
}

// One thing on the screen at a time: the camera, where the scan stands, and a card
// that says what to do next. Numbers appear once there is a measurement to show.
struct ScanScreen<Feed: View>: View {
    let scan: NailScan
    let position: String
    var coach = ScanCoach()
    let cm: Int?
    var captureProgress = 0.0
    var ready = true
    var waiting = false
    // A shot has just failed and the card says so for a moment.
    var notice = false
    var misses = 0
    // Offer the hand shutter once the automatic one has had its chance.
    var manual = false
    var fraction = NailScan.previewFraction
    let saved: Bool
    let next: NailTarget?
    @Binding var voice: Bool
    let close: () -> Void
    let skip: () -> Void
    let help: () -> Void
    let capture: () -> Void
    let confirm: () -> Void
    let retry: () -> Void
    @ViewBuilder let feed: () -> Feed
    @Environment(\.accessibilityReduceMotion) private var reduced
    @Environment(\.dynamicTypeSize) private var textSize
    @AppStorage("studio.haptics") private var haptics = true

    private enum Moment: Hashable { case opening, distance, aim, hold, shooting, missed, review, saved }

    private var digit: NailTarget { scan.target }
    private var review: Bool { scan.needsConfirmation && !saved }
    private var moment: Moment {
        if saved { return .saved }
        if review { return .review }
        if waiting { return .shooting }
        if !ready { return .opening }
        if notice { return .missed }
        switch coach.step {
        case .distance: return .distance
        case .aim: return .aim
        case .hold: return .hold
        }
    }
    private var coaching: Bool { moment == .distance || moment == .aim || moment == .hold }
    private var railStep: CoachStep? {
        switch moment {
        case .saved, .review, .shooting: return nil
        case .opening: return .distance
        default: return coach.step
        }
    }
    private var filled: Double { max(captureProgress,Double(scan.count)/Double(NailScan.required)) }
    private var line: String {
        coach.cleared ? coach.step.passed : coach.cue.title(hand:digit.hand,digit:digit.title.lowercased())
    }
    // What makes the measurement less sure. The picture carries the two numbers, except at the
    // largest type sizes, where it has no room for them and the card says them instead.
    private var outcome: String {
        guard let result = scan.result else { return "" }
        var notes = [String]()
        if textSize.isAccessibilitySize { notes.append("Ngang \(mm(result.width)) × dài \(mm(result.length)) mm") }
        if (scan.slope ?? 0) > 0.27 { notes.append("Đầu ngón chúc xuống nên chiều dài có thể ngắn hơn thực tế") }
        if result.source == .nearby { notes.append("Khoảng cách lấy ở da sát móng") }
        if scan.unusual {
            notes.append("Bề ngang khác thường với \(digit.title.lowercased()), hãy xem hai chấm có nằm đúng hai mép móng")
        }
        return notes.joined(separator:". ")
    }
    private var spoken: String {
        if let result = scan.result {
            return "Ngang thẳng \(mm(result.width)) mi li mét, dài \(mm(result.length)) mi li mét"
        }
        return cm.map { "Camera, cách tay \($0) xăng ti mét" } ?? "Camera"
    }

    private var top: some View {
        HStack(spacing:8) {
            Button(action:close) { control("xmark") }.accessibilityLabel("Dừng quét")
            FingerBanner(target:digit.id,note:position).frame(maxWidth:.infinity)
            Button { voice.toggle() } label: {
                control(voice ? "speaker.wave.2.fill" : "speaker.slash.fill")
            }.accessibilityLabel(voice ? "Tắt hướng dẫn bằng giọng nói" : "Bật hướng dẫn bằng giọng nói")
        }.padding(.horizontal,16)
    }

    private func control(_ symbol: String) -> some View { RoundGlyph(name:symbol) }

    private func viewfinder(_ side: CGFloat) -> some View {
        let lit = scan.count > 0
        return ZStack {
            feed().frame(width:side,height:side).clipped()
            if ready && (!saved || scan.marks != nil) {
                NailGuides(marks:scan.marks,finger:digit.finger,side:side,fraction:fraction,
                           searching:!saved && scan.result == nil)
            }
        }
        .viewfinderFrame(side,lit:lit)
        .overlay(alignment:.bottom) {
            if let result = scan.result, !textSize.isAccessibilitySize {
                HStack(spacing:16) {
                    figure("Ngang thẳng",result.width)
                    Rectangle().fill(.white.opacity(0.3)).frame(width:1,height:28)
                    figure("Dài",result.length)
                }
                .padding(.horizontal,18).padding(.vertical,9)
                .studioGlass(in:Capsule(),fallback:.black.opacity(0.62)).padding(12)
                .transition(reduced ? .opacity : .scale(scale:0.86).combined(with:.opacity))
                .accessibilityHidden(true)
            }
        }
        .animation(reduced ? nil : .bouncy(duration:0.4),value:scan.result != nil)
        .animation(reduced ? nil : .easeOut(duration:0.16),value:lit)
        .accessibilityElement(children:.ignore)
        .accessibilityLabel(spoken)
    }

    private func figure(_ name: String, _ value: Double) -> some View {
        VStack(spacing:1) {
            Text(name).font(.caption2.weight(.medium)).foregroundStyle(.white.opacity(0.78))
            Text("\(mm(value)) mm").font(.headline).monospacedDigit()
        }
    }

    @ViewBuilder private var card: some View {
        switch moment {
        case .saved:
            CoachCard(title:"Đã lưu",tip:outcome,good:true) { HoldArt(progress:1,done:true) }
        case .review:
            CoachCard(title:scan.unusual ? "Kiểm tra hai chấm xanh" : "Đúng \(digit.title.lowercased())?",tip:outcome) {
                HoldArt(progress:1)
            }
        case .shooting:
            CoachCard(title:"Đang chụp",tip:"Giữ yên thêm một nhịp") { HoldArt(progress:1) }
        case .opening:
            CoachCard(title:"Đang mở camera") { WaitArt() }
        case .missed:
            CoachCard(title:"Chưa chụp được",
                      tip:misses > 1 ? "Vẫn chưa được thì thử Đo trên kính" : "Giữ yên tới khi máy chụp xong") {
                GlyphArt(name:"arrow.counterclockwise")
            }
        case .distance:
            // A hand in view lets the search begin without a reading. The card claims the distance only with one.
            let sure = coach.cleared && cm != nil
            CoachCard(title:sure ? coach.step.passed : coach.cue.title(hand:digit.hand,digit:digit.title.lowercased()),
                      tip:coach.cue.trouble ? coach.cue.tip : (cm.map { "Đang cách \($0) cm" } ?? ""),good:sure) {
                DistanceArt(cm:cm)
            }
        case .aim:
            CoachCard(title:line,tip:coach.cleared ? "" : coach.cue.tip,good:coach.cleared) {
                AimArt(cue:coach.cue,found:coach.cleared)
            }
        case .hold:
            CoachCard(title:line,tip:coach.cue.tip) { HoldArt(progress:filled,trouble:coach.cue.trouble) }
        }
    }

    @ViewBuilder private var actions: some View {
        if saved {
            Label(next.map { "Tiếp theo · \($0.title.lowercased())" } ?? "Xem kết quả",systemImage:"checkmark.circle.fill")
                .font(.headline).foregroundStyle(Color.nailMint).frame(minHeight:56)
        } else if review {
            Button(action:confirm) { Label("Đúng ngón, lưu số đo",systemImage:"checkmark") }
                .buttonStyle(StudioButton())
            Button("Quét lại",action:retry).frame(minHeight:44)
        } else {
            if coach.cue == .reopen && ready {
                Button(action:retry) { Label("Mở lại camera",systemImage:"arrow.clockwise") }
                    .buttonStyle(StudioButton())
            } else if manual {
                Button(action:capture) { Label("Chụp tay",systemImage:"camera.fill") }
                    .buttonStyle(QuietButton()).disabled(!ready || waiting).accessibilityIdentifier("manualShot")
            } else {
                Color.clear.frame(height:50).accessibilityHidden(true)
            }
            HStack {
                // Skipping moves on to the next finger. A run of one has none.
                if !position.isEmpty { Button("Bỏ qua",action:skip).frame(minWidth:84,minHeight:46) }
                Spacer()
                Button(action:help) { Label("Hướng dẫn",systemImage:"questionmark.circle").frame(minHeight:46) }
            }.foregroundStyle(.white.opacity(0.8)).disabled(waiting)
        }
    }

    var body: some View {
        GeometryReader { area in
            let factor: CGFloat = textSize.isAccessibilitySize ? 0.34 : 0.48
            let side = min(area.size.width-32,max(165,area.size.height*factor),440)
            ScrollView {
                VStack(spacing:12) {
                    top
                    viewfinder(side)
                    CoachRail(step:railStep,cleared:coaching && coach.cleared)
                    ZStack {
                        card.id(moment)
                            .transition(reduced ? .opacity : .opacity.combined(with:.scale(scale:0.96)))
                    }
                    .frame(width:side)
                    .animation(reduced ? nil : .snappy(duration:0.28),value:moment)
                    VStack(spacing:4) { actions }.frame(maxWidth:440).padding(.horizontal,22)
                }.padding(.vertical,8).frame(maxWidth:.infinity,minHeight:area.size.height)
            }.scrollBounceBehavior(.basedOnSize)
        }
        .buttonStyle(.plain).multilineTextAlignment(.center).foregroundStyle(.white)
        .background(StudioBackground()).preferredColorScheme(.dark)
        .sensoryFeedback(.impact(weight:.light,intensity:0.8),trigger:scan.count) { before, now in
            haptics && now > before
        }
        // A light tap as each step opens, so the hand knows without the eye leaving the nail.
        .sensoryFeedback(.selection,trigger:coach.step) { before, now in
            haptics && now > before
        }
    }
}
