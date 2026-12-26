import SwiftUI

extension SizingIssue {
    var text: String {
        switch self {
        case .missing: return "Chưa đo"
        case .readings(let gap): return "Hai lượt lệch \(decimalMM(gap))"
        case .reference(let error): return "Lệch đối chứng \(Paper.signed(error))"
        case .hands(let gap): return "Lệch tay kia \(decimalMM(gap))"
        case .thumb: return "Cái không rộng hơn giữa"
        case .pinky: return "Út không hẹp hơn áp út"
        case .outside: return "Cỡ ít gặp"
        case .uncharted: return "Không có tip đủ rộng"
        case .eye: return "Chưa bắt được mắt"
        case .boundary(let code): return code.map { "Sát ranh mã \($0)" } ?? "Sát ranh cuối bảng"
        }
    }
}

extension SizingSession {
    func mark(_ slot: Int) -> FingerMark? {
        guard !readings(slot).isEmpty else { return nil }
        // Agreement between readings never outranks a physical reference.
        if settled(slot) { return referenceNeedsReview(mode.targets[slot]) ? .check : .settled }
        return needsCheck(slot) ? .check : nil
    }
    func setLabel(_ hand: Int) -> String {
        let items = (0..<5).compactMap { estimates[hand*5+$0] }
        guard items.count == 5 else { return "" }
        guard items.allSatisfy({ $0.code != nil }) else { return "Ngoài bảng" }
        return sets[hand].map { "Bộ " + $0 } ?? "Chọn từng ngón"
    }
}

private struct ArchQueue: Identifiable {
    let id = UUID()
    let targets: [Int]
}

struct SizingResults: View {
    let session: SizingSession
    var engine: NailSizingEngine?
    // Only a running session shows whether it is stored and how to leave.
    var kept: SizingFlow.Kept?
    // The person has never chosen a curve, so ask once with larger drawings.
    var asking = false
    // The combined option goes straight on to the arch photos once the glass is done.
    var combined = false
    var archOffered: (() -> Void)?
    // The finger just measured again opens at once.
    var focus: Int?
    var close: (() -> Void)?
    var retry: (() -> Void)?
    var edit: ((Int) -> Void)?
    var check: (() -> Void)?
    var change: ((Arch, Int?) -> Void)?
    var profile: ((Int, Double, ArchLook?) -> Void)?
    var setReference: ((Int, Double?) -> Void)?
    var remove: (() -> Bool)?

    @State private var scanTarget: NailTarget?
    @State private var archRun: ArchQueue?
    @State private var offered = false
    @State private var referenceTarget: NailTarget?
    // During a field trial every reference is typed in one pass.
    @State private var referencing = false
    @AppStorage(TrialLog.key) private var trial = false
    @State private var expanded: Int?
    @State private var chosen = Leaf.both
    @State private var forward = true
    @State private var failed = false
    @State private var copied = false
    @State private var export: URL?
    @State private var chart = false
    @State private var share: SharePage?
    @State private var deleting = false
    @AppStorage("studio.haptics") private var haptics = true
    @Environment(\.accessibilityReduceMotion) private var reduced
    @Environment(\.dynamicTypeSize) private var type

