import SwiftUI

enum Paper {
    static let page = Color(red:1,green:0.966,blue:0.934)
    static let ink = Color(red:0.235,green:0.098,blue:0.148)
    static let berry = Color(red:0.56,green:0.14,blue:0.245)
    static let muted = Color(red:0.43,green:0.30,blue:0.32)
    static let rose = Color(red:0.76,green:0.455,blue:0.51)
    static let amber = Color(red:0.66,green:0.333,blue:0.03)
    static let green = Color(red:0.03,green:0.36,blue:0.29)
    static func plain(_ width: Double) -> String {
        width == width.rounded() ? "\(Int(width))" : decimalMM(width)
    }
    static func size(_ width: Double) -> String { plain(width) + " mm" }
    static func signed(_ value: Double) -> String {
        abs(value) < 0.005 ? "0,00" : (value > 0 ? "+" : "−") + mm(abs(value))
    }
    static func date(_ date: Date) -> String {
        date.formatted(.dateTime.day(.twoDigits).month(.twoDigits).year().locale(Locale(identifier:"vi_VN")))
    }
    static func time(_ date: Date) -> String {
        date.formatted(.dateTime.hour(.twoDigits(amPM:.omitted)).minute(.twoDigits).locale(Locale(identifier:"vi_VN")))
    }
}

struct BookCover: View {
    let caption: String
    // Records keep the picture low, so the numbers start near the top of the screen.
    var slim = false
    var body: some View {
        Group {
            if slim {
                Color.clear.frame(height:76)
                    .overlay { Image("Journal").resizable().scaledToFill().offset(y:3) }
            } else {
                Image("Journal").resizable().scaledToFit()
                    .overlay(RoundedRectangle(cornerRadius:16).inset(by:6)
                        .stroke(Color.peach.opacity(0.46),style:StrokeStyle(lineWidth:0.75,dash:[3,3])))
            }
        }
        .overlay(alignment:.leading) {
            VStack(alignment:.leading,spacing:slim ? 2 : 5) {
                if !slim { Image(systemName:"sparkles").font(.footnote).foregroundStyle(Color.peach) }
                Text("Sổ móng").font(.system(slim ? .title2 : .title,design:.serif,weight:.semibold))
                Text(caption).font(.footnote.monospacedDigit()).foregroundStyle(Color.petal)
            }.lineLimit(1).minimumScaleFactor(0.65).padding(.leading,slim ? 18 : 22)
                .frame(maxWidth:slim ? 176 : 164,alignment:.leading)
        }
        .foregroundStyle(.white).clipShape(RoundedRectangle(cornerRadius:21))
        .accessibilityElement(children:.combine)
    }
}

// All illustrated tips use the same scale within each row or chart.
// The silhouette is a sample, not a physical ruler or an assumed nail shape.
struct PaintedTip: View {
    let width: Double?
    var body: some View {
        Canvas { context, size in
            let h = size.height*0.91
            let w = min(size.width,h*0.75) * min(1,(width ?? 13)/17)
            func p(_ x:Double,_ y:Double) -> CGPoint {
                CGPoint(x:(size.width-w)/2+x*w,y:(size.height-h)/2+y*h)
            }
            var shape = Path()
            shape.move(to:p(0.5,0))
            shape.addCurve(to:p(0.98,0.8),control1:p(0.89,0.04),control2:p(1.04,0.44))
            shape.addCurve(to:p(0.02,0.8),control1:p(0.95,1.06),control2:p(0.05,1.06))
            shape.addCurve(to:p(0.5,0),control1:p(-0.04,0.44),control2:p(0.11,0.04))
            guard width != nil else {
                context.stroke(shape,with:.color(Paper.muted.opacity(0.65)),style:StrokeStyle(lineWidth:1,dash:[3,2]))
                return
            }
            context.fill(shape,with:.linearGradient(Gradient(colors:[Paper.berry,.petal,
                Color(red:0.86,green:0.47,blue:0.51),Paper.berry]),startPoint:p(0,0.3),endPoint:p(1,0.7)))
            context.stroke(shape,with:.color(Color(red:0.72,green:0.38,blue:0.23)),lineWidth:0.8)
            var gold = Path()
            gold.move(to:p(0.08,0.38))
            gold.addQuadCurve(to:p(0.92,0.38),control:p(0.5,-0.12))
            context.stroke(gold,with:.color(.peach),lineWidth:1.2)
            var glint = Path()
            glint.move(to:p(0.34,0.24))
            glint.addQuadCurve(to:p(0.18,0.68),control:p(0.12,0.4))
            context.stroke(glint,with:.color(.white.opacity(0.77)),style:StrokeStyle(lineWidth:max(1,w*0.065),lineCap:.round))
            let c = p(0.72,0.74)
            context.fill(Path(ellipseIn:CGRect(x:c.x-1.3,y:c.y-1.3,width:2.6,height:2.6)),with:.color(.peach))
        }.shadow(color:Paper.berry.opacity(0.23),radius:2,y:2).accessibilityHidden(true)
    }
}

