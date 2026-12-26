import SwiftUI

// Guidance happens while the hand is at work, on the camera picture itself: a small popup with
// the one thing to do now, a gauge for the distance, an arrow for the way to move, a ring that
// closes while the nail is read. Nobody has to read a page first. The page of drawings at the
// end is there for whoever asks for it.

// The drawings of the help page sit in a box of this size.
private let artSide: CGFloat = 88

private struct NailBlob: View {
    var width: CGFloat = 20
    var body: some View {
        RoundedRectangle(cornerRadius:width*0.42,style:.continuous)
            .fill(LinearGradient(colors:[.peach,.petal],startPoint:.top,endPoint:.bottom))
            .frame(width:width,height:width*1.25)
    }
}

// What the camera takes in: a cone from the lens down to the hand.
private struct ViewCone: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to:CGPoint(x:rect.midX,y:rect.minY))
        path.addLine(to:CGPoint(x:rect.maxX,y:rect.maxY))
        path.addLine(to:CGPoint(x:rect.minX,y:rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// The phone above the hand, seen from the side, with what its camera takes in. The phone rides
/// up and down with the real distance, and an arrow beside it says which way to go.
struct DistanceArt: View {
    let cm: Int?
    @Environment(\.accessibilityReduceMotion) private var reduced
    // Height above the hand in the drawing, for a distance in centimetres.
    private func rise(_ value: Int) -> CGFloat {
        CGFloat(min(1,max(0,(Double(value)-8)/48))*56)
    }
    var body: some View {
        let range = NailScan.centimeters
        let good = cm.map { range.contains($0) } ?? false
        let tint = cm == nil ? Color.white.opacity(0.5) : (good ? Color.nailMint : Color.orange)
        let height = rise(cm ?? NailScan.suggested)
        ZStack(alignment:.bottom) {
            // Where the phone belongs.
            RoundedRectangle(cornerRadius:9,style:.continuous)
                .stroke(Color.white.opacity(0.42),style:StrokeStyle(lineWidth:1.5,lineCap:.round,dash:[4,4]))
                .frame(width:62,height:rise(range.upperBound)-rise(range.lowerBound)+12)
                .offset(y:-rise(range.lowerBound)-12)
            // The zone says what it stands for until the phone is in it.
            if !good {
                Text("\(NailScan.suggested) cm").font(.system(size:10,weight:.semibold))
                    .foregroundStyle(Color.white.opacity(0.55)).fixedSize()
                    .offset(y:-(rise(range.lowerBound)+rise(range.upperBound))/2-14)
            }
            // What the camera takes in, down to the hand.
            ViewCone().fill(tint.opacity(good ? 0.22 : 0.14))
                .frame(width:40,height:max(2,height))
                .offset(y:-14)
            // The hand on the table.
            Capsule().fill(LinearGradient(colors:[.peach,.petal],startPoint:.leading,endPoint:.trailing))
                .frame(width:52,height:10)
                .offset(y:-4)
            // The phone, and which way to move it.
            RoundedRectangle(cornerRadius:3.5,style:.continuous).fill(tint)
                .frame(width:46,height:8)
                .offset(y:-height-14)
            if let cm, !good {
                Image(systemName:cm < range.lowerBound ? "arrow.up" : "arrow.down")
                    .font(.system(size:13,weight:.heavy)).foregroundStyle(Color.orange)
                    .offset(x:36,y:-height-10)
            }
        }
        .frame(width:artSide,height:artSide,alignment:.bottom)
        .animation(reduced ? nil : .smooth(duration:0.3),value:cm)
        .accessibilityHidden(true)
    }
}

/// The dashed frame of the camera picture and the nail that belongs in it. While the nail is off
/// to one side it sits there, and the arrow in the frame points the phone towards it.
struct AimArt: View {
    let cue: CoachCue
    var found = false
    @Environment(\.accessibilityReduceMotion) private var reduced
    private var shift: CGSize {
        switch cue {
        case .left: return CGSize(width:-27,height:0)
        case .right: return CGSize(width:27,height:0)
        case .up: return CGSize(width:0,height:-30)
        case .down: return CGSize(width:0,height:30)
        default: return .zero
        }
    }
    private var arrow: String? {
        switch cue {
        case .left: return "arrow.left"
        case .right: return "arrow.right"
        case .up: return "arrow.up"
        case .down: return "arrow.down"
        default: return nil
        }
    }
    private var badge: String? {
        switch cue {
        case .oneNail: return "1.circle.fill"
        case .otherHand: return "arrow.triangle.2.circlepath"
        case .otherFinger: return "hand.point.up.left.fill"
        case .pointUp: return "arrow.up.to.line"
        default: return nil
        }
    }
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius:17,style:.continuous)
                .stroke(found ? Color.nailMint : Color.white.opacity(0.75),
                        style:StrokeStyle(lineWidth:2.5,lineCap:.round,dash:found ? [] : [5,5]))
                .frame(width:40,height:50)
            // A nail the camera has not placed yet is only a faint one in the middle.
            NailBlob().opacity(found || arrow != nil ? 1 : 0.4).offset(found ? CGSize.zero : shift)
            if !found, let arrow {
                Image(systemName:arrow).font(.system(size:16,weight:.heavy)).foregroundStyle(.white)
            }
            if !found, let badge {
                Image(systemName:badge).font(.system(size:14,weight:.bold)).foregroundStyle(.white)
                    .frame(width:26,height:26).background(Color.black.opacity(0.6),in:Circle())
                    .offset(x:28,y:-30)
            }
        }
        .frame(width:artSide,height:artSide)
        .animation(reduced ? nil : .smooth(duration:0.3),value:cue)
        .animation(reduced ? nil : .smooth(duration:0.3),value:found)
        .accessibilityHidden(true)
    }
}