    private enum Leaf: Int, CaseIterable {
        case both, left, right
        var title: String { ["Hai tay","Tay trái","Tay phải"][rawValue] }
    }
    private var page: Leaf {
        switch session.mode {
        case .left: return .left
        case .right: return .right
        default: return chosen
        }
    }
    private var widths: [String:Double] { session.widths(matching:engine) }
    private func tipWidth(_ target: Int) -> Double? { session.estimates[target]?.code.flatMap { widths[$0] } }
    // The drawing closest to the curve photographed for this finger.
    private func pictured(_ target: Int) -> Arch? {
        guard let engine, let alpha = session.profiles?[target],
              let level = engine.level(alpha:alpha,finger:target%5) else { return nil }
        return engine.nearest(level)
    }
    private var unsettled: [Int] { check == nil ? [] : session.unsettled }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(spacing:12) {
                    BookCover(caption:Paper.date(session.date) + " · " + Paper.time(session.date),slim:true)
                    // The tiles come before the numbers, so both hands and the bar that saves never push them
                    // out of sight. At the largest type they fill several rows and stay under the numbers.
                    if !type.isAccessibilitySize { tools }
                    if session.mode.trial { trials } else { journal }
                    if type.isAccessibilitySize { tools }
                    Text(session.mode.trial ? "Dao động = lần lớn nhất − lần nhỏ nhất, mm" : "Ước tính · Thử tip thật trước khi dán")
                        .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
                }.frame(maxWidth:490).padding(.horizontal,16).padding(.vertical,8).frame(maxWidth:.infinity)
            }
            .background(StudioBackground()).scrollBounceBehavior(.basedOnSize)
            .task(id:expanded) {
                guard let expanded else { return }
                // Let the details take their place first, then bring all of them into view.
                do { try await Task.sleep(for:.milliseconds(80)) } catch { return }
                withAnimation(reduced ? nil : .easeOut(duration:0.2)) { scroll.scrollTo(expanded) }
            }
        }
        .navigationTitle(session.mode.trial ? session.mode.title : "Hồ sơ móng").navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if remove != nil {
                ToolbarItem(placement:.topBarTrailing) {
                    Button { deleting = true } label: { Label("Xóa hồ sơ",systemImage:"trash") }
                        .accessibilityIdentifier("deleteRecord")
                }
            }
        }
        .safeAreaInset(edge:.bottom) { if let close { actions(close) } }
        .sheet(isPresented:$chart) { TipChart(widths:widths,buffer:session.buffer,name:session.chartName) }
        .sheet(item:$share) { page in ShareJournal(page:page) }
        .fullScreenCover(item:$scanTarget) { target in
            if let e = session.estimates[target.id] {
                CurvatureScanScreen(target:target.id,flat:e.flat,engine:engine) { ratio, look in profile?(target.id,ratio,look) }
            }
        }
        .fullScreenCover(item:$archRun) { run in
            ArchRun(targets:run.targets,flats:session.estimates.mapValues(\.flat),engine:engine) { target,ratio,look in
                profile?(target,ratio,look)
            }
        }
        .sheet(isPresented:$referencing) {
            ReferenceTable(targets:session.rows.map(\.target).filter { session.estimates[$0] != nil },
                           existing:session.references ?? [:]) { changes in
                for change in changes { setReference?(change.target,change.mm) }
            }
        }
        .sheet(item:$referenceTarget) { target in
            ReferenceArcScreen(target:target.id,existing:session.references?[target.id]) { value in
                setReference?(target.id,value)
            }
        }
        .confirmationDialog("Xóa hồ sơ này?",isPresented:$deleting,titleVisibility:.visible) {
            Button("Xóa",role:.destructive) { if remove?() == false { failed = true } }
        }
        .alert("Không thể ghi tệp",isPresented:$failed) {
            Button("Đóng") {}
        } message: { Text("Hãy sao chép kết quả để giữ lại. Lịch sử cũ vẫn được giữ nguyên.") }
        .sensoryFeedback(.selection,trigger:page) { _,_ in haptics }
        .sensoryFeedback(.selection,trigger:expanded) { _,open in haptics && open != nil }
        .onAppear {
            if combined, !offered, profile != nil, !unphotographed.isEmpty {
                offered = true
                archOffered?()
                archRun = ArchQueue(targets:unphotographed)
            }
            prepareExport()
            if let focus {
                chosen = session.mode.targets[focus] < 5 ? .left : .right
                expanded = focus
            }
        }
        .onChange(of:session.csv) { _,_ in copied = false; prepareExport() }
    }

    // MARK: Leaving, saving and the second look

    private func actions(_ close: @escaping () -> Void) -> some View {
        VStack(spacing:8) {
            switch kept {
            case .record?:
                Label("Đã lưu vào Sổ móng",systemImage:"checkmark.circle.fill")
                    .foregroundStyle(Color.nailMint).accessibilityIdentifier("savedMark")
            case .failed?:
                Button { retry?() } label: {
                    Label("Chưa lưu được · Thử lại",systemImage:"exclamationmark.arrow.triangle.2.circlepath").frame(minHeight:36)
                }.foregroundStyle(.orange).accessibilityIdentifier("retrySave")
            default: Text("Chưa có số đo để lưu").foregroundStyle(.secondary)
            }
            HStack(spacing:12) {
                if let check, let first = unsettled.first {
                    Button(action:close) {
                        Text("Xong").font(.headline).padding(.horizontal,26).frame(minHeight:56)
                            .background(.white.opacity(0.1),in:Capsule())
                    }.buttonStyle(.plain).accessibilityIdentifier("exitSizing")
                    Button(action:check) {
                        Text(unsettled.count == 1 ? "Đo kiểm " + NailTarget.all[session.mode.targets[first]].title.lowercased()
                             : "Đo kiểm \(unsettled.count) ngón").lineLimit(1).minimumScaleFactor(0.7)
                    }.buttonStyle(StudioButton()).accessibilityIdentifier("checkFingers")
                } else {
                    Button("Xong",action:close).buttonStyle(StudioButton()).accessibilityIdentifier("exitSizing")
                }
            }
        }
        .font(.footnote.weight(.semibold))
        .padding(.horizontal,20).padding(.top,10).padding(.bottom,8)
        .frame(maxWidth:.infinity).background(.regularMaterial)
    }

    private var tools: some View {
        let table = trial && setReference != nil && !session.mode.trial
        let columns = type.isAccessibilitySize || session.mode.trial ? 2 : (table ? 5 : 4)
        return LazyVGrid(columns:Array(repeating:GridItem(.flexible(),spacing:8),count:columns),spacing:8) {
            if table {
                Button { referencing = true } label: { tile("Đối chứng","ruler") }
                    .accessibilityLabel("Nhập số đo đối chứng cho mọi ngón").accessibilityIdentifier("referenceTable")
            }
            if !session.mode.trial {
                if !widths.isEmpty {
                    Button { chart = true } label: { tile("Bảng mã","book") }.accessibilityIdentifier("tipChart")
                }
                Button(action:renderPage) { tile("Ảnh","photo") }
                    .accessibilityLabel("Chia sẻ trang này bằng ảnh").accessibilityIdentifier("shareJournal")
            }
            Button {
                UIPasteboard.general.string = summary
                copied = true
            } label: { tile(copied ? "Đã chép" : "Sao chép",copied ? "checkmark" : "doc.on.doc") }
                .accessibilityIdentifier("copyRecord")
            if let export {
                ShareLink(item:export) { tile("CSV","square.and.arrow.up") }.accessibilityLabel("Chia sẻ tệp CSV")
            } else { Button(action:prepareExport) { tile("CSV","arrow.clockwise") } }
        }.buttonStyle(.plain)
    }
    private func tile(_ title: String, _ symbol: String) -> some View {
        VStack(spacing:5) {
            Image(systemName:symbol).font(.body.weight(.semibold)).frame(height:20)
            Text(title).font(.caption.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth:.infinity,minHeight:58).foregroundStyle(.white)
        .background(.white.opacity(0.07),in:RoundedRectangle(cornerRadius:16,style:.continuous))
        .contentShape(Rectangle())
    }

    // MARK: Pages

    private func turn(_ target: Leaf, opening slot: Int? = nil) {
        guard session.mode == .both, page != target else { return }
        forward = target.rawValue > page.rawValue
        withAnimation(reduced ? nil : .easeOut(duration:0.22)) {
            expanded = slot
            chosen = target
        }
    }

    @ViewBuilder private var journal: some View {
        if session.mode == .both {
            Picker("Trang",selection:Binding(get:{ page },set:{ turn($0) })) {
                ForEach(Leaf.allCases,id:\.self) { Text($0.title).tag($0) }
            }.pickerStyle(.segmented).accessibilityIdentifier("journalPages")
        }
        sheet(interactive:true).id(page)
            .transition(.asymmetric(insertion:.move(edge:forward ? .trailing : .leading).combined(with:.opacity),
                                    removal:.opacity))
            .simultaneousGesture(DragGesture(minimumDistance:35).onEnded { move in
                let t = move.translation
                guard abs(t.width) > max(52,abs(t.height)*1.5),
                      let next = Leaf(rawValue:page.rawValue + (t.width < 0 ? 1 : -1)) else { return }
                turn(next)
            })
    }

    private func sheet(interactive: Bool) -> some View {
        JournalPaper {
            switch page {
            case .both:
                BothHands(session:session,widths:widths,open:interactive ? { slot in
                    turn(session.mode.targets[slot] < 5 ? .left : .right,opening:slot)
                } : nil)
            case .left: hand(0,interactive)
            case .right: hand(1,interactive)
            }
            if interactive { curve } else { legend }
        }
    }

    private func hand(_ side: Int, _ interactive: Bool) -> some View {
        VStack(alignment:.leading,spacing:0) {
            HStack(alignment:.firstTextBaseline,spacing:7) {
                Text(side == 0 ? "Tay trái" : "Tay phải").font(.system(.title2,weight:.bold))
                Text("mm").font(.footnote).foregroundStyle(Paper.muted)
                Spacer(minLength:4)
                Text(session.setLabel(side)).font(.footnote.weight(.semibold)).foregroundStyle(Paper.berry)
            }.padding(.vertical,5)
            FingerHead(chevron:interactive)
            ForEach(session.rows.filter { $0.target/5 == side },id:\.slot) { item in
                Divider()
                if interactive { row(item) } else { line(item) }
            }
        }
    }

    private func line(_ item: Alignment, expanded: Bool? = nil) -> FingerLine {
        let e = session.estimates[item.target]
        return FingerLine(finger:item.target%5,flat:e?.flat,arc:e?.arc,tip:tipWidth(item.target),code:e?.code,
                          mark:session.mark(item.slot),expanded:expanded)
    }
    private func row(_ item: Alignment) -> some View {
        let open = expanded == item.slot
        let content = line(item,expanded:open)
        return VStack(spacing:0) {
            Button {
                withAnimation(reduced ? nil : .easeOut(duration:0.18)) { expanded = open ? nil : item.slot }
            } label: { content }
                .buttonStyle(.plain).accessibilityLabel(content.spoken)
                .accessibilityIdentifier("finger\(item.slot)").accessibilityValue(open ? "Đang mở" : "Đã thu gọn")
            if open {
                FingerDetails(session:session,item:item,tip:tipWidth(item.target),
                              photo:pictured(item.target),
                              rise:{ arch in engine?.rise(arch,finger:item.target%5) ?? 0 },
                              edit:edit.map { redo in { redo(item.slot) } },
                              scan:profile == nil ? nil : { scanTarget = NailTarget.all[item.target] },
                              compare:setReference == nil ? nil : { referenceTarget = NailTarget.all[item.target] },
                              choose:change.map { pick in { pick($0,item.target) } })
            }
        }.id(item.slot)
    }

    // One curve for all fingers. A finger with its own curve is changed in its details.
    /// Measured fingers whose arch still rests on a drawing, in the order they were measured.
    private var unphotographed: [Int] {
        var seen = Set<Int>()
        return session.mode.targets.filter {
            session.estimates[$0] != nil && session.profiles?[$0] == nil && seen.insert($0).inserted
        }
    }

    @ViewBuilder private var curve: some View {
        if let change, let engine, !session.estimates.isEmpty {
            let arches = Set(session.estimates.keys.filter { session.profiles?[$0] == nil }.map { session.arches[$0] })
            let photo = session.photographed(engine)
            Divider()
            VStack(alignment:.leading,spacing:9) {
                if asking {
                    Text("Nhìn từ đầu ngón, móng bạn giống hình nào?")
                        .font(.subheadline.bold()).foregroundStyle(Paper.berry).accessibilityIdentifier("archPrompt")
                }
                HStack(spacing:9) {
                    if !asking { Text("Vòm").font(.footnote.weight(.semibold)).foregroundStyle(Paper.muted) }
                    ArchStrip(selection:arches.count == 1 ? arches.first : nil,id:"arch",large:asking,photo:photo,
                              rise:{ engine.rise($0,finger:2) }) { change($0,nil) }
                }
                if profile != nil, !session.mode.trial, !unphotographed.isEmpty {
                    Button { archRun = ArchQueue(targets:unphotographed) } label: {
                        Label("Chụp vòm \(unphotographed.count) móng · máy tự dò mép",systemImage:"camera.viewfinder")
                            .font(.footnote.bold()).frame(maxWidth:.infinity,minHeight:44)
                            .background(Paper.berry.opacity(0.08),in:Capsule())
                    }.buttonStyle(.plain).foregroundStyle(Paper.berry).accessibilityIdentifier("archRun")
                }
                // A photo of one nail checks the drawing chosen by eye for the others.
                if let photo, let chosen = arches.first, arches.count == 1, chosen != photo {
                    Label("Ảnh đã chụp gần hình \(photo.short) hơn",systemImage:"camera.fill")
                        .font(.footnote.bold()).foregroundStyle(Paper.amber).accessibilityIdentifier("archHint")
                }
            }.padding(.top,10).padding(.bottom,4)
        }
    }

    // A picture leaves the app, so its marks need words.
    @ViewBuilder private var legend: some View {
        let marks = Set(session.mode.targets.indices.compactMap(session.mark))
        Divider()
        HStack(spacing:12) {
            Text(session.chartName)
            Spacer(minLength:0)
            ForEach([FingerMark.settled,.check].filter(marks.contains),id:\.self) { mark in
                HStack(spacing:4) { MarkIcon(mark:mark); Text(mark.text) }
            }
        }.font(.caption).foregroundStyle(Paper.muted).padding(.top,9).padding(.bottom,3)
    }

    private var trials: some View {
        JournalPaper {
            HStack(alignment:.firstTextBaseline,spacing:7) {
                Text("Trên kính").font(.system(.title3,weight:.bold))
                Text("mm").font(.footnote).foregroundStyle(Paper.muted)
            }.padding(.vertical,5)
            TrialLine(name:"",values:["Lần 1","Lần 2","Lần 3"],last:"Dao động",mark:nil)
                .font(.caption2.weight(.semibold)).foregroundStyle(Paper.muted).padding(.bottom,3)
            ForEach([0,1,4],id:\.self) { finger in
                let spread = session.spread(target:finger)
                Divider()
                TrialLine(name:fingerNames[finger],values:shown(finger),last:spread.map { decimalMM($0) } ?? "–",
                          mark:spread.map { $0 <= 0.500001 ? FingerMark.settled : .check })
                    .font(.callout.weight(.semibold)).frame(minHeight:48)
            }
        }
    }

    // MARK: Sharing

    private func renderPage() {
        let printView = VStack(spacing:16) {
            BookCover(caption:Paper.date(session.date))
            sheet(interactive:false)
            Text("Ước tính · Thử tip thật trước khi dán").font(.footnote).foregroundStyle(.secondary)
        }
        .padding(20).frame(width:440).background(Color.nailInk)
        .environment(\.dynamicTypeSize,.large).environment(\.colorScheme,.dark)
        let renderer = ImageRenderer(content:printView)
        renderer.scale = 3
        if let image = renderer.uiImage { share = SharePage(image:image) }
        else { failed = true }
    }

    // Plain text for a chat with the salon, one finger per line.
    private var summary: String {
        let day = "\(Paper.date(session.date)) \(Paper.time(session.date))"
        var lines = [String]()
        if session.mode.trial {
            lines.append("\(session.mode.title) · \(day) · mm")
            for finger in [0,1,4] { lines.append(trialText(finger)) }
            return lines.joined(separator:"\n")
        }
        lines.append("Sổ móng · \(day) · mm")
        for row in session.rows {
            if row.target%5 == 0 {
                let hand = row.target == 0 ? "Tay trái" : "Tay phải"
                let set = session.setLabel(row.target/5)
                lines.append(set.isEmpty ? hand : "\(hand) · \(set)")
            }
            lines.append(fingerText(row))
        }
        lines.append("Ước tính theo \(session.chartName). Thử tip thật trước khi dán.")
        return lines.joined(separator:"\n")
    }
    private func trialText(_ finger: Int) -> String {
        let values = shown(finger).joined(separator:" | ")
        let spread = session.spread(target:finger).map { decimalMM($0) } ?? "–"
        return "\(fingerNames[finger]): \(values) · dao động \(spread)"
    }
    private func fingerText(_ row: Alignment) -> String {
        let name = fingerNames[row.target%5]
        guard let e = session.estimates[row.target] else { return "\(name): chưa đo" }
        var parts = ["ngang \(decimalMM(e.flat))","cung \(decimalMM(e.arc))"]
        if let tip = tipWidth(row.target) { parts.append("tip \(Paper.plain(tip))") }
        if let code = e.code { parts.append("mã \(code)") } else { parts.append("ngoài bảng") }
        if session.mark(row.slot) == .check, let issue = session.issues(row.slot).first {
            parts.append(issue.text.lowercased())
        }
        return "\(name): \(parts.joined(separator:" | "))"
    }
    // The three openings of one finger in a trial.
    private func shown(_ finger: Int) -> [String] {
        session.rows.filter { $0.target == finger }.map { $0.screen.map { decimalMM($0) } ?? "–" }
    }

    private func prepareExport() {
        let file = URL.temporaryDirectory.appendingPathComponent("Do-mong-\(session.id).csv")
        do {
            try Data(("\u{FEFF}"+session.csv).utf8).write(to:file,options:[.atomic,.completeFileProtection])
            export = file
        } catch { export = nil; failed = true }
    }
}