/// What a finger still needs. The shape differs as well as the colour.
enum FingerMark {
    case check, settled
    var text: String { self == .check ? "Nên đo kiểm" : "Đã đo kiểm" }
    var symbol: String { self == .check ? "exclamationmark.triangle.fill" : "checkmark.seal.fill" }
    var color: Color { self == .check ? Paper.amber : Paper.green }
}

struct MarkIcon: View {
    let mark: FingerMark
    var body: some View {
        Image(systemName:mark.symbol).font(.caption).foregroundStyle(mark.color).accessibilityLabel(mark.text)
    }
}

struct CodeBadge: View {
    let code: String?
    @ScaledMetric(relativeTo:.callout) private var side: CGFloat = 33
    var body: some View {
        let shape = RoundedRectangle(cornerRadius:10,style:.continuous)
        Text(code ?? "–").font(.system(.headline,design:.rounded,weight:.heavy))
            .lineLimit(1).minimumScaleFactor(0.6)
            .foregroundStyle(code == nil ? Paper.muted : .white)
            .frame(width:side,height:side*0.92)
            .background(code == nil ? Color.clear : Paper.berry,in:shape)
            .overlay {
                if code == nil { shape.stroke(Paper.muted.opacity(0.5),style:StrokeStyle(lineWidth:1,dash:[3,2])) }
            }
    }
}

/// Column titles for the finger lines below.
struct FingerHead: View {
    var chevron = true
    @Environment(\.dynamicTypeSize) private var type
    @ScaledMetric(relativeTo:.callout) private var wide: CGFloat = 43
    @ScaledMetric(relativeTo:.callout) private var narrow: CGFloat = 29
    @ScaledMetric(relativeTo:.callout) private var side: CGFloat = 33
    var body: some View {
        // Large type repeats these names beside every number instead.
        if type < .xxLarge {
            HStack(spacing:6) {
                Spacer(minLength:0)
                Text("Ngang").frame(width:wide,alignment:.trailing)
                Text("Cung").frame(width:wide,alignment:.trailing)
                Text("Tip").frame(width:narrow,alignment:.trailing)
                Text("Mã").frame(width:side)
                if chevron { Color.clear.frame(width:12,height:1) }
            }
            .font(.caption2.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.7)
            .foregroundStyle(Paper.muted).padding(.bottom,3).accessibilityHidden(true)
        }
    }
}

/// One finger, one line of numbers. Everything is in mm except the code.
struct FingerLine: View {
    let finger: Int
    let flat, arc, tip: Double?
    let code: String?
    var mark: FingerMark?
    var expanded: Bool?
    @Environment(\.dynamicTypeSize) private var type
    @ScaledMetric(relativeTo:.callout) private var wide: CGFloat = 43
    @ScaledMetric(relativeTo:.callout) private var narrow: CGFloat = 29

    var spoken: String {
        guard let flat, let arc else { return "Ngón \(fingerNames[finger].lowercased()), chưa đo" }
        var parts = ["Ngón " + fingerNames[finger].lowercased(),"ngang \(decimalMM(flat))","cung \(decimalMM(arc)) mi li mét"]
        if let tip { parts.append("tip \(Paper.plain(tip))") }
        parts.append(code.map { "mã " + $0 } ?? "ngoài bảng")
        if let mark { parts.append(mark.text.lowercased()) }
        return parts.joined(separator:", ")
    }

    var body: some View {
        Group {
            if type < .xxLarge { line } else { tall }
        }
        .fontDesign(.rounded).monospacedDigit().foregroundStyle(Paper.ink)
        .frame(minHeight:48).contentShape(Rectangle())
        .accessibilityElement(children:.ignore).accessibilityLabel(spoken)
    }