/// A ring that fills while the app reads the nail. Trouble keeps what is already filled.
struct HoldArt: View {
    let progress: Double
    var trouble = false
    var done = false
    @Environment(\.accessibilityReduceMotion) private var reduced
    var body: some View {
        ZStack {
            Circle().stroke(Color.white.opacity(0.2),lineWidth:6)
            Circle().trim(from:0,to:CGFloat(min(1,max(0,progress))))
                .stroke(Color.nailMint,style:StrokeStyle(lineWidth:6,lineCap:.round))
                .rotationEffect(.degrees(-90))
            if done {
                Image(systemName:"checkmark").font(.system(size:24,weight:.bold)).foregroundStyle(Color.nailMint)
            } else {
                NailBlob()
            }
            if trouble {
                Image(systemName:"exclamationmark.circle.fill").font(.system(size:19,weight:.bold))
                    .foregroundStyle(Color.orange).background(Color.nailInk,in:Circle())
                    .offset(x:24,y:-24)
            }
        }
        .frame(width:60,height:60)
        .frame(width:artSide,height:artSide)
        .animation(reduced ? nil : .easeOut(duration:0.2),value:progress)
        .accessibilityHidden(true)
    }
}

// MARK: On the camera picture

extension CoachCue {
    // One symbol beside the words: an arrow where there is a way to move, a warning for what is in the way.
    var glyph: String {
        switch self {
        case .raise: return "arrow.up.and.down"
        case .farther, .up: return "arrow.up"
        case .closer, .down: return "arrow.down"
        case .left: return "arrow.left"
        case .right: return "arrow.right"
        case .find: return "viewfinder"
        case .oneNail: return "1.circle"
        case .otherHand: return "arrow.triangle.2.circlepath"
        case .otherFinger: return "hand.point.up.left"
        case .pointUp: return "arrow.up.to.line"
        case .steady: return "hand.raised.fill"
        case .shaky, .glare, .dark, .blurry, .tilted, .apart, .noDepth, .stuck, .reopen:
            return "exclamationmark.triangle.fill"
        }
    }
}

/// A small popup on the camera picture: one symbol and a handful of words for the thing to do now.
/// It is no larger than its words, so the picture stays in view. Without a symbol it shows a spinner.
struct CoachPopup: View {
    let title: String
    var tip = ""
    var glyph: String?
    var tint = Color.white
    // Mint words for a step that has what it asked for.
    var good = false
    @Environment(\.dynamicTypeSize) private var textSize
    var body: some View {
        HStack(spacing:10) {
            if !textSize.isAccessibilitySize {
                if let glyph {
                    Image(systemName:glyph).font(.system(size:17,weight:.bold)).foregroundStyle(tint)
                        .contentTransition(.symbolEffect(.replace))
                        .frame(width:38,height:38).background(Color.white.opacity(0.14),in:Circle())
                        .accessibilityHidden(true)
                } else {
                    ProgressView().tint(.white).frame(width:38,height:38)
                }
            }
            VStack(alignment:.leading,spacing:2) {
                Text(title).font(.headline).foregroundStyle(good ? Color.nailMint : Color.white)
                    .fixedSize(horizontal:false,vertical:true)
                if !tip.isEmpty {
                    Text(tip).font(.footnote).foregroundStyle(Color.white.opacity(0.84))
                        .fixedSize(horizontal:false,vertical:true)
                }
            }
        }
        .multilineTextAlignment(.leading)
        .padding(.leading,textSize.isAccessibilitySize ? 16 : 8).padding(.trailing,16).padding(.vertical,8)
        .background(Color.black.opacity(0.74),in:RoundedRectangle(cornerRadius:24,style:.continuous))
        .overlay {
            RoundedRectangle(cornerRadius:24,style:.continuous).strokeBorder(Color.white.opacity(0.16),lineWidth:1)
                .allowsHitTesting(false)
        }
        .accessibilityElement(children:.combine)
    }
}