private struct TrialLine: View {
    let name: String
    let values: [String]
    let last: String
    let mark: FingerMark?
    var body: some View {
        HStack(spacing:8) {
            Text(name).frame(maxWidth:.infinity,alignment:.leading)
            ForEach(values.indices,id:\.self) { Text(values[$0]).frame(width:46,alignment:.trailing) }
            HStack(spacing:5) {
                if let mark {
                    Image(systemName:mark.symbol).font(.caption).foregroundStyle(mark.color).accessibilityHidden(true)
                }
                Text(last)
            }.frame(width:72,alignment:.trailing)
        }
        .monospacedDigit().lineLimit(1).minimumScaleFactor(0.5)
        .accessibilityElement(children:.combine)
    }
}

/// Both hands side by side, thumb to little finger.
private struct BothHands: View {
    let session: SizingSession
    let widths: [String:Double]
    let open: ((Int) -> Void)?
    @Environment(\.dynamicTypeSize) private var type
    private var slots: [Int] { Array(session.mode.targets.indices) }

    var body: some View {
        VStack(alignment:.leading,spacing:0) {
            if type < .xxLarge { mirrored } else { stacked }
        }
    }
    private func tipWidth(_ target: Int) -> Double? { session.estimates[target]?.code.flatMap { widths[$0] } }
    private func spoken(_ slot: Int) -> String {
        line(slot).spoken + (session.mode.targets[slot] < 5 ? ", tay trái" : ", tay phải")
    }
    private func line(_ slot: Int) -> FingerLine {
        let target = session.mode.targets[slot], e = session.estimates[target]
        return FingerLine(finger:target%5,flat:e?.flat,arc:e?.arc,tip:tipWidth(target),code:e?.code,mark:session.mark(slot))
    }

