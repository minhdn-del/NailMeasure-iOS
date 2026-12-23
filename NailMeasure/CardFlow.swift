import SwiftUI

struct CardFlow: View {
    @ObservedObject var service: PhysicalDisplayService
    let engine: NailSizingEngine
    @Environment(\.dismiss) private var dismiss
    @State private var left = true
    @State private var photo: CardPhoto?
    @State private var camera = false
    @State private var sessionID = UUID()

    var body: some View {
        NavigationStack {
            Group {
                if let photo {
                    CardSession(service:service,engine:engine,photo:photo,left:left,
                        retake:{ self.photo = nil }, shoot:{ camera = true }, close:{ dismiss() }).id(sessionID)
                } else {
                    CardStart(left:$left,accept:{ photo = $0 },launch:{ camera = true })
                        .navigationTitle("Đo bằng thẻ")
                        .toolbar {
                            ToolbarItem(placement:.cancellationAction) { Button("Đóng") { dismiss() } }
                        }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .background(Color.nailInk.ignoresSafeArea())
        }
        .fullScreenCover(isPresented:$camera) {
            GuidedCardCamera(left:left) { result in
                if let result {
                    sessionID = UUID()
                    photo = result
                }
                camera = false
            }
        }
        .preferredColorScheme(.dark).tint(.nailMint)
    }
}

private struct CardSession: View {
    @ObservedObject var service: PhysicalDisplayService
    let engine: NailSizingEngine
    let photo: CardPhoto
    let left: Bool
    let retake, shoot, close: () -> Void
    private enum Step { case card, edges, polish, results }
    @State private var step = Step.card
    @State private var id = UUID()
    @State private var corners = [Point]()
    @State private var confirmed = [Point]()
    @State private var suggestions = [Proposal?](repeating:nil,count:4)
    @State private var segments = [[Point]](repeating:[],count:4)
    @State private var index = 0
    @State private var selected = 0
    @State private var reviewed = Set<Int>()
    @State private var original = [Proposal?](repeating:nil,count:4)
    @State private var arch = Arch.normal
    @State private var shade = Polish.natural
    @State private var strength = 0.8
    @State private var stretch = 1.0
    @State private var thumb: CardThumb?
    @State private var showThumb = false
    @State private var saved = false
    @State private var saveFailed = false
    @State private var askDiscard = false
    @State private var discardToStart = false

    private var order: [Int] { CardPlane.order(left:left) }
    private var plane: CardPlane? { CardPlane(corners,aspect: photo.aspect) }
    private var top: Double { min(0.72, corners.map(\.y).max() ?? 0) }
    private var usingCard: Bool { step == .card }
    private var marks: Binding<[Point]> {
        if usingCard { return $corners }
        let slot = index
        return Binding(get:{ segments[slot] },set:{ points in
            segments[slot] = points
            reviewed.remove(slot)
        })
    }
    private var nextReview: Int? {
        segments.indices.first { $0 != index && (!reviewed.contains($0) || plane?.span(segments[$0]) == nil) }
    }
    private var confirmText: String {
        if usingCard { return "Xác nhận thẻ chuẩn" }
        if let next = nextReview { return "Xác nhận · Ngón " + fingerNames[order[next]].lowercased() }
        return "Xác nhận cả 4 ngón"
    }
    private var labels: [String] { usingCard ? ["Trên trái","Trên phải","Dưới phải","Dưới trái"] : ["Mép trái","Mép phải"] }
    private var title: String {
        switch step {
        case .card: return "1 · Kiểm tra thẻ"
        case .edges: return "2 · Căn mép móng"
        case .polish: return "3 · Thử màu"
        case .results: return "Kết quả ảnh"
        }
    }
    private var record: CardRecord? {
        guard let widths = plane?.widths(segments) else { return nil }
        return CardRecord(id:id,left:left,widths:widths,thumb:thumb,arch:arch,
                          shade:shade == .natural ? nil : shade.rawValue,engine:engine,simulated:photo.simulated)
    }

    var body: some View {
        ScrollView {
            VStack(spacing:12) {
                if photo.simulated { Text("Ảnh mô phỏng").font(.caption.bold()).foregroundStyle(.yellow) }
                switch step {
                case .card, .edges: editor
                case .polish: palette
                case .results:
                    if let record {
                        CardSummary(record:record)
                        resultOptions
                    }
                }
            }.padding(.horizontal,18).padding(.vertical,8)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge:.bottom) { actionBar }
        .navigationTitle(title)
        .toolbar {
            ToolbarItem(placement:.topBarLeading) {
                Button(action:back) {
                    Image(systemName:"chevron.left").frame(width:36,height:44)
                }.accessibilityLabel(usingCard ? "Chọn ảnh khác" : "Quay lại").accessibilityIdentifier("cardBack")
            }
            ToolbarItem(placement:.topBarTrailing) {
                Button("Đóng") { leave(start:false) }.accessibilityIdentifier("closeCard")
            }
        }
        .onAppear { if corners.isEmpty && usingCard { corners = photo.corners } }
        .onChange(of:segments) { _,_ in saved = false }
        .onChange(of:corners) { _,_ in saved = false }
        .confirmationDialog("Bỏ lượt đo chưa lưu?",isPresented:$askDiscard,titleVisibility:.visible) {
            Button("Bỏ lượt đo",role:.destructive) { if discardToStart { retake() } else { close() } }
            Button("Tiếp tục căn",role:.cancel) {}
        }
        .alert("Không lưu được hồ sơ",isPresented:$saveFailed) {
            Button("Đóng") {}
        } message: { Text("Dữ liệu cũ được giữ lại. Bạn có thể sao chép kết quả.") }
        .fullScreenCover(isPresented:$showThumb) {
            if let unit = service.display?.pointsPerMM {
                NailSizerScreen(service:service,mode:left ? .left : .right,slot:0,unit:unit,
                    initial:thumb?.opening ?? engine.fingers[0].start,previous:nil,
                    cancel:{showThumb = false},back:nil,engine:engine,record:{ width,_,_,_,eye,_,_ in
                        if let width { thumb = CardThumb(opening:width,eye:eye); saved = false }
                        showThumb = false
                    },singleThumb:true)
            } else {
                Button("Cần kiểm thước trước · Quay lại") { showThumb = false }
            }
        }
    }

    @ViewBuilder private var editor: some View {
        if usingCard {
            Text("Thẻ ID-1 · 85,60 × 53,98 mm").font(.headline)
        } else {
            HStack(spacing:5) {
                ForEach(0..<4,id:\.self) { j in
                    let span = plane?.span(segments[j])
                    let checked = reviewed.contains(j) && span != nil
                    Button {
                        index = j
                        selected = min(segments[j].count,1)
                    } label: {
                        VStack(spacing:3) {
                            Text(fingerNames[order[j]]).font(.subheadline.bold())
                            HStack(spacing:3) {
                                Image(systemName:checked ? "checkmark.circle.fill" : "circle.dashed")
                                Text(span.map { decimalMM($0) } ?? "—").monospacedDigit()
                            }.font(.caption)
                        }
                        .frame(maxWidth:.infinity,minHeight:54)
                        .foregroundStyle(index == j ? Color.nailInk : (checked ? Color.nailMint : .white))
                        .background(index == j ? Color.nailMint : Color.white.opacity(0.09),in:RoundedRectangle(cornerRadius:14))
                    }.accessibilityIdentifier("reviewFinger\(j)")
                        .accessibilityAddTraits(index == j ? .isSelected : [])
                }
            }
        }
        CardEditor(photo:photo,top:usingCard ? 0 : top,
            others:usingCard ? [] : segments.indices.filter { $0 != index }.map { segments[$0] },
            count:labels.count,points:marks,selection:$selected)
            .frame(maxHeight:usingCard ? 350 : 300)
            .id(usingCard ? -1 : index)
        if !usingCard {
            let name = fingerNames[order[index]].lowercased()
            let value = plane?.span(segments[index]).map { decimalMM($0) + " mm" } ?? "—"
            Text("Ngón \(name) \(left ? "trái" : "phải") · \(value)")
                .font(.headline.monospacedDigit()).accessibilityIdentifier("cardWidth")
        }
        Text(instruction).font(.subheadline).foregroundStyle(invalid ? Color.yellow : .secondary)
            .multilineTextAlignment(.center).fixedSize(horizontal:false,vertical:true)
        HStack(spacing:4) {
            ForEach(labels.indices,id:\.self) { i in
                Button(labels[i]) { selected = i }
                    .font(.footnote.bold()).frame(maxWidth:.infinity,minHeight:44)
                    .background(i == selected ? Color.nailMint.opacity(0.18) : Color.white.opacity(0.06),
                                in:RoundedRectangle(cornerRadius:12))
                    .disabled(i > marks.wrappedValue.count)
            }
        }
        HStack(spacing:6) {
            Button("Đặt lại") {
                if !usingCard { suggestions[index] = nil }
                marks.wrappedValue = []
                selected = 0
                saved = false
            }
                .frame(minHeight:44).accessibilityIdentifier("clearMarks")
            Spacer(minLength:0)
            move("arrow.left",-1,0)
            move("arrow.up",0,-1)
            move("arrow.down",0,1)
            move("arrow.right",1,0)
        }
        HStack(spacing:16) {
            if usingCard && !photo.corners.isEmpty && photo.corners != corners {
                Button("Góc gợi ý") { corners = photo.corners; selected = 0 }
                    .accessibilityIdentifier("restoreCorners")
            } else if !usingCard, let p = original[index] {
                Button("Mép gợi ý") {
                    suggestions[index] = p
                    marks.wrappedValue = [p.marks.left,p.marks.right]
                    selected = 0
                }.accessibilityIdentifier("restoreEdges")
            }
            if usingCard && confirmed.isEmpty {
                Button { shoot() } label: { Label("Chụp lại",systemImage:"camera.rotate") }
                    .frame(minHeight:44).accessibilityIdentifier("retakeCard")
            }
            Button("Chọn ảnh khác") { leave(start:true) }.frame(minHeight:44)
        }.font(.subheadline)
    }

    private func move(_ symbol: String, _ x: Double, _ y: Double) -> some View {
        Button {
            guard marks.wrappedValue.indices.contains(selected) else { return }
            let step = 1.0 / photo.image.size.width
            let delta = Point(x*step, y*step*photo.aspect)
            marks.wrappedValue[selected] = (marks.wrappedValue[selected]+delta).clamped
            saved = false
        } label: {
            Image(systemName:symbol).frame(width:44,height:44).background(.white.opacity(0.08),in:Circle())
        }.disabled(!marks.wrappedValue.indices.contains(selected)).accessibilityIdentifier("card-"+symbol)
    }

    private var invalid: Bool { marks.wrappedValue.count == labels.count && !ready }
    private var ready: Bool {
        if usingCard { return !photo.multiple && plane != nil && (corners.map(\.y).max() ?? 1) < 0.72 }
        guard let plane, plane.span(segments[index]) != nil else { return false }
        return nextReview != nil || plane.widths(segments) != nil
    }
    private var instruction: String {
        let placed = marks.wrappedValue.count
        if photo.multiple && usingCard { return "Ảnh có nhiều bàn tay. Hãy chụp lại từng tay để tránh nhầm ngón." }
        if placed < labels.count {
            let next = labels[placed].lowercased()
            return usingCard ? "Chạm góc \(next) của thẻ. Đặt bốn góc theo chiều kim đồng hồ." :
                "Chạm \(next) ở chỗ rộng nhất của móng đang chọn. Tránh mép da."
        }
        if usingCard {
            return ready ? "Kiểm tra đúng thẻ chuẩn. Kéo bốn điểm đến giao của các cạnh, kể cả khi góc thẻ bo tròn." :
                "Thẻ quá nhỏ, nghiêng, đặt quá thấp hoặc sai tỉ lệ. Chỉnh lại góc hoặc chụp lại."
        }
        if plane?.span(segments[index]) == nil {
            return "Đặt hai mép từ trái sang phải, bên dưới thẻ. Kiểm tra bề ngang trong khoảng 5–22 mm."
        }
        if !ready { return "Các ngón trùng hoặc sai thứ tự. Quay lại kiểm tra lần lượt từ trái sang phải." }
        if !reviewed.contains(index) {
            switch photo.warnings[order[index]] {
            case .light: return "Móng hơi tối. Kiểm tra hai đầu vạch hoặc chụp lại với đèn."
            case .glare: return "Móng bị lóa. Tránh vùng phản sáng khi chọn mép."
            case .focus, .closer: return "Viền chưa rõ. Kiểm tra hai mép hoặc chụp gần hơn."
            default: return "Kiểm tra ngón đang chọn. Kéo hai mốc đến phần rộng nhất của móng."
            }
        }
        return nextReview == nil ? "Kiểm tra bốn vạch. Chạm tên ngón để sửa hoặc xác nhận cả bốn." :
            "Chọn ngón có vòng nét đứt để kiểm tra hai mép."
    }

    @ViewBuilder private var palette: some View {
        Text(shade == .natural ? "Chạm màu để thử" : shade.rawValue).font(.title2.bold())
        PolishPreview(photo:photo,top:top,segments:segments,suggestions:suggestions,shade:shade,strength:strength,stretch:stretch)
            .frame(maxHeight:256)
        HStack(spacing:2) {
            ForEach(Polish.allCases,id:\.self) { tone in
                Button { shade = tone; saved = false } label: {
                    Circle().fill(tone.color).frame(width:36,height:36)
                        .overlay { if tone == .natural { Image(systemName:"slash.circle").foregroundStyle(.white) } }
                        .overlay { Circle().stroke(shade == tone ? Color.white : Color.clear,lineWidth:2).padding(-3) }
                        .frame(maxWidth:.infinity,minHeight:48)
                }
                .accessibilityLabel(tone.rawValue).accessibilityIdentifier("polish-\(tone.rawValue)")
                .accessibilityAddTraits(shade == tone ? .isSelected : [])
            }
        }
        if shade != .natural {
            HStack { Text("Độ đậm"); Slider(value:$strength,in:0.3...1).accessibilityLabel("Độ đậm") }
            HStack { Text("Dài vùng tô"); Slider(value:$stretch,in:0.7...1.4).accessibilityLabel("Dài vùng tô") }
        }
        Text("Màu minh họa theo viền nhận diện. Móng đặt tay dùng hình bo tròn. Vùng tô không làm đổi số đo.")
            .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
        Text("Độ cong chung").font(.headline)
        Picker("Độ cong chung",selection:$arch) {
            ForEach(Arch.allCases,id:\.self) { a in Text(a.title).tag(a) }
        }.pickerStyle(.segmented).onChange(of:arch) { _,_ in saved = false }
        Text("Chọn vòm khi nhìn từ đầu ngón. Có thể giữ mức tự nhiên nếu chưa rõ.")
            .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
    }

    @ViewBuilder private var resultOptions: some View {
        if service.display?.pointsPerMM != nil {
            Button(thumb == nil ? "Đo thêm ngón cái trên kính" : "Đo lại ngón cái trên kính") { showThumb = true }
                .frame(minHeight:44).accessibilityIdentifier("addCardThumb")
        } else { Text("Kiểm thước ở màn hình chính nếu muốn đo thêm ngón cái.").font(.footnote) }
        Button("Sửa mép móng") {
            step = .edges
            selected = 0
            index = 0
        }.frame(minHeight:44).accessibilityIdentifier("editCardEdges")
        Button("Đo tay khác") { leave(start:true) }.frame(minHeight:44).accessibilityIdentifier("anotherHand")
    }

    private var actionBar: some View {
        Group {
            switch step {
            case .card, .edges:
                Button(confirmText) { advance() }
                    .disabled(!ready).accessibilityIdentifier("acceptMarks")
            case .polish:
                Button("Xem kết quả") { step = .results }.accessibilityIdentifier("cardResults")
            case .results:
                Button(saved ? "Đã lưu hồ sơ" : "Lưu hồ sơ ảnh") {
                    guard let record else { return }
                    do { try CardStore().save(record); saved = true }
                    catch { saveFailed = true }
                }.disabled(saved || record == nil).accessibilityIdentifier("saveCard")
            }
        }.buttonStyle(MintButton()).padding(.horizontal,18).padding(.vertical,8).background(.regularMaterial)
    }

    private func advance() {
        guard ready else { return }
        if usingCard, let plane {
            if confirmed != corners {
                confirmed = corners
                original = plane.suggestions(photo.proposals,left:left)
                suggestions = original
                segments = suggestions.map { proposal in
                    if let p = proposal { return [p.marks.left,p.marks.right] }
                    return []
                }
                reviewed = []
                if corners == photo.corners, plane.widths(segments) != nil {
                    for i in segments.indices where suggestions[i]?.finger == order[i] &&
                        photo.verified.contains(order[i]) && photo.warnings[order[i]] == nil {
                        reviewed.insert(i)
                    }
                }
                saved = false
            }
            step = .edges
            index = segments.indices.first { !reviewed.contains($0) } ?? 0
        } else {
            reviewed.insert(index)
            if let next = nextReview { index = next }
            else if plane?.widths(segments) != nil { step = .polish }
        }
        selected = min(marks.wrappedValue.count,labels.count-1)
    }
    private func back() {
        switch step {
        case .card: leave(start:true)
        case .edges:
            step = .card
        case .polish: step = .edges
        case .results: step = .polish
        }
        selected = 0
    }
    private func leave(start: Bool) {
        if !saved && !confirmed.isEmpty {
            discardToStart = start
            askDiscard = true
        } else if start { retake() }
        else { close() }
    }
}