/// By the edge of the camera picture: how far the phone is, as a dot that rises as the phone does.
/// The bright part of the track is where the dot belongs.
struct DistanceGauge: View {
    let cm: Int?
    let height: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduced
    // Height along the track for a distance in centimetres.
    private func place(_ value: Int) -> CGFloat {
        CGFloat(min(1,max(0,(Double(value)-10)/45)))*height
    }
    var body: some View {
        let range = NailScan.centimeters
        let good = cm.map { range.contains($0) } ?? false
        ZStack(alignment:.bottomTrailing) {
            // Dark behind the track, so it reads on any picture.
            Capsule().fill(Color.black.opacity(0.5)).frame(width:14,height:height+14).offset(x:4,y:7)
            Capsule().fill(Color.white.opacity(0.32)).frame(width:6,height:height)
            Capsule().fill(good ? Color.nailMint : Color.white)
                .frame(width:6,height:place(range.upperBound)-place(range.lowerBound))
                .offset(y:-place(range.lowerBound))
            if let cm {
                HStack(spacing:6) {
                    Text("\(cm) cm").font(.footnote.weight(.bold)).monospacedDigit().foregroundStyle(.white)
                        .contentTransition(.numericText(value:Double(cm)))
                        .padding(.horizontal,8).frame(height:24)
                        .background(Color.black.opacity(0.74),in:Capsule())
                    Circle().fill(good ? Color.nailMint : Color.orange)
                        .overlay(Circle().stroke(Color.black.opacity(0.65),lineWidth:1.5))
                        .frame(width:16,height:16)
                }
                .frame(height:24)
                .offset(x:5,y:12-place(cm))
            }
        }
        .frame(height:height,alignment:.bottom)
        .animation(reduced ? nil : .smooth(duration:0.3),value:cm)
        .accessibilityHidden(true)
    }
}

/// On the camera picture: which way to move the phone. The arrow leans that way, again and again.
struct AimArrow: View {
    let cue: CoachCue
    let side: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduced
    private var heading: CGSize? {
        switch cue {
        case .left: return CGSize(width:-1,height:0)
        case .right: return CGSize(width:1,height:0)
        case .up: return CGSize(width:0,height:-1)
        case .down: return CGSize(width:0,height:1)
        default: return nil
        }
    }
    var body: some View {
        if let heading {
            let reach = side*0.26
            let arrow = Image(systemName:cue.glyph).font(.system(size:36,weight:.heavy)).foregroundStyle(.white)
                .shadow(color:.black.opacity(0.75),radius:3)
            if reduced {
                arrow.offset(x:heading.width*reach,y:heading.height*reach).accessibilityHidden(true)
            } else {
                arrow.phaseAnimator([0.0,1.0]) { content, lean in
                    content.offset(x:heading.width*(reach+CGFloat(lean)*10),y:heading.height*(reach+CGFloat(lean)*10))
                        .opacity(1-lean*0.35)
                } animation: { _ in .easeInOut(duration:0.7) }
                .accessibilityHidden(true)
            }
        }
    }
}

/// On the camera picture: the reading itself, as a ring that closes around the nail.
struct HoldRing: View {
    let progress: Double
    let side: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduced
    var body: some View {
        ZStack {
            Circle().stroke(Color.white.opacity(0.34),lineWidth:3)
            Circle().trim(from:0,to:CGFloat(min(1,max(0,progress))))
                .stroke(Color.nailMint,style:StrokeStyle(lineWidth:5,lineCap:.round))
                .rotationEffect(.degrees(-90))
        }
        .frame(width:side*0.52,height:side*0.52)
        .shadow(color:.black.opacity(0.45),radius:2)
        .animation(reduced ? nil : .easeOut(duration:0.25),value:progress)
        .accessibilityHidden(true)
    }
}