    private var mirrored: some View {
        let scale = max(widths.values.max() ?? 17,session.estimates.values.map(\.arc).max() ?? 0)
        return VStack(spacing:0) {
            HStack(alignment:.top) {
                title(0)
                Spacer(minLength:8)
                title(1)
            }.padding(.vertical,5)
            HStack(spacing:5) {
                swatch(filled:true); Text("Cung, mm")
                swatch(filled:false).padding(.leading,8); Text("Tip theo mã")
            }.font(.caption2.weight(.semibold)).foregroundStyle(Paper.muted).padding(.bottom,5).accessibilityHidden(true)
            ForEach(0..<5,id:\.self) { finger in
                Divider()
                HStack(spacing:5) {
                    half(finger,left:true,scale)
                    Text(fingerNames[finger]).font(.footnote.bold())
                        .lineLimit(1).minimumScaleFactor(0.7).frame(width:43)
                    half(finger+5,left:false,scale)
                }
            }
        }
    }
    private func title(_ side: Int) -> some View {
        VStack(alignment:side == 0 ? .leading : .trailing,spacing:1) {
            Text(side == 0 ? "Tay trái" : "Tay phải").font(.system(.title3,weight:.bold))
            Text(session.setLabel(side)).font(.caption.weight(.semibold)).foregroundStyle(Paper.berry)
        }.lineLimit(1).minimumScaleFactor(0.7)
    }
    private func swatch(filled: Bool) -> some View {
        RoundedRectangle(cornerRadius:2.5).fill(filled ? Paper.rose : Color.clear)
            .overlay(RoundedRectangle(cornerRadius:2.5).stroke(filled ? Color.clear : Paper.berry,lineWidth:1.25))
            .frame(width:16,height:8)
    }
    private func half(_ slot: Int, left: Bool, _ scale: Double) -> some View {
        let target = session.mode.targets[slot], e = session.estimates[target]
        return link(slot) {
            HandHalf(left:left,arc:e?.arc,tip:tipWidth(target),code:e?.code,mark:session.mark(slot),scale:scale)
        }
    }
    // A shared picture shows the same lines without controls.
    @ViewBuilder private func link(_ slot: Int, @ViewBuilder content: () -> some View) -> some View {
        if let open {
            let view = content()
            Button { open(slot) } label: { view }
                .buttonStyle(.plain).accessibilityLabel(spoken(slot)).accessibilityIdentifier("finger\(slot)")
        } else { content() }
    }

