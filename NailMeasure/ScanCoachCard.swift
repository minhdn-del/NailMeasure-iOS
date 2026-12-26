import SwiftUI

// The one card under the camera: a drawing of what to do and a handful of words.
// The drawings carry the instruction, so they are the same ones the opening sheet uses.

private struct NailBlob: View {
    var width: CGFloat = 18
    var body: some View {
        RoundedRectangle(cornerRadius:width*0.42,style:.continuous)
            .fill(LinearGradient(colors:[.peach,.petal],startPoint:.top,endPoint:.bottom))
            .frame(width:width,height:width*1.25)
    }
}

/// The phone above the hand, seen from the side. The phone rides up and down with the real distance.
struct DistanceArt: View {
    let cm: Int?
    @Environment(\.accessibilityReduceMotion) private var reduced
    // Height above the hand in the drawing, for a distance in centimetres.
    private func rise(_ value: Int) -> CGFloat {
        CGFloat(min(1,max(0,(Double(value)-8)/48))*58)
    }
    var body: some View {
        let range = NailScan.centimeters
        let good = cm.map { range.contains($0) } ?? false
        ZStack(alignment:.bottom) {
            // Where the phone belongs.
            RoundedRectangle(cornerRadius:8,style:.continuous).fill(Color.white.opacity(0.14))
                .frame(width:52,height:rise(range.upperBound)-rise(range.lowerBound)+7)
                .offset(y:-rise(range.lowerBound)-14)
            // The hand on the table.
            Capsule().fill(LinearGradient(colors:[.peach,.petal],startPoint:.leading,endPoint:.trailing))
                .frame(width:46,height:9)
            // The phone.
            RoundedRectangle(cornerRadius:3,style:.continuous)
                .fill(cm == nil ? Color.white.opacity(0.45) : (good ? Color.nailMint : Color.orange))
                .frame(width:40,height:7)
                .offset(y:-rise(cm ?? NailScan.suggested)-14)
        }
        .frame(width:76,height:84,alignment:.bottom)
        .animation(reduced ? nil : .smooth(duration:0.3),value:cm)
        .accessibilityHidden(true)
    }
}

/// The ring in the camera picture and the nail that belongs in it.
struct AimArt: View {
    let cue: CoachCue
    var found = false
    @Environment(\.accessibilityReduceMotion) private var reduced
    // The nail sits where the camera sees it, so the phone moves towards it.
    private var shift: CGSize {
        switch cue {
        case .left: return CGSize(width:-17,height:0)
        case .right: return CGSize(width:17,height:0)
        case .up: return CGSize(width:0,height:-17)
        case .down: return CGSize(width:0,height:17)
        default: return .zero
        }
    }
    private var glyph: String? {
        switch cue {
        case .left: return "arrow.left"
        case .right: return "arrow.right"
        case .up: return "arrow.up"
        case .down: return "arrow.down"
        case .oneNail: return "1.circle"
        case .otherHand: return "arrow.triangle.2.circlepath"
        case .otherFinger: return "hand.point.up.left"
        case .pointUp: return "arrow.up.to.line"
        default: return nil
        }
    }
    var body: some View {
        ZStack {
            Circle().stroke(found ? Color.nailMint : Color.white.opacity(0.7),
                            style:StrokeStyle(lineWidth:2.5,dash:found ? [] : [5,4]))
                .frame(width:46,height:46)
            NailBlob().offset(found ? CGSize.zero : shift)
            if let glyph, !found {
                Image(systemName:glyph).font(.system(size:14,weight:.bold)).foregroundStyle(.white)
                    .frame(width:26,height:26).background(Color.black.opacity(0.6),in:Circle())
                    .offset(x:25,y:-27)
            }
        }
        .frame(width:76,height:84)
        .animation(reduced ? nil : .smooth(duration:0.3),value:cue)
        .animation(reduced ? nil : .smooth(duration:0.3),value:found)
        .accessibilityHidden(true)
    }
}

/// A ring that fills while the app reads the nail.
struct HoldArt: View {
    let progress: Double
    var trouble = false
    var done = false
    @Environment(\.accessibilityReduceMotion) private var reduced
    var body: some View {
        ZStack {
            Circle().stroke(Color.white.opacity(0.2),lineWidth:6)
            Circle().trim(from:0,to:CGFloat(min(1,max(0,progress))))
                .stroke(trouble ? Color.orange : Color.nailMint,style:StrokeStyle(lineWidth:6,lineCap:.round))
                .rotationEffect(.degrees(-90))
            if done {
                Image(systemName:"checkmark").font(.system(size:22,weight:.bold)).foregroundStyle(Color.nailMint)
            } else {
                NailBlob()
            }
        }
        .frame(width:52,height:52)
        .frame(width:76,height:84)
        .animation(reduced ? nil : .easeOut(duration:0.2),value:progress)
        .accessibilityHidden(true)
    }
}

/// A plain symbol where no drawing applies.
struct GlyphArt: View {
    let name: String
    var body: some View {
        Image(systemName:name).font(.system(size:30,weight:.medium)).foregroundStyle(.white)
            .frame(width:76,height:84).accessibilityHidden(true)
    }
}

/// Where the scan stands: three steps, the one in hand named.
struct CoachRail: View {
    /// Nil once every step is behind.
    let step: CoachStep?
    var cleared = false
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
                    if current {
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

struct CoachCard<Art: View>: View {
    let title: String
    var tip = ""
    // Mint for a step that has what it asked for.
    var good = false
    @ViewBuilder let art: () -> Art
    @Environment(\.dynamicTypeSize) private var textSize
    var body: some View {
        HStack(spacing:14) {
            if !textSize.isAccessibilitySize { art() }
            VStack(alignment:.leading,spacing:4) {
                Text(title).font(.title3.weight(.bold)).foregroundStyle(good ? Color.nailMint : Color.white)
                    .fixedSize(horizontal:false,vertical:true)
                if !tip.isEmpty {
                    Text(tip).font(.subheadline).foregroundStyle(Color.white.opacity(0.78))
                        .fixedSize(horizontal:false,vertical:true)
                }
            }
            Spacer(minLength:0)
        }
        .multilineTextAlignment(.leading)
        .padding(.horizontal,16).padding(.vertical,8)
        .frame(maxWidth:.infinity,minHeight:100,alignment:.leading)
        .background(Color.white.opacity(0.05),in:RoundedRectangle(cornerRadius:24,style:.continuous))
        .overlay {
            RoundedRectangle(cornerRadius:24,style:.continuous).strokeBorder(Color.white.opacity(0.12),lineWidth:1)
                .allowsHitTesting(false)
        }
        .accessibilityElement(children:.combine)
    }
}

/// Shown before the first scan and behind the question mark: the same three steps, drawn once.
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
            Spacer(minLength:0)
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
                    row(2,"Đưa móng vào giữa vòng") { AimArt(cue:.find,found:true) }
                    row(3,"Giữ yên, máy tự chụp") { HoldArt(progress:0.7) }
                    Button(report.isEmpty ? "Bắt đầu" : "Tiếp tục") { dismiss() }.buttonStyle(StudioButton())
                        .accessibilityIdentifier("startScan").padding(.top,6)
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