    private var name: some View {
        HStack(spacing:5) {
            Text(fingerNames[finger]).font(.callout.bold()).lineLimit(1).minimumScaleFactor(0.8)
            if let mark { MarkIcon(mark:mark) }
        }
    }
    @ViewBuilder private var chevron: some View {
        if let expanded {
            Image(systemName:expanded ? "chevron.up" : "chevron.down")
                .font(.caption2.bold()).foregroundStyle(Paper.muted).frame(width:12)
        }
    }
    private func figure(_ value: Double?, main: Bool = false) -> some View {
        Text(value.map(decimalMM) ?? "–").font(main ? .callout.bold() : .callout.weight(.medium))
            .foregroundStyle(main ? Paper.ink : Paper.muted).lineLimit(1).minimumScaleFactor(0.7)
            .contentTransition(.numericText(value:value ?? 0))
    }
    private var line: some View {
        HStack(spacing:6) {
            PaintedTip(width:tip).frame(width:30,height:41)
            name
            Spacer(minLength:0)
            figure(flat).frame(width:wide,alignment:.trailing)
            figure(arc,main:true).frame(width:wide,alignment:.trailing)
            Text(tip.map(Paper.plain) ?? "–").font(.callout.weight(.medium)).foregroundStyle(Paper.muted)
                .lineLimit(1).minimumScaleFactor(0.7).frame(width:narrow,alignment:.trailing)
            CodeBadge(code:code)
            chevron
        }
    }
    private var tall: some View {
        VStack(alignment:.leading,spacing:6) {
            HStack { name; Spacer(minLength:4); CodeBadge(code:code); chevron }
            HStack(alignment:.top,spacing:12) {
                named("Ngang") { figure(flat) }
                named("Cung") { figure(arc,main:true) }
                named("Tip") { Text(tip.map(Paper.plain) ?? "–").font(.callout.weight(.medium)).foregroundStyle(Paper.muted) }
            }
        }.padding(.vertical,8)
    }
    private func named(_ title: String, @ViewBuilder value: () -> some View) -> some View {
        VStack(alignment:.leading,spacing:2) {
            Text(title).font(.caption2).foregroundStyle(Paper.muted)
            value()
        }.lineLimit(1).minimumScaleFactor(0.6).frame(maxWidth:.infinity,alignment:.leading)
    }
}

/// Half of the page that compares both hands. The bar shows the arc inside its tip, to scale.
struct HandHalf: View {
    let left: Bool
    let arc, tip: Double?
    let code: String?
    let mark: FingerMark?
    // Width of the widest tip, shared by the whole page.
    let scale: Double
    @ScaledMetric(relativeTo:.callout) private var wide: CGFloat = 40

    var body: some View {
        HStack(spacing:6) {
            if left { figure; badge; bar } else { bar; badge; figure }
        }
        .fontDesign(.rounded).monospacedDigit().foregroundStyle(Paper.ink)
        .frame(minHeight:48).contentShape(Rectangle())
    }
    private var figure: some View {
        Text(arc.map(decimalMM) ?? "–").font(.callout.bold()).lineLimit(1).minimumScaleFactor(0.7)
            .contentTransition(.numericText(value:arc ?? 0))
            .frame(width:wide,alignment:left ? .trailing : .leading)
    }
    private var badge: some View {
        CodeBadge(code:code).overlay(alignment:left ? .topLeading : .topTrailing) {
            if let mark {
                MarkIcon(mark:mark).padding(1.5).background(Paper.page,in:Circle())
                    .offset(x:left ? -7 : 7,y:-7)
            }
        }
    }
    private var bar: some View {
        Canvas { context, size in
            let point: CGFloat = size.width/CGFloat(max(1,scale))
            func box(_ length: Double, _ inset: CGFloat) -> Path {
                let w: CGFloat = max(0,CGFloat(min(length,scale))*point-inset)
                let x: CGFloat = left ? size.width-w : 0
                let radii = left ? RectangleCornerRadii(topLeading:4,bottomLeading:4) : RectangleCornerRadii(bottomTrailing:4,topTrailing:4)
                return Path(roundedRect:CGRect(x:x,y:inset,width:w,height:size.height-2*inset),cornerRadii:radii)
            }
            if let arc { context.fill(box(arc,4),with:.color(Paper.rose)) }
            if let tip { context.stroke(box(tip,0.75),with:.color(Paper.berry),lineWidth:1.25) }
        }
        .frame(maxWidth:.infinity).frame(height:18).accessibilityHidden(true)
    }
}

