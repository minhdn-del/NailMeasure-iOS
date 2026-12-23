import SwiftUI

extension ScanHint {
    func message(for digit: NailTarget) -> String {
        switch self {
        case .moveLeft: return "Dịch máy sang trái"
        case .moveRight: return "Dịch máy sang phải"
        case .moveUp: return "Dịch máy về đầu ngón"
        case .moveDown: return "Dịch máy về cổ tay"
        case .seek: return "Đưa móng vào vòng"
        case .centerNail: return "Căn móng vào giữa"
        case .showHand: return "Xòe nhẹ các ngón"
        case .upright: return "Hướng đầu ngón lên trên"
        case .wrongHand: return digit.hand == 0 ? "Đổi sang tay trái" : "Đổi sang tay phải"
        case .wrongFinger: return "Đổi sang \(digit.title.lowercased())"
        case .closer: return "Đưa máy gần hơn"
        case .farther: return "Đưa máy ra xa"
        case .focus: return "Giữ yên để lấy nét"
        case .light: return "Thêm ánh sáng"
        case .glare: return "Tránh ánh đèn phản chiếu"
        case .still: return "Giữ yên một chút"
        case .depth: return "Giữ máy ổn định"
        case .flat: return "Hướng mặt móng về máy"
        case .rollLeft: return "Lăn nhẹ sang trái"
        case .rollRight: return "Lăn nhẹ sang phải"
        case .ease: return "Nghiêng ít hơn"
        case .slow: return "Chậm lại một chút"
        case .model: return "Chưa thể nhận diện móng"
        }
    }
    var assistance: String {
        switch self {
        case .moveLeft, .moveRight, .moveUp, .moveDown:
            return "Giữ tay yên, dịch điện thoại theo mũi tên."
        case .centerNail:
            return "Hướng mặt móng về camera và tách nhẹ các ngón."
        case .seek, .wrongFinger, .showHand, .wrongHand, .upright:
            return "Để lộ cả bàn tay, đưa một móng vào giữa."
        case .glare, .light, .focus:
            return "Thử gần cửa sổ, tránh bóng đèn chiếu thẳng."
        case .rollLeft, .rollRight, .ease:
            return "Giữ máy yên, nghiêng nhẹ cả bàn tay."
        default:
            return "Thử đặt tay trên bàn, cách máy khoảng 25–35 cm."
        }
    }

    var icon: String? {
        switch self {
        case .moveLeft: return "arrow.left"
        case .moveRight: return "arrow.right"
        case .moveUp: return "arrow.up"
        case .moveDown: return "arrow.down"
        case .rollLeft: return "arrow.turn.up.left"
        case .rollRight: return "arrow.turn.up.right"
        case .closer: return "arrow.down.right.and.arrow.up.left"
        case .farther: return "arrow.up.left.and.arrow.down.right"
        case .light: return "sun.max"
        case .glare: return "sun.max.fill"
        case .wrongHand, .showHand: return "hand.raised"
        case .depth, .focus: return "viewfinder"
        default: return nil
        }
    }
}

// Three 120-degree sectors. The front fills from the top, the side sectors
// from the corresponding edges. Interpolation only runs between observations.
struct ScanRing: View, Animatable {
    var coverage: AngleCoverage
    var animatableData: AnimatablePair<Double,AnimatablePair<Double,Double>> {
        get { AnimatablePair(coverage.front,AnimatablePair(coverage.left,coverage.right)) }
        set { coverage = AngleCoverage(front:newValue.first,left:newValue.second.first,right:newValue.second.second) }
    }
    var body: some View {
        Canvas { context, size in
            let r = min(size.width,size.height)/2
            let center = CGPoint(x:size.width/2,y:size.height/2)
            for i in -36..<36 {
                let angle = (CGFloat(i)+0.5)*CGFloat.pi/36
                let filled: Bool
                if abs(i*2+1) < 24 {
                    filled = Double(abs(i*2+1)) <= coverage.front*24
                } else {
                    let amount = i < 0 ? coverage.left : coverage.right
                    filled = Double(abs(i*2+1)-24) <= amount*48
                }
                func point(_ distance: CGFloat) -> CGPoint {
                    CGPoint(x:center.x+distance*sin(angle), y:center.y-distance*cos(angle))
                }
                var tick = Path()
                tick.move(to:point(r*0.935))
                tick.addLine(to:point(r*0.984))
                let color = filled ? Color.nailMint : Color(white:0.33)
                context.stroke(tick,with:.color(color),
                               style:StrokeStyle(lineWidth:max(2,r*0.023),lineCap:.round))
            }
        }.accessibilityHidden(true)
    }
}

struct ScanScreen<Feed: View>: View {
    let digit: NailTarget
    let position: String
    let hint: ScanHint
    var longerHint = false
    let coverage: AngleCoverage
    let saved: Bool
    let next: NailTarget?
    @Binding var voice: Bool
    let close: () -> Void
    let skip: () -> Void
    let help: () -> Void
    @ViewBuilder let feed: () -> Feed
    @Environment(\.accessibilityReduceMotion) private var reduced
    @Environment(\.dynamicTypeSize) private var textSize

