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
        case .uneven: return "Khó xác định độ nghiêng"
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
        case .flat, .uneven:
            return "Đặt tay phẳng. Hướng camera vuông góc với mặt móng."
        case .sparse, .depth:
            return "Thử lùi máy đến 25–30 cm và tránh đèn phản chiếu."
        case .calibration:
            return "Ảnh và độ sâu chưa khớp. Mở lại camera để thử lại."
        case .slow, .model:
            return "Bấm Chụp móng này để tự kiểm tra bốn mốc."
        case .still:
            return "Đã thấy hai mép. Giữ nguyên tay và điện thoại."
        case .unstable:
            return "Tựa khuỷu tay lên bàn để máy bớt rung."
        case .seek, .closer, .farther:
            return "Úp tay, hướng đầu ngón lên trên. Cách máy khoảng 25 cm."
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

// The template is a placement aid. Mint endpoints, unlike the template,
// come exclusively from the measured frame in the unmirrored camera crop.
private struct NailGuides: View {
    let marks: Marks?
    let finger: Int
    let side: CGFloat
    var body: some View {
        if let marks {
            Canvas { ctx, size in
                let window = NailWindow(aspect:0.75,fraction:NailScan.previewFraction)
                func point(_ p: Point) -> CGPoint {
                    let q = window.local(p)
                    return CGPoint(x:q.x*size.width, y:q.y*size.height)
                }
                var width = Path()
                width.move(to:point(marks.left))
                width.addLine(to:point(marks.right))
                ctx.stroke(width,with:.color(.nailMint),style:StrokeStyle(lineWidth:2,dash:[5,4]))
                for p in marks.points {
                    let c = point(p)
                    let r = p == marks.left || p == marks.right ? 6.0 : 4.0
                    let dot = Path(ellipseIn:CGRect(x:c.x-r,y:c.y-r,width:r*2,height:r*2))
                    ctx.fill(dot,with:.color(.nailMint))
                    ctx.stroke(dot,with:.color(.black.opacity(0.7)),lineWidth:1.5)
                }
            }.shadow(color:.black.opacity(0.5),radius:2)
        } else {
            let w = side * (finger == 0 ? 0.29 : (finger == 4 ? 0.17 : 0.22))
            NailOutline()
                .stroke(.white,style:StrokeStyle(lineWidth:2,lineCap:.round,dash:[6,5]))
                .shadow(color:.black,radius:2)
                .frame(width:w,height:side*(finger == 4 ? 0.22 : 0.28))
        }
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
    private var digit: NailTarget { scan.target }
    private var review: Bool { scan.needsConfirmation && !saved }
    private var title: String {
        if saved { return "Đã lưu số đo" }
        if review { return "Đúng \(digit.title.lowercased())?" }
        if waiting { return "Đang kiểm tra độ sâu…" }
        if !ready { return "Đang mở camera…" }
        return hint.message(for:digit)
    }
    private var detail: String {
        if saved && scan.result == nil { return "Bạn có thể xem lại trong lịch sử." }
        if waiting { return "Giữ yên trong lúc máy chọn ảnh có đủ dữ liệu." }
        if captureProgress > 0 && scan.count == 0 { return "Đã thấy viền móng. Máy sẽ tự chụp để kiểm tra độ sâu." }
        if let result = scan.result {
            return "Ngang \(mm(result.width)) × dài \(mm(result.length)) mm"
        }
        if longerHint && captureProgress == 0 && hint != .calibration && scan.count == 0 {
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
            .frame(width:46,height:46).background(.white.opacity(0.09),in:Circle())
    }

    private func viewfinder(_ side: CGFloat) -> some View {
        ZStack {
            feed().frame(width:side,height:side).clipped()
            if ready && (!saved || scan.marks != nil) {
                NailGuides(marks:scan.marks,finger:digit.finger,side:side)
            }
        }
        .frame(width:side,height:side)
        .clipShape(RoundedRectangle(cornerRadius:26,style:.continuous))
        .overlay {
            RoundedRectangle(cornerRadius:26,style:.continuous)
                .strokeBorder(scan.count > 0 ? Color.nailMint : .petal.opacity(0.55),lineWidth:scan.count > 0 ? 2.5 : 1)
        }
        .overlay(alignment:.topLeading) {
            Text(cm.map { "LiDAR · \($0) cm" } ?? "LiDAR · Chưa đọc được")
                .font(.subheadline.weight(.medium)).monospacedDigit()
                .padding(.horizontal,12).padding(.vertical,7).background(.black.opacity(0.60),in:Capsule()).padding(14)
        }
        .animation(reduced ? nil : .easeOut(duration:0.16),value:scan.count > 0)
        .accessibilityElement(children:.ignore)
        .accessibilityLabel(cm.map { "LiDAR, \($0) xăng ti mét" } ?? "Chưa có khoảng cách LiDAR")
    }

    private var progress: some View {
        HStack(spacing:10) {
            Text("Tự chụp").font(.footnote.bold()).foregroundStyle(Color.petal)
            CaptureMeter(value:max(captureProgress,Double(scan.count)/Double(NailScan.required)))
            Text("\(scan.count)/\(NailScan.required) mẫu").font(.footnote.weight(.medium)).monospacedDigit()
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
                        Text(title).font(.title2.bold()).fixedSize(horizontal:false,vertical:true)
                        Text(detail).font(.callout).foregroundStyle(.white.opacity(0.8))
                            .fixedSize(horizontal:false,vertical:true).frame(minHeight:42)
                    }.padding(.horizontal,20).accessibilityElement(children:.combine)
                    VStack(spacing:4) { actions }.frame(maxWidth:440).padding(.horizontal,22)
                }.padding(.vertical,8).frame(maxWidth:.infinity,minHeight:area.size.height)
            }.scrollBounceBehavior(.basedOnSize)
        }
        .buttonStyle(.plain).multilineTextAlignment(.center).foregroundStyle(.white)
        .background(StudioBackground()).preferredColorScheme(.dark)
    }
}