/// Where the scan stands: three steps, the one in hand named.
struct CoachRail: View {
    /// Nil once every step is behind.
    let step: CoachStep?
    var cleared = false
    @Environment(\.dynamicTypeSize) private var textSize
    private func done(_ item: CoachStep) -> Bool {
        guard let step else { return true }
        return item < step || (item == step && cleared)
    }
    var body: some View {
        HStack(spacing:8) {
            ForEach(CoachStep.allCases,id:\.rawValue) { item in
                let current = item == step && !cleared
                let behind = done(item)
                HStack(spacing:6) {
                    ZStack {
                        Circle().fill(current ? Paper.page : Color.white.opacity(behind ? 0.26 : 0.10))
                        if behind {
                            Image(systemName:"checkmark").font(.system(size:11,weight:.bold)).foregroundStyle(.white)
                        } else {
                            Text("\(item.rawValue+1)").font(.system(size:13,weight:.bold))
                                .foregroundStyle(current ? Color.nailInk : Color.white.opacity(0.55))
                        }
                    }.frame(width:24,height:24)
                    // At the largest type sizes the popup says it, and the circles keep their row.
                    if current && !textSize.isAccessibilitySize {
                        Text(item.name).font(.subheadline.weight(.semibold)).lineLimit(1)
                    }
                }
                if item != .hold {
                    Capsule().fill(Color.white.opacity(behind ? 0.5 : 0.14)).frame(width:18,height:2)
                }
            }
        }
        .frame(height:26)
        .accessibilityElement(children:.ignore)
        .accessibilityLabel(step.map { "Bước \($0.rawValue+1) trên 3, \($0.name.lowercased())" } ?? "Đã xong ba bước")
    }
}

// MARK: The page behind the question mark

/// The three steps drawn on one page, for whoever asks for it, with the report of the last attempt.
/// The scanner never waits for it to be read.
struct ScanHelp: View {
    var report = [String]()
    @Environment(\.dismiss) private var dismiss
    @State private var copied = false

    private func row<Art: View>(_ number: Int, _ text: String, @ViewBuilder art: () -> Art) -> some View {
        HStack(spacing:14) {
            art()
            VStack(alignment:.leading,spacing:3) {
                Text("Bước \(number)").font(.footnote.weight(.semibold)).foregroundStyle(Color.white.opacity(0.6))
                Text(text).font(.headline).fixedSize(horizontal:false,vertical:true)
            }
            .frame(maxWidth:.infinity,alignment:.leading)
        }
        .padding(.horizontal,14).padding(.vertical,4)
        .background(Color.white.opacity(0.05),in:RoundedRectangle(cornerRadius:22,style:.continuous))
        .accessibilityElement(children:.combine)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing:12) {
                    Text("Úp tay lên bàn, chỗ đủ sáng").font(.title2.bold())
                        .fixedSize(horizontal:false,vertical:true).padding(.bottom,4)
                    row(1,"Đưa máy cách tay \(NailScan.suggested) cm") { DistanceArt(cm:NailScan.suggested) }
                    row(2,"Soi thẳng xuống, đưa móng vào khung") { AimArt(cue:.find,found:true) }
                    row(3,"Giữ yên, máy tự chụp") { HoldArt(progress:0.7) }
                    Button("Tiếp tục") { dismiss() }.buttonStyle(StudioButton())
                        .accessibilityIdentifier("closeScanHelp").padding(.top,6)
                    Text("Nên so một móng với thước trước khi chọn size.")
                        .font(.footnote).foregroundStyle(Color.white.opacity(0.6))
                    if !report.isEmpty {
                        DisclosureGroup("Báo cáo lượt quét vừa rồi") {
                            VStack(alignment:.leading,spacing:8) {
                                ForEach(report,id:\.self) { line in
                                    Text(line).font(.footnote).frame(maxWidth:.infinity,alignment:.leading)
                                }
                                Button {
                                    UIPasteboard.general.string = report.joined(separator:"\n")
                                    copied = true
                                } label: {
                                    Label(copied ? "Đã sao chép" : "Sao chép báo cáo",systemImage:copied ? "checkmark" : "doc.on.doc")
                                        .contentTransition(.symbolEffect(.replace)).frame(minHeight:44)
                                }.accessibilityIdentifier("copyScanReport")
                                Text("Chỉ gồm số đếm và dòng máy, không có ảnh.")
                                    .font(.footnote).foregroundStyle(Color.white.opacity(0.6))
                            }.padding(.top,8)
                        }
                        .font(.subheadline).padding(.top,8)
                    }
                }
                .multilineTextAlignment(.leading).foregroundStyle(.white)
                .padding(.horizontal,20).padding(.vertical,16).frame(maxWidth:520)
            }
            .frame(maxWidth:.infinity)
            .background(StudioBackground())
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDragIndicator(.visible).preferredColorScheme(.dark).tint(.nailMint)
    }
}