/// A length against the same scale as its neighbours, so what fits can be seen at once.
struct LengthBar: View {
    enum Style { case plain, main, tip }
    let name: String
    let value: Double
    let text: String
    var style = Style.plain
    // Shown hatched after the value, for the allowance added before choosing a tip.
    var extra = 0.0
    let scale: Double
    @Environment(\.dynamicTypeSize) private var type
    @ScaledMetric(relativeTo:.footnote) private var label: CGFloat = 76
    @ScaledMetric(relativeTo:.footnote) private var figure: CGFloat = 44

    var body: some View {
        HStack(spacing:8) {
            Text(name).font(.footnote.weight(style == .plain ? .medium : .bold))
                .foregroundStyle(style == .plain ? Paper.muted : Paper.ink)
                .lineLimit(1).minimumScaleFactor(0.75)
                .frame(width:type.isAccessibilitySize ? nil : label,alignment:.leading)
            if type.isAccessibilitySize { Spacer(minLength:4) } else { bar }
            Text(text).font(.subheadline.weight(style == .plain ? .semibold : .heavy))
                .lineLimit(1).minimumScaleFactor(0.7)
                .frame(width:type.isAccessibilitySize ? nil : figure,alignment:.trailing)
        }
        .fontDesign(.rounded).monospacedDigit().foregroundStyle(Paper.ink).frame(minHeight:24)
        .accessibilityElement(children:.combine)
    }
    private var bar: some View {
        Canvas { context, size in
            let point: CGFloat = size.width/CGFloat(max(1,scale)), h: CGFloat = 9, y: CGFloat = (size.height-h)/2
            let radii = RectangleCornerRadii(bottomTrailing:3,topTrailing:3)
            func box(_ from: Double, _ to: Double, _ inset: CGFloat = 0) -> CGRect {
                let start = CGFloat(from)*point, length = CGFloat(to-from)*point
                return CGRect(x:start+inset,y:y+inset,width:max(0,length-2*inset),height:h-2*inset)
            }
            switch style {
            case .tip:
                context.stroke(Path(roundedRect:box(0,value,0.75),cornerRadii:radii),with:.color(Paper.berry),lineWidth:1.5)
            case .plain, .main:
                let color = style == .main ? Paper.berry : Paper.rose.opacity(0.75)
                context.fill(Path(roundedRect:box(0,value),cornerRadii:extra > 0 ? RectangleCornerRadii() : radii),with:.color(color))
                if extra > 0 {
                    context.fill(Path(roundedRect:box(value,value+extra),cornerRadii:radii),with:.color(Paper.berry.opacity(0.34)))
                }
            }
        }.frame(maxWidth:.infinity).frame(height:18).accessibilityHidden(true)
    }
}

/// A nail seen from the fingertip, drawn to the proportions used in the calculation.
struct ArchGlyph: View {
    // Height of the curve over its width.
    let rise: Double
    let line, skin: Color
    var body: some View {
        Canvas { context, size in
            let w = size.width, h = size.height, chord = w*0.84, y = h*0.46
            let left = CGPoint(x:(w-chord)/2,y:y), right = CGPoint(x:(w+chord)/2,y:y)
            let top = max(0.01,min(0.5,rise))*chord
            let radius = (chord*chord/4+top*top)/(2*top)
            let half = Double(asin(min(1,chord/2/radius)))
            var nail = Path()
            nail.addArc(center:CGPoint(x:w/2,y:y-top+radius),radius:radius,
                        startAngle:.radians(-Double.pi/2-half),endAngle:.radians(-Double.pi/2+half),clockwise:false)
            var finger = nail
            finger.addCurve(to:CGPoint(x:w/2,y:h-1),control1:CGPoint(x:right.x+chord*0.1,y:y+h*0.32),
                            control2:CGPoint(x:right.x-chord*0.14,y:h-1))
            finger.addCurve(to:left,control1:CGPoint(x:left.x+chord*0.14,y:h-1),
                            control2:CGPoint(x:left.x-chord*0.1,y:y+h*0.32))
            finger.closeSubpath()
            context.fill(finger,with:.color(skin))
            context.stroke(nail,with:.color(line),style:StrokeStyle(lineWidth:max(2.2,h*0.09),lineCap:.round))
        }.accessibilityHidden(true)
    }
}

