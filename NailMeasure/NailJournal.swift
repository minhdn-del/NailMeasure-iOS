import SwiftUI

enum Paper {
    static let page = Color(red:1,green:0.966,blue:0.934)
    static let ink = Color(red:0.235,green:0.098,blue:0.148)
    static let berry = Color(red:0.56,green:0.14,blue:0.245)
    static let muted = Color(red:0.43,green:0.30,blue:0.32)
    static func size(_ width: Double) -> String {
        width == width.rounded() ? "\(Int(width)) mm" : "\(decimalMM(width)) mm"
    }
    static func date(_ date: Date) -> String {
        date.formatted(.dateTime.day(.twoDigits).month(.twoDigits).year().locale(Locale(identifier:"vi_VN")))
    }
}

struct BookCover: View {
    let caption: String
    var body: some View {
        Image("Journal").resizable().scaledToFit()
            .overlay(alignment:.leading) {
                VStack(alignment:.leading,spacing:5) {
                    Image(systemName:"sparkles").font(.footnote).foregroundStyle(Color.peach)
                    Text("Sổ móng").font(.system(.title,design:.serif,weight:.semibold))
                    Text(caption).font(.footnote).foregroundStyle(Color.petal)
                }.lineLimit(1).minimumScaleFactor(0.65).padding(.leading,22)
                    .frame(maxWidth:164,alignment:.leading)
            }
            .foregroundStyle(.white).clipShape(RoundedRectangle(cornerRadius:21))
            .overlay(RoundedRectangle(cornerRadius:16).inset(by:6)
                .stroke(Color.peach.opacity(0.46),style:StrokeStyle(lineWidth:0.75,dash:[3,3])))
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

struct TipLine: View {
    let item: Alignment
    let estimate: NailSizingEngine.Estimate?
    let width: Double?
    let review: Bool
    var expanded: Bool? = nil
    var body: some View {
        HStack(spacing:8) {
            PaintedTip(width:width).frame(width:32,height:45)
            VStack(alignment:.leading,spacing:3) {
                HStack(spacing:4) {
                    Text(fingerNames[item.target%5]).font(.headline)
                    if review {
                        Image(systemName:"exclamationmark.triangle.fill").font(.caption)
                            .foregroundStyle(Paper.berry).accessibilityLabel("Cần xem lại")
                    }
                }
                if let estimate {
                    Text("Cung \(decimalMM(estimate.arc)) mm").font(.footnote).foregroundStyle(Paper.muted)
                } else { Text("Chưa đo").font(.footnote).foregroundStyle(Paper.muted) }
            }
            Spacer(minLength:1)
            if let estimate {
                VStack(alignment:.trailing,spacing:2) {
                    Text(estimate.code.map { "Mã " + $0 } ?? "Ngoài bảng")
                        .font(.system(.headline,design:.serif,weight:.bold)).foregroundStyle(Paper.berry)
                    if let width { Text("Tip " + Paper.size(width)).font(.footnote).foregroundStyle(Paper.muted) }
                }
            }
            if let expanded {
                Image(systemName:expanded ? "chevron.up" : "chevron.down")
                    .font(.caption.bold()).foregroundStyle(Paper.muted)
            }
        }
        .fontDesign(.rounded).monospacedDigit().multilineTextAlignment(.leading)
        .foregroundStyle(Paper.ink).frame(minHeight:57).contentShape(Rectangle())
        .accessibilityElement(children:.combine)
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
                    BookCover(caption:name)
                    Text("Mã là cỡ của móng giả. Mỗi hãng có thể dùng bảng cỡ khác nhau.")
                        .font(.subheadline).foregroundStyle(Color.petal)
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
                    Text("Ứng dụng cộng \(mm(buffer)) mm vào cung ước tính rồi chọn tip nhỏ nhất đủ rộng. Hình minh họa cho thấy sự khác nhau giữa các cỡ. Hãy thử tip thật trước khi chọn.")
                        .font(.subheadline).foregroundStyle(.secondary)
                }.multilineTextAlignment(.center).padding(.horizontal,16).padding(.vertical,12)
            }
            .background(StudioBackground()).navigationTitle("Bảng mã tip").navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("Xong") { dismiss() }.accessibilityIdentifier("closeTipChart") }
            .sensoryFeedback(.selection,trigger:choice) { _,_ in haptics }
            .onAppear { if widths[choice] == nil { choice = codes.first ?? "" } }
        }.preferredColorScheme(.dark)
    }
}

struct JournalPreview: View {
    let session: SizingSession
    let widths: [String:Double]
    var body: some View {
        JournalPaper {
            HStack {
                Text(session.mode.title).font(.system(.title3,design:.serif,weight:.semibold))
                Spacer()
                Image(systemName:"chevron.right").foregroundStyle(Paper.berry)
            }
            Text(session.date.formatted(date:.abbreviated,time:.shortened)).font(.footnote).foregroundStyle(Paper.muted)
            if !session.mode.trial {
                ForEach(0...1,id:\.self) { hand in
                    let rows = session.rows.filter { $0.target/5 == hand }
                    if !rows.isEmpty {
                        HStack {
                            if session.mode == .both { Text(hand == 0 ? "Trái" : "Phải").font(.caption.bold()) }
                            ForEach(rows,id:\.slot) { row in
                                let code = session.estimates[row.target]?.code
                                VStack(spacing:2) {
                                    PaintedTip(width:code.flatMap { widths[$0] }).frame(width:28,height:38)
                                    Text(code ?? "–").font(.footnote.bold()).foregroundStyle(Paper.berry)
                                }.frame(maxWidth:.infinity)
                            }
                        }.padding(.top,8)
                    }
                }
                Text("Mã tip từ ngón cái đến ngón út").font(.caption).foregroundStyle(Paper.muted).padding(.top,5)
            }
        }.accessibilityElement(children:.combine)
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