    // Large type gives every finger its own line.
    private var stacked: some View {
        ForEach(slots,id:\.self) { slot in
            if slot%5 == 0 { title(slot/5).padding(.vertical,6) }
            Divider()
            link(slot) { line(slot) }
        }
    }
}

/// Everything known about one finger, a name and a number per line.
private struct FingerDetails: View {
    let session: SizingSession
    let item: Alignment
    let tip: Double?
    // The drawing closest to this finger's own photographed curve.
    let photo: Arch?
    let rise: (Arch) -> Double
    let edit: (() -> Void)?
    let scan: (() -> Void)?
    let compare: (() -> Void)?
    let choose: ((Arch) -> Void)?
    @Environment(\.dynamicTypeSize) private var type
    private struct Fact { let name, value: String; var id = ""; var color = Paper.ink }

    var body: some View {
        VStack(alignment:.leading,spacing:9) {
            if let e = session.estimates[item.target] {
                VStack(spacing:0) { bars(e) }
                Divider()
                LazyVGrid(columns:Array(repeating:GridItem(.flexible(),spacing:16),count:type < .xxLarge ? 2 : 1),spacing:3) {
                    ForEach(facts(e),id:\.name) { fact in
                        HStack(spacing:6) {
                            Text(fact.name).fontWeight(.medium).foregroundStyle(Paper.muted)
                            Spacer(minLength:0)
                            Text(fact.value).fontWeight(.bold).foregroundStyle(fact.color).accessibilityIdentifier(fact.id)
                        }.lineLimit(1).minimumScaleFactor(0.65).frame(minHeight:23)
                    }
                }.font(.footnote)
            }
            VStack(alignment:.leading,spacing:4) {
                if session.settled(item.slot) {
                    Label("\(session.agreeing(item.slot).count) lượt khớp · lấy trung bình",systemImage:FingerMark.settled.symbol)
                        .foregroundStyle(Paper.green)
                }
                ForEach(session.issues(item.slot).map(\.text),id:\.self) { text in
                    Label(text,systemImage:FingerMark.check.symbol).foregroundStyle(Paper.amber)
                }
            }.font(.footnote.bold())
            if let choose, session.estimates[item.target] != nil {
                ArchStrip(selection:session.profiles?[item.target] == nil ? session.arches[item.target] : nil,
                          id:"arch\(item.slot)",photo:photo,rise:rise,choose:choose)
            }
            buttons
        }
        .monospacedDigit()
        .padding(11).background(Paper.rose.opacity(0.14),in:RoundedRectangle(cornerRadius:15,style:.continuous))
        .padding(.bottom,10)
    }