struct ArchStrip: View {
    let selection: Arch?
    let id: String
    // The first choice is made from larger drawings.
    var large = false
    // The drawing closest to the curves measured from photos carries a small camera.
    var photo: Arch?
    let rise: (Arch) -> Double
    let choose: (Arch) -> Void
    var body: some View {
        HStack(spacing:7) {
            ForEach(Arch.allCases,id:\.self) { arch in
                let on = selection == arch
                let layout = large ? AnyLayout(VStackLayout(spacing:4)) : AnyLayout(HStackLayout(spacing:6))
                Button { choose(arch) } label: {
                    layout {
                        ArchGlyph(rise:rise(arch),line:on ? .white : Paper.berry,
                                  skin:on ? .white.opacity(0.26) : Color.petal.opacity(0.8))
                            .frame(width:large ? 76 : 32,height:large ? 52 : 24)
                        Text(arch.short).font(.footnote.bold()).lineLimit(1).minimumScaleFactor(0.7)
                    }
                    .foregroundStyle(on ? .white : Paper.ink)
                    .frame(maxWidth:.infinity,minHeight:large ? 88 : 44)
                    .background(on ? Paper.berry : Color.petal.opacity(0.26),in:RoundedRectangle(cornerRadius:large ? 18 : 22,style:.continuous))
                    .overlay(alignment:.topTrailing) {
                        if photo == arch {
                            Image(systemName:"camera.fill").font(.system(size:9,weight:.bold))
                                .foregroundStyle(on ? Paper.berry : .white).frame(width:18,height:18)
                                .background(on ? Color.white : Paper.berry,in:Circle())
                                .offset(x:3,y:-5).accessibilityHidden(true)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain).accessibilityLabel(arch.title).accessibilityIdentifier("\(id)-\(arch.rawValue)")
                .accessibilityValue(photo == arch ? "Gần ảnh đã chụp nhất" : "")
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }
}

struct JournalPaper<Content:View>: View {
    @ViewBuilder let content: () -> Content
    var body: some View {
        VStack(alignment:.leading,spacing:0) { content() }
            .foregroundStyle(Paper.ink).tint(Paper.berry)
            .padding(.leading,23).padding(.trailing,15).padding(.vertical,10)
            .frame(maxWidth:.infinity,alignment:.leading)
            .background {
                ZStack(alignment:.leading) {
                    RoundedRectangle(cornerRadius:21).fill(Color.peach.opacity(0.8)).offset(y:4)
                    RoundedRectangle(cornerRadius:21).fill(Paper.page)
                    Rectangle().fill(Paper.berry.opacity(0.22)).frame(width:1).padding(.leading,13).padding(.vertical,9)
                }
            }
            .environment(\.colorScheme,.light)
    }
}

struct TipChart: View {
    let widths: [String:Double]
    let buffer: Double
    let name: String
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var type
    @State private var choice = "1"
    @AppStorage("studio.haptics") private var haptics = true
    private var codes: [String] { widths.keys.sorted { (widths[$0] ?? 0) > (widths[$1] ?? 0) } }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing:18) {
                    BookCover(caption:name,slim:true)
                    JournalPaper {
                        LazyVGrid(columns:Array(repeating:GridItem(.flexible(),spacing:4),
                                               count:type.isAccessibilitySize ? 2 : 5),spacing:12) {
                            ForEach(codes,id:\.self) { code in
                                if let w = widths[code] {
                                    Button { choice = code } label: {
                                        VStack(spacing:5) {
                                            PaintedTip(width:w).frame(width:39,height:56)
                                            Text("Mã \(code)").font(.footnote.bold())
                                            Text(Paper.size(w)).font(.caption).foregroundStyle(Paper.muted)
                                        }.lineLimit(1).minimumScaleFactor(0.74)
                                        .frame(maxWidth:.infinity).padding(.vertical,7)
                                        .background(choice == code ? Color.petal.opacity(0.55) : .clear,in:RoundedRectangle(cornerRadius:12))
                                    }.buttonStyle(.plain).accessibilityIdentifier("tipCode\(code)")
                                }
                            }
                        }.padding(.vertical,8)
                    }
                    if let w = widths[choice] {
                        Text("Mã \(choice) · Tip rộng \(Paper.size(w))")
                            .font(.system(.title2,design:.serif,weight:.semibold)).accessibilityIdentifier("codeMeaning")
                    }
                    VStack(spacing:0) {
                        term("Ngang","Bề ngang phẳng của móng")
                        Divider()
                        term("Cung","Bề mặt móng ôm theo vòm, ước tính")
                        Divider()
                        term("Tip","Bề rộng móng giả trong bảng")
                        Divider()
                        term("Mã","Tip nhỏ nhất rộng từ cung + \(mm(buffer)) mm")
                    }.padding(.horizontal,14).background(.white.opacity(0.06),in:RoundedRectangle(cornerRadius:18))
                    Text("Mỗi hãng có thể dùng bảng cỡ khác. Thử tip thật trước khi dán.")
                        .font(.footnote).foregroundStyle(.secondary)
                }.multilineTextAlignment(.center).padding(.horizontal,16).padding(.vertical,12)
            }
            .background(StudioBackground()).navigationTitle("Bảng mã tip").navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("Xong") { dismiss() }.accessibilityIdentifier("closeTipChart") }
            .sensoryFeedback(.selection,trigger:choice) { _,_ in haptics }
            .onAppear { if widths[choice] == nil { choice = codes.first ?? "" } }
        }.preferredColorScheme(.dark)
    }
    private func term(_ name: String, _ meaning: String) -> some View {
        HStack(alignment:.firstTextBaseline,spacing:12) {
            Text(name).font(.subheadline.bold()).foregroundStyle(Color.petal).frame(minWidth:50,alignment:.leading)
            Text(meaning).font(.subheadline).foregroundStyle(.white.opacity(0.86)).multilineTextAlignment(.leading)
            Spacer(minLength:0)
        }.padding(.vertical,10).accessibilityElement(children:.combine)
    }
}