    private var top: some View {
        HStack(spacing:8) {
            Button(action:close) { control("xmark") }.accessibilityLabel("Dừng quét")
            HStack(spacing: 10) {
                Manicure(hand: digit.hand, fingers: [digit.finger])
                    .frame(width: 78, height: 92)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 6) {
                    Text(digit.title).font(.headline).fixedSize(horizontal: false, vertical: true)
                    Text(position).font(.subheadline.weight(.medium)).foregroundStyle(Color.petal).monospacedDigit()
                }.multilineTextAlignment(.leading)
            }
            .frame(maxWidth:.infinity)
            .accessibilityElement(children:.combine)
            .accessibilityAddTraits(.isHeader)
            Button { voice.toggle() } label: {
                control(voice ? "speaker.wave.2.fill" : "speaker.slash.fill")
            }.accessibilityLabel(voice ? "Tắt hướng dẫn bằng giọng nói" : "Bật hướng dẫn bằng giọng nói")
        }.padding(.horizontal,16)
    }

    private func control(_ symbol: String) -> some View {
        Image(systemName:symbol).font(.system(size:18,weight:.medium))
            .frame(width:46,height:46).background(Color(white:0.13),in:Circle())
    }

    private func dial(_ side: CGFloat) -> some View {
        ZStack {
            feed().frame(width:side*0.88,height:side*0.88).clipShape(Circle())
                .accessibilityHidden(true)
            if coverage.front == 0 && !saved {
                RoundedRectangle(cornerRadius: side*0.095, style: .continuous)
                    .stroke(style: StrokeStyle(lineWidth: 1.6, lineCap: .round, dash: [5, 5]))
                    .frame(width: side*0.19, height: side*0.26)
                    .foregroundStyle(.white.opacity(0.85))
                    .shadow(color:.black.opacity(0.7),radius:1.5)
                    .accessibilityHidden(true)
            }
            ScanRing(coverage:coverage)
                .animation(reduced ? nil : .easeOut(duration:0.16),value:coverage)
        }
        .frame(width:side,height:side)
        .overlay(alignment:.bottom) {
            if saved {
                Image(systemName:"checkmark").font(.system(size:21,weight:.bold))
                    .frame(width:48,height:48).foregroundStyle(.black)
                    .background(Color.nailMint,in:Circle())
                    .overlay(Circle().stroke(Color.nailInk,lineWidth:3)).offset(y:15)
                    .transition(reduced ? .opacity : .scale(scale: 0.7).combined(with: .opacity))
            }
        }
        .animation(reduced ? nil : .spring(response: 0.25, dampingFraction: 0.78), value: saved)
        .accessibilityElement(children:.ignore)
        .accessibilityLabel("Tiến độ quét")
        .accessibilityValue(saved ? "Đã lưu" : "\(Int(coverage.total*100)) phần trăm")
    }

    private var instruction: some View {
        VStack(spacing:9) {
            Group {
                if !saved, let icon = hint.icon {
                    Image(systemName:icon).font(.title2.weight(.semibold))
                        .foregroundStyle(Color.nailMint).accessibilityHidden(true)
                } else { Color.clear }
            }.frame(height:28)
            Text(saved ? "Đã quét xong" : hint.message(for:digit))
                .font(.title.bold()).fixedSize(horizontal:false,vertical:true)
                .contentTransition(.opacity)
            if saved {
                Text(next.map { "Tiếp theo là \($0.title.lowercased())" } ?? "Đã lưu kết quả")
                    .font(.headline).foregroundStyle(Color(white:0.74))
            } else if longerHint {
                Text(hint.assistance).font(.body).foregroundStyle(Color(white:0.8))
            } else {
                Text(" ").font(.headline).accessibilityHidden(true)
            }
        }
        .multilineTextAlignment(.center).padding(.horizontal,18)
        .accessibilityElement(children:.combine)
    }

    var body: some View {
        GeometryReader { area in
            let factor: CGFloat = textSize.isAccessibilitySize ? 0.34 : 0.51
            let side = min(area.size.width*0.91,max(165,area.size.height*factor),410)
            ScrollView {
                VStack(spacing:0) {
                    top.padding(.top,10)
                    Spacer(minLength:12)
                    dial(side)
                    instruction.padding(.top,25)
                    Spacer(minLength:12)
                    ZStack(alignment:.trailing) {
                        Button(action:skip) {
                            Text("Bỏ qua").font(.body.weight(.medium))
                                .frame(minWidth:100,minHeight:48).contentShape(Rectangle())
                        }.frame(maxWidth:.infinity)
                        Button(action:help) {
                            Image(systemName:"questionmark.circle").font(.title3)
                                .frame(width:48,height:48).contentShape(Rectangle())
                        }.accessibilityLabel("Cách quét")
                    }.padding(.horizontal,18).padding(.bottom,10)
                        .foregroundStyle(Color(white:0.78)).disabled(saved)
                        .opacity(saved ? 0 : 1).accessibilityHidden(saved)
                }
                .frame(maxWidth:.infinity,minHeight:area.size.height)
            }.scrollBounceBehavior(.basedOnSize)
        }
        .buttonStyle(.plain).multilineTextAlignment(.center)
        .foregroundStyle(.white).background(Color.nailInk.ignoresSafeArea()).preferredColorScheme(.dark)
    }
}