    @ViewBuilder private func bars(_ e: NailSizingEngine.Estimate) -> some View {
        let screen = e.opening ?? item.screen ?? 0
        let scale = max(18,screen,e.arc+session.buffer)
        // A mean of readings can fall between two tenths.
        let tenth = abs(screen*10-(screen*10).rounded()) < 0.001
        LengthBar(name:"Trên kính",value:screen,text:tenth ? decimalMM(screen) : mm(screen),scale:scale)
        LengthBar(name:"Ngang",value:e.flat,text:mm(e.flat),scale:scale)
        LengthBar(name:"Cung",value:e.arc,text:mm(e.arc),style:.main,scale:scale)
        LengthBar(name:"Cung + đệm",value:e.arc,text:mm(e.arc+session.buffer),style:.main,extra:session.buffer,scale:scale)
        if let code = e.code, let tip {
            LengthBar(name:"Tip mã \(code)",value:tip,text:Paper.plain(tip),style:.tip,scale:scale)
        }
    }

    private func facts(_ e: NailSizingEngine.Estimate) -> [Fact] {
        var list = [Fact]()
        let readings = session.readings(item.slot)
        let alpha = session.profiles?[item.target]
        if readings.count > 1 {
            list.append(Fact(name:"Lượt đo",value:readings.suffix(3).compactMap(\.screen).map(decimalMM).joined(separator:" · ")))
        }
        if let guess = readings.first?.suggestedOpening { list.append(Fact(name:"Gợi ý",value:decimalMM(guess))) }
        list.append(Fact(name:"Vòm",value:alpha.map { "Ảnh " + mm($0) } ?? session.arches[item.target].short))
        if let eye = item.eye, eye.origin != .manualDefault {
            list.append(Fact(name:"Mắt",value:eye.short,color:eye.origin == .fallback ? Paper.amber : Paper.ink))
        }
        if let baseline = e.baselineArc, alpha != nil || item.eye?.origin == .camera || item.eye?.origin == .simulation {
            list.append(Fact(name:"Cách cũ",value:mm(baseline)))
        }
        if let reference = session.references?[item.target] {
            list.append(Fact(name:"Đối chứng",value:mm(reference)))
            list.append(Fact(name:"Lệch",value:Paper.signed(e.arc-reference),id:"difference\(item.slot)",
                             color:session.referenceNeedsReview(item.target) ? Paper.amber : Paper.green))
        }
        return list
    }

