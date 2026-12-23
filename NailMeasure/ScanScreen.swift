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
        case .model: return "Chưa chạy được AI"
        case .unstable: return "Số đo còn dao động"
        }
    }
    var assistance: String {
        switch self {
        case .moveLeft, .moveRight, .moveUp, .moveDown:
            return "Giữ tay yên, dịch điện thoại một chút để căn giữa."
        case .showHand, .centerNail, .outline:
            return "Tách nhẹ các ngón để lộ cả hai mép, đầu và gốc móng."
        case .wrongHand, .wrongFinger, .upright:
            return "Úp tay như hình, đưa móng được tô xanh vào giữa."
        case .glare, .light, .focus:
            return "Thử gần cửa sổ, tránh đèn chiếu thẳng lên móng."
        case .flat:
            return "Giữ máy nhìn thẳng xuống mặt móng, đừng nghiêng sang hai bên."
        case .uneven:
            return "Tách ngón khỏi ngón bên cạnh và giữ máy nhìn thẳng xuống móng."
        case .sparse, .depth:
            return "Giữ máy cách móng khoảng \(NailScan.suggested) cm và tránh đèn phản chiếu."
        case .calibration:
            return "Ảnh và độ sâu chưa khớp. Mở lại camera để thử lại."
        case .slow, .model:
            return "Bấm Chụp móng này để tự kiểm tra bốn mốc."
        case .still:
            return "Đã thấy hai mép. Giữ nguyên tay và điện thoại."
        case .unstable:
            return "Tựa khuỷu tay lên bàn để máy bớt rung."
        case .seek, .closer, .farther:
            return "Úp tay, hướng đầu ngón lên trên. Cách máy khoảng \(NailScan.suggested) cm."
        }
    }
    var symbol: String {
        switch self {
        case .moveLeft: return "arrow.left"
        case .moveRight: return "arrow.right"
        case .moveUp, .upright: return "arrow.up"
        case .moveDown: return "arrow.down"
        case .closer: return "arrow.down.right.and.arrow.up.left"
        case .farther: return "arrow.up.left.and.arrow.down.right"
        case .seek, .centerNail, .outline: return "viewfinder"
        case .showHand, .wrongFinger: return "hand.raised"
        case .wrongHand: return "arrow.triangle.2.circlepath"
        case .focus: return "camera.metering.center.weighted"
        case .light: return "sun.max"
        case .glare: return "sparkles"
        case .still: return "checkmark.circle.fill"
        case .flat: return "level"
        case .unstable: return "waveform.path"
        case .depth, .sparse, .uneven, .calibration: return "dot.radiowaves.left.and.right"
        case .slow, .model: return "hourglass"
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
private struct NailGuides: View {
    let marks: Marks?
    let finger: Int
    let side: CGFloat
    var searching = false
    @Environment(\.accessibilityReduceMotion) private var reduced
    var body: some View {
        if let marks {
            let window = NailWindow(aspect:0.75,fraction:NailScan.previewFraction)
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
            let w = side * (finger == 0 ? 0.29 : (finger == 4 ? 0.17 : 0.22))
            let template = NailOutline()
                .stroke(.white,style:StrokeStyle(lineWidth:2,lineCap:.round,dash:[6,5]))
                .shadow(color:.black,radius:2)
                .frame(width:w,height:side*(finger == 4 ? 0.22 : 0.28))
            if searching && !reduced {
                template.phaseAnimator([false,true]) { content, wide in
                    content.scaleEffect(wide ? 1.04 : 1).opacity(wide ? 1 : 0.68)
                } animation: { _ in .easeInOut(duration:1.1) }
            } else { template }
        }
    }
}

// One light per agreeing sample.
private struct SamplePips: View {
    let count: Int
    @Environment(\.accessibilityReduceMotion) private var reduced
    var body: some View {
        HStack(spacing:5) {
            ForEach(0..<NailScan.required,id:\.self) { i in
                Circle().fill(i < count ? Color.nailMint : .white.opacity(0.22))
                    .frame(width:9,height:9).scaleEffect(i < count ? 1 : 0.78)
            }
        }
        .animation(reduced ? nil : .bouncy(duration:0.3),value:count)
        .accessibilityHidden(true)
    }
}

// Distance at a glance: the marker sits on the bright band while the phone
// is inside the measuring range.
private struct RangeChip: View {
    let cm: Int?
    @Environment(\.accessibilityReduceMotion) private var reduced
    var body: some View {
        HStack(spacing:9) {
            Text(cm.map { "LiDAR · \($0) cm" } ?? "LiDAR · Chưa đọc được")
                .font(.subheadline.weight(.medium)).monospacedDigit()
                .contentTransition(.numericText(value:Double(cm ?? 0)))
            if let cm {
                let low = 12.0, span = 40.0, track = 54.0
                let range = NailScan.centimeters
                let place = (min(low+span,max(low,Double(cm)))-low)/span
                Capsule().fill(.white.opacity(0.22)).frame(width:track,height:5)
                    .overlay(alignment:.leading) {
                        Capsule().fill(.white.opacity(0.6))
                            .frame(width:track*Double(range.count-1)/span,height:5)
                            .offset(x:track*(Double(range.lowerBound)-low)/span)
                    }
                    .overlay(alignment:.leading) {
                        Circle().fill(range.contains(cm) ? Color.white : Color.orange)
                            .frame(width:10,height:10).offset(x:track*place-5)
                    }
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal,12).padding(.vertical,7)
        .animation(reduced ? nil : .snappy(duration:0.25),value:cm)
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

struct ScanScreen<Feed: View>: View {
    let scan: NailScan
    let position: String
    let hint: ScanHint
    let cm: Int?
    var captureProgress = 0.0
    var ready = true
    var waiting = false
    var longerHint = false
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
    private var digit: NailTarget { scan.target }
    private var review: Bool { scan.needsConfirmation && !saved }
    private var title: String {
        if saved { return "Đã lưu số đo" }
        if review { return scan.unusual ? "Kiểm tra hai chấm xanh" : "Đúng \(digit.title.lowercased())?" }
        if waiting { return "Đang kiểm tra độ sâu…" }
        if !ready { return "Đang mở camera…" }
        return hint.message(for:digit)
    }
    private var symbol: String {
        if saved { return "checkmark.circle.fill" }
        if review { return "questionmark.circle" }
        if waiting { return "camera.aperture" }
        if !ready { return "camera" }
        return hint.symbol
    }
    private var detail: String {
        if saved && scan.result == nil { return "Bạn có thể xem lại trong lịch sử." }
        if waiting { return "Giữ yên trong lúc máy chọn ảnh có đủ dữ liệu." }
        if captureProgress > 0 && scan.count == 0 { return "Đã thấy viền móng. Máy sẽ tự chụp để kiểm tra độ sâu." }
        if let result = scan.result {
            var text = "Ngang \(mm(result.width)) × dài \(mm(result.length)) mm"
            if (scan.slope ?? 0) > 0.27 { text += ". Đầu ngón chúc xuống nên chiều dài có thể ngắn hơn thực tế" }
            if result.source == .nearby { text += ". Độ sâu lấy ở da sát móng" }
            if scan.unusual { text += ". Bề ngang khác thường với \(digit.title.lowercased()), hãy xem hai chấm có nằm đúng hai mép móng" }
            return text
        }
        if longerHint && captureProgress == 0 && hint != .calibration && scan.count == 0 {
            if let top = scan.tally.leading.first, top.count >= 5 {
                return "Hay gặp nhất: \(top.reason.message(for:digit).lowercased()). Chạm Cách quét để xem báo cáo."
            }
            return "Nếu chưa đo được, chụp ngay để kiểm tra các mép."
        }
        return hint.assistance
    }

    private var top: some View {
        HStack(spacing:8) {
            Button(action:close) { control("xmark") }.accessibilityLabel("Dừng quét")
            HStack(spacing:10) {
                Manicure(hand:digit.hand,fingers:[digit.finger])
                    .frame(width:56,height:66).accessibilityHidden(true)
                VStack(alignment:.leading,spacing:4) {
                    Text(digit.title).font(.system(.title3,design:.serif,weight:.semibold))
                        .fixedSize(horizontal:false,vertical:true)
                    Text(position).font(.subheadline.weight(.medium)).foregroundStyle(Color.petal).monospacedDigit()
                }.multilineTextAlignment(.leading)
            }.frame(maxWidth:.infinity).accessibilityElement(children:.combine).accessibilityAddTraits(.isHeader)
            Button { voice.toggle() } label: {
                control(voice ? "speaker.wave.2.fill" : "speaker.slash.fill")
            }.accessibilityLabel(voice ? "Tắt hướng dẫn bằng giọng nói" : "Bật hướng dẫn bằng giọng nói")
        }.padding(.horizontal,16)
    }

    private func control(_ symbol: String) -> some View {
        Image(systemName:symbol).font(.system(size:18,weight:.medium))
            .contentTransition(.symbolEffect(.replace))
            .frame(width:46,height:46).studioGlass(in:Circle(),interactive:true)
    }

    private func viewfinder(_ side: CGFloat) -> some View {
        let lit = scan.count > 0
        return ZStack {
            feed().frame(width:side,height:side).clipped()
            if ready && (!saved || scan.marks != nil) {
                NailGuides(marks:scan.marks,finger:digit.finger,side:side,searching:!saved && scan.result == nil)
            }
        }
        .frame(width:side,height:side)
        .clipShape(RoundedRectangle(cornerRadius:26,style:.continuous))
        .overlay {
            RoundedRectangle(cornerRadius:26,style:.continuous)
                .strokeBorder(lit ? Color.nailMint : .petal.opacity(0.55),lineWidth:lit ? 2.5 : 1)
        }
        .shadow(color:Color.nailMint.opacity(lit ? 0.32 : 0),radius:14)
        .overlay(alignment:.topLeading) {
            RangeChip(cm:cm).studioGlass(in:Capsule(),fallback:.black.opacity(0.60)).padding(14)
        }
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
        .accessibilityLabel(cm.map { "LiDAR, \($0) xăng ti mét" } ?? "Chưa có khoảng cách LiDAR")
    }

    private func figure(_ name: String, _ value: Double) -> some View {
        VStack(spacing:1) {
            Text(name).font(.caption2.weight(.medium)).foregroundStyle(.white.opacity(0.78))
            Text("\(mm(value)) mm").font(.headline).monospacedDigit()
        }
    }

    private var progress: some View {
        HStack(spacing:10) {
            Text("Tự chụp").font(.footnote.bold()).foregroundStyle(Color.petal)
            CaptureMeter(value:max(captureProgress,Double(scan.count)/Double(NailScan.required)))
            if !textSize.isAccessibilitySize { SamplePips(count:scan.count) }
            Text("\(scan.count)/\(NailScan.required) mẫu").font(.footnote.weight(.medium)).monospacedDigit()
                .contentTransition(.numericText(value:Double(scan.count)))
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
            Button(action:hint == .calibration ? retry : capture) {
                Label(hint == .calibration ? "Mở lại camera" : (waiting ? "Đang chụp…" : "Chụp móng này"),
                      systemImage:hint == .calibration ? "arrow.clockwise" : "camera.fill")
            }.buttonStyle(StudioButton()).disabled(!ready || waiting).opacity(!ready || waiting ? 0.5 : 1)
            HStack {
                Button("Bỏ qua",action:skip).frame(minWidth:84,minHeight:46)
                Spacer()
                Button(action:help) { Label("Cách quét",systemImage:"questionmark.circle").frame(minHeight:46) }
            }.foregroundStyle(Color.petal).disabled(waiting)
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
                    if !saved || scan.result != nil { progress.frame(width:side-12) }
                    VStack(spacing:6) {
                        HStack(alignment:.firstTextBaseline,spacing:9) {
                            Image(systemName:symbol).font(.title3.weight(.semibold))
                                .foregroundStyle(saved || symbol == ScanHint.still.symbol ? Color.nailMint : Color.petal)
                                .contentTransition(.symbolEffect(.replace))
                                .symbolEffect(.bounce,value:saved)
                                .accessibilityHidden(true)
                            Text(title).font(.title2.bold()).fixedSize(horizontal:false,vertical:true)
                        }
                        Text(detail).font(.callout).foregroundStyle(.white.opacity(0.8))
                            .fixedSize(horizontal:false,vertical:true).frame(minHeight:42)
                    }
                    .padding(.horizontal,20).accessibilityElement(children:.combine)
                    .animation(reduced ? nil : .snappy(duration:0.22),value:title)
                    VStack(spacing:4) { actions }.frame(maxWidth:440).padding(.horizontal,22)
                }.padding(.vertical,8).frame(maxWidth:.infinity,minHeight:area.size.height)
            }.scrollBounceBehavior(.basedOnSize)
        }
        .buttonStyle(.plain).multilineTextAlignment(.center).foregroundStyle(.white)
        .background(StudioBackground()).preferredColorScheme(.dark)
        .sensoryFeedback(.impact(weight:.light,intensity:0.8),trigger:scan.count) { before, now in
            haptics && now > before
        }
    }
}
