import SwiftUI

struct Choice: Identifiable {
    let id = UUID()
    let anchor: Point
    var proposal: Proposal?
    var number: Int?
    var previous: Marks?
    var named: Int?
}

struct Overview: View {
    let shot: Capture
    @ObservedObject var log: Logbook
    let step: ShotStep
    let sessionStart: Date
    var hand: Int { step.hand }
    let retake: () -> Void
    let advance: () -> Void
    @State private var confirmSkip = false
    @State private var choice: Choice?
    @State private var saved: [Int:Marks] = [:]
    @State private var renamed: [Int:Int] = [:]
    @State private var manualCount = 0
    private var stored: Set<Int> {
        Set(log.entries.filter { $0.hand == hand && $0.date >= sessionStart }.map(\.finger))
    }
    private var remaining: [Int] { step.fingers.filter { !stored.contains($0) } }
    private var actionTitle: String {
        if let next = step.next { return "Tiếp · " + next.title }
        return "Xem kết quả"
    }
    private func identity(_ i: Int) -> Int? {
        if let f = renamed[i] { return f }
        if let f = shot.proposals[i].finger { return f }
        return step.thumb && shot.proposals.count == 1 ? 0 : nil
    }
    // Only offer a single confirmation if every expected nail is unambiguously named.
    private var batch: [Entry] {
        guard !remaining.isEmpty, shot.proposals.count == step.fingers.count else { return [] }
        var items = [Entry]()
        for f in remaining {
            let indices = shot.proposals.indices.filter { identity($0) == f }
            guard indices.count == 1, let i = indices.first,
                  let r = try? shot.grid.read(shot.proposals[i].marks) else { return [] }
            items.append(Entry(hand:hand,finger:f,method:"Tự động",width:r.width,length:r.length,
                initialWidth:r.width,initialLength:r.length,refWidth:nil,refLength:nil,
                distance:r.distance,spread:r.spread,samples:r.samples,filtered:r.filtered,depth:r.source.rawValue))
        }
        return items
    }
    func label(_ i: Int) -> String {
        if let f = identity(i) { return fingerNames[f] }
        return "Móng \(i+1)"
    }
    func open(_ i: Int) {
        let p = shot.proposals[i]
        choice = Choice(anchor:p.marks.center, proposal:p, number:i, previous:saved[i], named:identity(i))
    }
    var body: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:14) {
                Text("Chạm vào móng cần kiểm tra. Nếu thiếu, chạm giữa móng để tự đặt mốc.")
                    .foregroundStyle(.secondary).font(.subheadline)
                GeometryReader { proxy in
                    let w = proxy.size.width, h = proxy.size.height
                    ZStack(alignment:.topLeading) {
                        Image(uiImage:shot.image).resizable().frame(width:w,height:h)
                        ForEach(shot.proposals.indices,id:\.self) { i in
                            let p = shot.proposals[i]
                            let m = saved[i] ?? p.marks
                            Path { path in
                                path.addLines(p.outline.map { CGPoint(x:$0.x*w,y:$0.y*h) })
                                path.closeSubpath()
                            }.stroke(.white.opacity(0.85),lineWidth:1)
                            Path { path in
                                path.move(to: CGPoint(x:m.left.x*w,y:m.left.y*h))
                                path.addLine(to: CGPoint(x:m.right.x*w,y:m.right.y*h))
                            }.stroke(.mint,lineWidth:2).shadow(radius:1)
                            Text(saved[i] == nil ? "\(i+1)" : "✓")
                                .font(.caption.bold()).foregroundStyle(.white)
                                .frame(width:23,height:23).background(.black.opacity(0.75),in:Circle())
                                .position(x:m.center.x*w, y:min(h-13,m.base.y*h+14))
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius:18))
                    .contentShape(Rectangle())
                    .onTapGesture { loc in
                        let p = Point(loc.x/w,loc.y/h)
                        func distance(_ i: Int) -> Double {
                            let m = shot.proposals[i].marks
                            let d = m.center - p
                            let b = m.base - p
                            return min(hypot(d.x*w,d.y*h),hypot(b.x*w,b.y*h+14))
                        }
                        if let i = shot.proposals.indices.min(by: {distance($0)<distance($1)}), distance(i) < 18 {
                            open(i)
                        } else { choice = Choice(anchor:p,named:step.thumb ? 0 : nil) }
                    }
                }.aspectRatio(shot.aspect,contentMode:.fit)
                if shot.proposals.isEmpty {
                    Text(shot.modelError ? "Không chạy được mô hình. Chạm ảnh để đo bằng bốn mốc." :
                            "Chưa tìm thấy viền rõ. Chạm giữa móng trên ảnh để đo thủ công.")
                        .font(.callout).foregroundStyle(.secondary)
                }
                ForEach(shot.proposals.indices,id:\.self) { i in
                    Button { open(i) } label: {
                        HStack {
                            Text("\(i+1)").font(.subheadline.bold()).frame(width:30,height:30).background(.quaternary,in:Circle())
                            Text(label(i)).fontWeight(.medium)
                            Spacer()
                            if let r = try? shot.grid.read(saved[i] ?? shot.proposals[i].marks) {
                                Text("\(mm(r.width)) × \(mm(r.length))").monospacedDigit()
                            } else { Text("Kiểm tra mốc").font(.footnote).foregroundStyle(.orange) }
                            Image(systemName:saved[i] == nil ? "chevron.right" : "checkmark.circle.fill")
                        }.frame(minHeight:46)
                    }
                    Divider()
                }
                if manualCount > 0 { Text("Đã lưu \(manualCount) lần đo thủ công.").font(.footnote) }
                Text("Ngang thẳng × dài, đơn vị mm. Đối chiếu viền và tên từng ngón trước khi lưu.").font(.footnote).foregroundStyle(.secondary)
            }.padding(.horizontal).padding(.bottom)
        }
        .safeAreaInset(edge:.bottom,spacing:0) {
            VStack(spacing:8) {
                let items = batch
                Text(remaining.isEmpty ? "Đã lưu đủ bước này" :
                        "Chưa lưu: " + remaining.map {fingerNames[$0].lowercased()}.joined(separator:", "))
                    .font(.footnote).foregroundStyle(.secondary)
                if !items.isEmpty {
                    Button {
                        if log.save(items + log.entries) { advance() }
                    } label: {
                        Text(step.next == nil ? "Lưu và xem kết quả" : "Lưu \(items.count) móng và tiếp")
                            .frame(maxWidth:.infinity,minHeight:34)
                    }.buttonStyle(StudioButton())
                } else {
                    Button {
                        if remaining.isEmpty { advance() } else { confirmSkip = true }
                    } label: {
                        Text(actionTitle).frame(maxWidth:.infinity,minHeight:34)
                    }.buttonStyle(StudioButton())
                }
            }.padding(.horizontal).padding(.vertical,8).background(.regularMaterial)
        }
        .confirmationDialog("Còn \(remaining.count) móng chưa lưu. Chuyển bước sẽ bỏ ảnh này.",
                            isPresented:$confirmSkip,titleVisibility:.visible) {
            Button("Chuyển bước, đo bổ sung sau",role:.destructive,action:advance)
            Button("Ở lại kiểm tra",role:.cancel) {}
        }
        .navigationTitle(step.title).navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement:.topBarLeading) { Button("Chụp lại",action:retake) } }
        .sheet(item:$choice) { c in
            Editor(shot:shot,choice:c,hand:hand) { entry, marks in
                if log.save([entry]+log.entries) {
                    if let i = c.number { saved[i] = marks; renamed[i] = entry.finger }
                    else { manualCount += 1 }
                    return true
                }
                return false
            }
        }
    }
}