    private var buttons: some View {
        let layout = type.isAccessibilitySize ? AnyLayout(VStackLayout(spacing:7)) : AnyLayout(HStackLayout(spacing:7))
        let measured = session.estimates[item.target] != nil
        return layout {
            if let edit { button("Đo lại","arrow.counterclockwise","redo",edit) }
            if measured, let scan { button("Đo vòm","camera","profile",scan) }
            if measured, let compare { button("Đối chứng","ruler","reference",compare) }
        }
    }
    private func button(_ title: String, _ symbol: String, _ id: String, _ run: @escaping () -> Void) -> some View {
        Button(action:run) {
            Label(title,systemImage:symbol).font(.footnote.bold()).lineLimit(1).minimumScaleFactor(0.7)
                .padding(.horizontal,4).frame(maxWidth:.infinity,minHeight:44)
                .background(.white,in:RoundedRectangle(cornerRadius:13,style:.continuous)).contentShape(Rectangle())
        }
        .buttonStyle(.plain).foregroundStyle(Paper.berry)
        .accessibilityLabel(title + " " + NailTarget.all[item.target].title.lowercased())
        .accessibilityIdentifier(id + "\(item.slot)")
    }
}

// MARK: Records

/// A stored record. Its curve and reference can still change while the rules are the same.
private struct SizingRecord: View {
    @State var session: SizingSession
    let engine: NailSizingEngine?
    let changed: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var failed = false

    var body: some View {
        let live = session.mode.trial ? nil : engine.flatMap { session.current($0) ? $0 : nil }
        SizingResults(session:session,engine:engine,
                      change:live.map { rules in { arch, target in update { $0.choose(arch,target:target,engine:rules) } } },
                      profile:live.map { rules in { target, alpha, look in update { $0.applyProfile(alpha,target:target,engine:rules,look:look) } } },
                      setReference:session.mode.trial ? nil : { target, value in update { $0.setReference(value,target:target) } },
                      remove:{
                          do { try SizingStore().delete(session.id) } catch { return false }
                          dismiss()
                          changed()
                          return true
                      })
            .alert("Không thể ghi tệp",isPresented:$failed) {
                Button("Đóng") {}
            } message: { Text("Thay đổi chưa được lưu. Hồ sơ cũ vẫn được giữ nguyên.") }
    }
    private func update(_ edit: (inout SizingSession) -> Void) {
        var next = session
        edit(&next)
        do {
            try SizingStore().save(next)
            session = next
            changed()
        } catch { failed = true }
    }
}

extension RecordCard {
    /// The summary of one saved session.
    init(_ item: SizingSession) {
        if item.mode.trial {
            self.init(date:item.date,note:"Thử " + item.mode.title,fingers:[0,1,4],
                      lines:[RecordCard.Line(name:"Lệch",cells:[0,1,4].map { finger in
                          RecordCard.Cell(code:nil,figure:item.spread(target:finger))
                      })],coded:false)
            return
        }
        let hands = [0,1].filter { hand in item.mode.targets.contains { $0/5 == hand } }
        self.init(date:item.date,note:hands.count == 1 ? item.setLabel(hands[0]) : "",fingers:Array(0..<5),
                  lines:hands.map { hand in
                      RecordCard.Line(name:hand == 0 ? "Trái" : "Phải",cells:(0..<5).map { finger in
                          let e = item.estimates[hand*5+finger]
                          return RecordCard.Cell(code:e?.code,figure:e?.arc)
                      })
                  })
    }
}