/// A stored session at a glance. One column per finger, one line per hand.
struct RecordCard: View {
    struct Cell { let code: String?; let figure: Double? }
    struct Line { let name: String; let cells: [Cell] }
    let date: Date
    var note = ""
    let fingers: [Int]
    let lines: [Line]
    // Trials have a spread in mm and no tip codes.
    var coded = true
    @ScaledMetric(relativeTo:.footnote) private var label: CGFloat = 38

    var body: some View {
        JournalPaper {
            HStack(alignment:.firstTextBaseline,spacing:7) {
                Text(Paper.date(date)).font(.system(.headline,design:.serif,weight:.bold))
                Text(Paper.time(date)).font(.footnote).foregroundStyle(Paper.muted)
                Spacer(minLength:4)
                Text(note).font(.footnote.weight(.semibold)).foregroundStyle(Paper.berry)
                Image(systemName:"chevron.right").font(.caption.bold()).foregroundStyle(Paper.berry)
            }.lineLimit(1).minimumScaleFactor(0.75).padding(.bottom,5)
            HStack(spacing:4) {
                Color.clear.frame(width:label,height:1)
                ForEach(fingers,id:\.self) { Text(fingerNames[$0]).frame(maxWidth:.infinity) }
            }.font(.caption2.weight(.semibold)).foregroundStyle(Paper.muted).lineLimit(1).minimumScaleFactor(0.7)
            ForEach(lines,id:\.name) { line in
                HStack(spacing:4) {
                    Text(line.name).font(.footnote.bold()).lineLimit(1).minimumScaleFactor(0.7)
                        .frame(width:label,alignment:.leading)
                    ForEach(line.cells.indices,id:\.self) { index in
                        let cell = line.cells[index]
                        VStack(spacing:2) {
                            if coded { CodeBadge(code:cell.code) }
                            Text(cell.figure.map(decimalMM) ?? "–").font(.footnote.weight(.semibold)).foregroundStyle(Paper.muted)
                                .lineLimit(1).minimumScaleFactor(0.6)
                        }.frame(maxWidth:.infinity)
                    }
                }.padding(.vertical,5)
            }
        }
        .fontDesign(.rounded).monospacedDigit()
        .accessibilityElement(children:.combine)
    }
}

struct SharePage: Identifiable {
    let id = UUID()
    let image: UIImage
}

struct ShareJournal: UIViewControllerRepresentable {
    let page: SharePage
    func makeUIViewController(context:Context) -> UIActivityViewController {
        UIActivityViewController(activityItems:[page.image],applicationActivities:nil)
    }
    func updateUIViewController(_ controller:UIActivityViewController,context:Context) {}
}