struct Editor: View {
    let shot: Capture
    let choice: Choice
    let hand: Int
    var fixedDigit = false
    let onSave: (Entry,Marks) -> Bool
    @Environment(\.dismiss) private var dismiss
    @State private var points: [Point?] = Array(repeating:nil,count:4)
    @State private var active = 0
    @State private var finger = -1
    @State private var refW = ""
    @State private var refL = ""
    @State private var zoom = 1.0
    @State private var dragging: Int?
    @State private var failure = false
    @State private var details = false
    @FocusState private var keyboard: Bool
    let titles = ["Mép trái","Mép phải","Đầu","Gốc"]

    private var initial: [Point?] {
        (choice.previous ?? choice.proposal?.marks)?.points.map { Optional($0) } ?? Array(repeating:nil,count:4)
    }

    var marks: Marks? {
        guard let a = points[0], let b = points[1], let c = points[2], let d = points[3] else { return nil }
        return Marks(left:a,right:b,tip:c,base:d)
    }

    var crop: CGRect {
        let size = shot.image.size
        let auto = choice.proposal?.marks
        let target = auto.map { max(($0.right-$0.left).length, ($0.tip-$0.base).length/shot.aspect)*2.1 } ?? 0.19
        let side = min(size.width, max(0.12,target) * size.width * zoom)
        let x = max(0,min(choice.anchor.x*size.width-side/2,size.width-side))
        let y = max(0,min(choice.anchor.y*size.height-side/2,size.height-side))
        return CGRect(x:x,y:y,width:side,height:side).integral
    }