struct SizingHistory: View {
    let engine: NailSizingEngine?
    @Environment(\.dismiss) private var dismiss
    @State private var records = [SizingSession]()
    @State private var archives = [ArchivedMeasurement]()
    @State private var archiveFailed = false
    @State private var failed = false
    @State private var deleting: SizingSession?

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing:16) {
                    BookCover(caption:"\(records.count + archives.count) hồ sơ",slim:true)
                    ForEach(records) { item in
                        NavigationLink {
                            SizingRecord(session:item,engine:engine,changed:reload)
                        } label: { card(item) }
                        .buttonStyle(.plain).accessibilityIdentifier("openRecord")
                        .contextMenu {
                            Button(role:.destructive) { deleting = item } label: { Label("Xóa hồ sơ",systemImage:"trash") }
                        }
                    }
                    if !archives.isEmpty {
                        Section {
                            ForEach(archives) { item in
                                NavigationLink { archive(item) } label: { card(item) }.buttonStyle(.plain)
                            }
                        } header: {
                            Text("Hồ sơ ảnh cũ · Chỉ xem").font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
                                .frame(maxWidth:.infinity,alignment:.leading).padding(.top,6)
                        }
                    }
                    if archiveFailed { Text("Không đọc được hồ sơ ảnh cũ. Dữ liệu vẫn được giữ lại.") }
                    if failed && (!records.isEmpty || !archives.isEmpty || archiveFailed) { Text("Không đọc được hồ sơ đo trên màn hình.") }
                }.frame(maxWidth:490).padding(16).frame(maxWidth:.infinity)
            }.background(StudioBackground())
            .overlay {
                if records.isEmpty && archives.isEmpty && !archiveFailed {
                    ContentUnavailableView(failed ? "Không đọc được hồ sơ" : "Chưa lưu lượt đo nào",
                                           systemImage:"tray",description:Text("Mở Đo bằng camera để xem lịch sử quét."))
                }
            }
            .navigationTitle("Sổ móng của tôi").navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("Đóng") { dismiss() } }
            .confirmationDialog("Xóa hồ sơ này?",isPresented:Binding(get:{ deleting != nil },set:{ if !$0 { deleting = nil } }),
                                titleVisibility:.visible,presenting:deleting) { item in
                Button("Xóa",role:.destructive) {
                    do { try SizingStore().delete(item.id); reload() } catch { failed = true }
                }
            }
            .onAppear {
                reload()
                do { archives = try ArchivedMeasurement.load() } catch { archiveFailed = true }
            }
        }
    }

    private func reload() {
        do { records = try SizingStore().load(); failed = false } catch { failed = true }
    }

    private func card(_ item: SizingSession) -> some View { RecordCard(item) }

    private func card(_ item: ArchivedMeasurement) -> some View {
        RecordCard(date:item.date,note:item.simulated ? "Mô phỏng" : (item.set.map { "Bộ " + $0 } ?? ""),fingers:item.rows.map(\.finger),
                   lines:[RecordCard.Line(name:item.left ? "Trái" : "Phải",cells:item.rows.map { row in
                       RecordCard.Cell(code:row.code,figure:row.arc)
                   })])
    }

    private func archive(_ item: ArchivedMeasurement) -> some View {
        ScrollView {
            VStack(spacing:12) {
                BookCover(caption:Paper.date(item.date) + " · " + Paper.time(item.date),slim:true)
                JournalPaper {
                    HStack(alignment:.firstTextBaseline,spacing:7) {
                        Text(item.left ? "Tay trái" : "Tay phải").font(.system(.title2,weight:.bold))
                        Text("mm").font(.footnote).foregroundStyle(Paper.muted)
                        Spacer(minLength:4)
                        Text(item.set.map { "Bộ " + $0 } ?? "").font(.footnote.weight(.semibold)).foregroundStyle(Paper.berry)
                    }.padding(.vertical,5)
                    FingerHead(chevron:false)
                    ForEach(item.rows,id:\.finger) { row in
                        Divider()
                        FingerLine(finger:row.finger,flat:row.flat,arc:row.arc,tip:nil,code:row.code,mark:row.review ? .check : nil)
                    }
                    Divider()
                    Text(([item.chart] + (item.shade.map { ["Màu " + $0] } ?? []) + (item.simulated ? ["Dữ liệu mô phỏng"] : [])).joined(separator:" · "))
                        .font(.caption).foregroundStyle(Paper.muted).padding(.top,9).padding(.bottom,3)
                }
            }.frame(maxWidth:490).padding(16).frame(maxWidth:.infinity)
        }.background(StudioBackground()).navigationTitle("Hồ sơ ảnh cũ").navigationBarTitleDisplayMode(.inline)
    }
}