    func editorSquare(_ side: Double) -> some View {
        let rect = crop
        let size = shot.image.size
        func local(_ p: Point) -> CGPoint {
            CGPoint(x:(p.x*size.width-rect.minX)*side/rect.width,
                    y:(p.y*size.height-rect.minY)*side/rect.height)
        }
        func nearest(_ start: CGPoint) -> Int? {
            var candidate: Int?
            var distance = 25.0
            for i in 0..<4 {
                guard let p = points[i] else { continue }
                let q = local(p)
                let d = hypot(start.x-q.x,start.y-q.y)
                if d < distance { candidate = i; distance = d }
            }
            return candidate
        }
        return ZStack(alignment:.topLeading) {
            if let cg = shot.image.cgImage?.cropping(to:rect) {
                Image(decorative:cg,scale:1).resizable().frame(width:side,height:side)
            }
            ForEach([0,2],id:\.self) { i in
                if let a = points[i], let b = points[i+1] {
                    Path { line in line.move(to:local(a));line.addLine(to:local(b)) }
                        .stroke(i == 0 ? Color.mint : Color.yellow,style:StrokeStyle(lineWidth:2,dash:[5,3])).shadow(radius:1)
                }
            }
            ForEach(0..<4,id:\.self) { i in
                if let p = points[i] {
                    let q = local(p)
                    ZStack {
                        Circle().stroke(.black.opacity(0.7),lineWidth:5)
                        Circle().stroke(i < 2 ? Color.mint : Color.yellow, lineWidth:2)
                        Circle().fill(.white).frame(width:3,height:3)
                    }.frame(width:active == i ? 24:16,height:active == i ? 24:16).position(q)
                }
            }
        }
        .frame(width:side,height:side).clipShape(RoundedRectangle(cornerRadius:18))
        .contentShape(Rectangle())
        .highPriorityGesture(DragGesture(minimumDistance:0).onChanged { value in
            keyboard = false
            let i = dragging ?? nearest(value.startLocation) ?? active
            dragging = i
            active = i
            let p = value.location
            points[i] = Point((rect.minX+max(0,min(1,p.x/side))*rect.width)/size.width,
                              (rect.minY+max(0,min(1,p.y/side))*rect.height)/size.height).clamped
        }.onEnded { _ in
            dragging = nil
            if let i = points.firstIndex(where:{$0 == nil}) { active = i }
        })
    }
    private var result: Reading? {
        guard let marks else { return nil }
        return try? shot.grid.read(marks)
    }
    private var issue: String? {
        guard let m = marks else { return "Chạm để đặt mốc \(titles[active].lowercased())." }
        do { _ = try shot.grid.read(m) }
        catch let e as MeasurementError { return e.rawValue }
        catch { return "Không thể đo. Hãy chụp lại." }
        return nil
    }
    private var invalidRef: Bool {
        (!refW.isEmpty && reference(refW) == nil) || (!refL.isEmpty && reference(refL) == nil)
    }
    private func save() {
        guard let marks, let r = result, finger >= 0, !invalidRef else { return }
        let auto = choice.proposal.flatMap { try? shot.grid.read($0.marks) }
        let method = fixedDigit ? "Ảnh quét đã xác nhận" : choice.proposal == nil ? "Thủ công" : (choice.proposal?.marks == marks ? "Tự động" : "Đã chỉnh")
        let item = Entry(hand:hand,finger:finger,method:method,width:r.width,length:r.length,
                         initialWidth:auto?.width,initialLength:auto?.length,refWidth:reference(refW),refLength:reference(refL),
                         distance:r.distance,spread:r.spread,samples:r.samples,filtered:r.filtered,
                         depth:r.source.rawValue)
        if onSave(item,marks) { dismiss() } else { failure = true }
    }
    private var rulerFields: some View {
        HStack {
            TextField("Ngang (mm)",text:$refW).accessibilityLabel("Ngang theo thước")
            TextField("Dài (mm)",text:$refL).accessibilityLabel("Dài theo thước")
        }.textFieldStyle(.roundedBorder).keyboardType(.decimalPad).focused($keyboard)
    }
    private func source(_ r: Reading) -> String {
        "LiDAR · \(r.samples) điểm · cách \(mm(r.distance/10)) cm\(r.filtered ? " · đã lọc" : "")\(r.source == .nearby ? " · lấy ở da sát móng" : "")"
    }
    private func readingLabel(_ title: String,_ v: Double,_ ref: String) -> some View {
        VStack(alignment:.leading,spacing:3) {
            Text(title).font(.caption)
            Text("\(mm(v)) mm").font(.title3.bold()).monospacedDigit()
            if let standard = reference(ref) {
                Text("Lệch \(mm(abs(v-standard))) mm").font(.caption.bold()).foregroundStyle(.teal)
            }
        }.frame(maxWidth:.infinity,alignment:.leading)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment:.leading,spacing:13) {
                    HStack(spacing: 12) {
                        Manicure(hand: hand, fingers: finger < 0 ? [] : [finger])
                            .frame(width: 60, height: 70).accessibilityHidden(true)
                        Text(finger < 0 ? "Chọn ngón cần căn" : NailTarget(hand: hand, finger: finger).title)
                            .font(.headline)
                    }
                    if fixedDigit {
                        Text("Kéo bốn chấm về đúng mép móng rồi lưu.").font(.subheadline)
                    } else {
                        Picker("Chọn ngón",selection:$finger) {
                            Text("Chọn").tag(-1)
                            ForEach(0..<5,id:\.self) { i in Text(fingerNames[i]).tag(i) }
                        }.pickerStyle(.segmented)
                    }
                    GeometryReader { proxy in editorSquare(proxy.size.width) }.aspectRatio(1,contentMode:.fit)
                    Picker("Mốc",selection:$active) {
                        ForEach(0..<4,id:\.self) { i in Text(titles[i]).tag(i) }
                    }.pickerStyle(.segmented)
                    HStack {
                        Button(zoom == 1 ? "Xem rộng" : "Phóng to") { zoom = zoom == 1 ? 1.85 : 1 }
                        Spacer()
                        Button("Đặt lại") { points = initial; active = 0 }
                    }.font(.subheadline).frame(minHeight:30)
                    if let issue {
                        Text(issue).font(.callout).foregroundStyle(.orange)
                        if fixedDigit && marks != nil {
                            Button("Chụp lại") { dismiss() }.buttonStyle(.bordered).controlSize(.large)
                        }
                    } else if let r = result {
                        HStack {
                            readingLabel("Ngang thẳng",r.width,refW)
                            readingLabel("Dài",r.length,refL)
                        }
                        if fixedDigit {
                            Button("Lưu số đo",action:save).buttonStyle(StudioButton())
                                .disabled(finger < 0 || invalidRef).accessibilityIdentifier("saveScanPhoto")
                        } else {
                            Text(source(r)).font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                    if fixedDigit {
                        // Someone sizing their own nails needs the picture and two numbers.
                        // Where the scale came from and the ruler check are for testing the app.
                        DisclosureGroup("Chi tiết và đối chiếu với thước",isExpanded:$details) {
                            VStack(alignment:.leading,spacing:10) {
                                if let r = result { Text(source(r)).font(.footnote).foregroundStyle(.secondary) }
                                rulerFields
                                Text("Ngang đo ở chỗ rộng nhất. Dài đo từ đầu đến gốc lộ ra.")
                                    .font(.footnote).foregroundStyle(.secondary)
                            }.padding(.top,8)
                        }.font(.subheadline)
                    } else {
                        Divider()
                        Text("Đối chiếu với thước (tùy chọn)").font(.subheadline.bold())
                        rulerFields
                    }
                    if invalidRef { Text("Nhập số dương dưới 100 mm.").foregroundStyle(.red) }
                    if finger < 0 { Text("Chọn ngón ở phía trên để lưu.").font(.subheadline).foregroundStyle(.orange) }
                    if !fixedDigit {
                        Text("Kéo vòng tròn hoặc chọn tên mốc rồi chạm vào mép thật. Ngang đo ở chỗ rộng nhất. Dài đo từ đầu đến gốc lộ ra.").font(.footnote).foregroundStyle(.secondary)
                    }
                    if failure { Text("Không thể lưu. Kiểm tra dung lượng máy.").foregroundStyle(.red) }
                }.padding()
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(hand == 0 ? "Tay trái" : "Tay phải").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement:.cancellationAction) { Button(fixedDigit ? "Chụp lại" : "Đóng") { dismiss() } }
                ToolbarItem(placement:.confirmationAction) {
                    Button("Lưu",action:save).disabled(finger < 0 || result == nil || invalidRef)
                }
                ToolbarItem(placement:.keyboard) { Button("Xong") { keyboard = false } }
            }
            .onAppear { points = initial; finger = choice.named ?? choice.proposal?.finger ?? -1 }
        }
    }
}
