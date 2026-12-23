import SwiftUI

struct SizingResults: View {
    let session: SizingSession
    @Binding var saved: Bool
    var engine: NailSizingEngine?
    var close: (() -> Void)?
    var edit: ((Int) -> Void)?
    var change: ((Int,Arch) -> Void)?
    var profile: ((Int,Double) -> Void)?
    var setReference: ((Int,Double?) -> Void)?
    @State private var scanTarget: NailTarget?
    @State private var referenceTarget: NailTarget?
    @State private var expanded: Int?
    @State private var failed = false
    @State private var copied = false
    @State private var export: URL?

    @State private var hand = 0
    @State private var chart = false
    @State private var share: SharePage?
    @AppStorage("studio.haptics") private var haptics = true
    @Environment(\.accessibilityReduceMotion) private var reduced
    private var page: Int { session.mode == .right ? 1 : hand }
    private var widths: [String:Double] { session.widths(matching:engine) }
    private func nominal(_ item: Alignment) -> Double? {
        (session.estimates[item.target]?.code).flatMap { widths[$0] }
    }

    var body: some View {
        Group {
            if session.mode.trial {
                List {
                    Section { Text(session.mode.title); duration }
                    trials
                    Section { exportButtons }
                }
            } else {
                journal
            }
        }
        .sheet(isPresented:$chart) { TipChart(widths:widths,buffer:session.buffer,name:session.chartName) }
        .sheet(item:$share) { page in ShareJournal(page:page) }
        .sensoryFeedback(.selection,trigger:page) { _,_ in haptics }
        .sensoryFeedback(.selection,trigger:expanded) { _,open in haptics && open != nil }
        .safeAreaInset(edge: .bottom) {
            if change != nil {
                HStack(spacing: 12) {
                    if let close {
                        Button(action: close) {
                            Image(systemName: "house").font(.headline).frame(width: 52, height: 52)
                                .background(.white.opacity(0.1), in: Circle())
                        }.accessibilityLabel("Về màn hình chính").accessibilityIdentifier("exitSizing")
                    }
                    Button {
                        do { try SizingStore().save(session); saved = true }
                        catch { failed = true }
                    } label: {
                        Label(saved ? "Đã lưu hồ sơ" : "Lưu hồ sơ", systemImage: saved ? "checkmark" : "tray.and.arrow.down")
                    }.buttonStyle(StudioButton()).disabled(saved).accessibilityIdentifier("saveSession")
                }.padding(.horizontal, 20).padding(.vertical, 10).background(.regularMaterial)
            }
        }
        .fullScreenCover(item: $scanTarget) { target in
            if let e = session.estimates[target.id] {
                CurvatureScanScreen(target: target.id, flat: e.flat) { ratio in profile?(target.id, ratio) }
            }
        }
        .sheet(item: $referenceTarget) { target in
            ReferenceArcScreen(target: target.id, existing: session.references?[target.id]) { value in
                setReference?(target.id, value)
            }
        }
        .onAppear { prepareExport() }
        .onChange(of: session.csv) { _,_ in copied = false; prepareExport() }
        .alert("Không thể ghi tệp", isPresented: $failed) {
            Button("Đóng") {}
        } message: { Text("Hãy sao chép kết quả để giữ lại. Lịch sử cũ vẫn được giữ nguyên.") }
    }

    @ViewBuilder private var exportButtons: some View {
        Button {
            UIPasteboard.general.string = summary
            copied = true
        } label: { Label(copied ? "Đã sao chép" : "Sao chép kết quả",systemImage:"doc.on.doc") }
        if let export {
            ShareLink(item:export) { Label("Chia sẻ CSV",systemImage:"square.and.arrow.up") }
        } else { Button("Tạo tệp CSV") { prepareExport() } }
    }

    private func turn(_ target: Int) {
        guard session.mode == .both, page != target else { return }
        withAnimation(reduced ? nil : .easeOut(duration:0.22)) {
            expanded = nil
            hand = target
        }
    }

    private var journal: some View {
        ScrollView {
            VStack(spacing:12) {
                BookCover(caption:Paper.date(session.date))
                if session.mode == .both {
                    Picker("Trang",selection:Binding(get:{page},set:turn)) {
                        Text("Tay trái").tag(0)
                        Text("Tay phải").tag(1)
                    }.pickerStyle(.segmented).accessibilityIdentifier("journalPages")
                }
                sheet(page,interactive:true).id(page)
                    .transition(.asymmetric(insertion:.move(edge:page == 1 ? .trailing : .leading).combined(with:.opacity),
                                            removal:.opacity))
                    .simultaneousGesture(DragGesture(minimumDistance:35).onEnded { move in
                        let t = move.translation
                        guard abs(t.width) > max(52,abs(t.height)*1.5) else { return }
                        turn(t.width < 0 ? 1 : 0)
                    })
                HStack {
                    if !widths.isEmpty {
                        Button { chart = true } label: {
                            Label("Bảng mã tip",systemImage:"book").frame(minHeight:44)
                        }.accessibilityIdentifier("tipChart")
                    }
                    Spacer()
                    Button(action:renderPage) {
                        Label("Chia sẻ trang",systemImage:"square.and.arrow.up").frame(minHeight:44)
                    }.accessibilityIdentifier("shareJournal")
                }.font(.subheadline.bold()).foregroundStyle(Color.petal).padding(.horizontal,6)
                Text("Chạm từng ngón để xem chi tiết. Cỡ tip theo bảng mẫu, cần thử với móng thật.")
                    .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
                HStack { exportButtons }.font(.footnote).buttonStyle(.bordered)
                duration
                Text("CSV có mã máy, các lượt căn, khoảng cách mắt và số đối chứng nếu có.")
                    .font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
            }.frame(maxWidth:490).padding(.horizontal,16).padding(.vertical,10).frame(maxWidth:.infinity)
        }.background(StudioBackground()).scrollBounceBehavior(.basedOnSize)
    }

    private func sheet(_ side:Int, interactive:Bool) -> some View {
        JournalPaper {
            HStack {
                Text(side == 0 ? "Tay trái" : "Tay phải").font(.system(.title2,design:.serif,weight:.bold))
                Spacer()
                Text(setLabel(side)).font(.footnote.weight(.semibold)).foregroundStyle(Paper.berry)
            }.padding(.vertical,6)
            ForEach(session.rows.filter { $0.target/5 == side },id:\.slot) { item in
                Divider()
                if interactive { row(item) }
                else {
                    TipLine(item:item,estimate:session.estimates[item.target],width:nominal(item),review:warning(item))
                }
            }
            Divider()
            Text("\(session.chartName) · Đệm \(mm(session.buffer)) mm")
                .font(.caption).foregroundStyle(Paper.muted).padding(.top,9).padding(.bottom,3)
        }
    }

    private func renderPage() {
        let printView = VStack(spacing:18) {
            BookCover(caption:Paper.date(session.date))
            sheet(page,interactive:false)
            Text("Cung ước tính và tip gợi ý · Hãy thử với phom thật.\nDấu cảnh báo chỉ ngón cần kiểm tra lại.")
                .font(.footnote).multilineTextAlignment(.center).foregroundStyle(Color.petal)
        }
        .padding(20).frame(width:440).background(Color.nailInk)
        .environment(\.dynamicTypeSize,.large).environment(\.colorScheme,.dark)
        let renderer = ImageRenderer(content:printView)
        renderer.scale = 3
        if let image = renderer.uiImage { share = SharePage(image:image) }
        else { failed = true }
    }

    private func warning(_ item: Alignment) -> Bool {
        let e = session.estimates[item.target]
        return session.flags.contains(item.target) || e?.boundary != nil || item.eye?.origin == .fallback || e == nil
    }

    private var duration: some View {
        Text("\(decimalMM(session.seconds)) giây · \(session.attempts.count) lượt")
            .font(.footnote.monospacedDigit()).foregroundStyle(.secondary)
    }

    private func setLabel(_ hand: Int) -> String {
        let items = (0..<5).compactMap { session.estimates[hand*5+$0] }
        guard items.count == 5 else { return "Chưa đủ số đo" }
        guard items.allSatisfy({ $0.code != nil }) else { return "Ngoài bảng" }
        return session.sets[hand].map { "Bộ " + $0 } ?? "Chọn từng ngón"
    }

    private func row(_ item: Alignment) -> some View {
        VStack(alignment:.leading,spacing:0) {
            let estimate = session.estimates[item.target]
            let open = expanded == item.slot
            Button {
                withAnimation(reduced ? nil : .easeOut(duration:0.18)) { expanded = open ? nil : item.slot }
            } label: {
                TipLine(item:item,estimate:estimate,width:nominal(item),review:warning(item),expanded:open)
            }.buttonStyle(.plain).accessibilityIdentifier("finger\(item.slot)")
                .accessibilityValue(open ? "Đang mở" : "Đã thu gọn")
            if open {
                VStack(alignment:.leading,spacing:8) {
                    if let e = estimate, let code = e.code, let w = nominal(item) {
                        Text("Mã \(code) · Tip rộng \(Paper.size(w))").font(.headline).foregroundStyle(Paper.berry)
                        Text("Cung \(mm(e.arc)) mm + đệm \(mm(session.buffer)) mm. Chọn tip nhỏ nhất đủ rộng.")
                            .font(.footnote).foregroundStyle(Paper.muted)
                    }
                    fingerDetails(item,estimate:estimate)
                }.padding(.bottom,12)
            }
        }
    }

    @ViewBuilder private func fingerDetails(_ item: Alignment,estimate: NailSizingEngine.Estimate?) -> some View {
            if let edit {
                Button("Đo lại") { edit(item.slot) }.buttonStyle(.borderless)
                    .frame(minHeight: 44)
                    .accessibilityLabel("Đo lại \(NailTarget.all[item.target].title)")
                    .accessibilityIdentifier("redo\(item.slot)")
            }
            if let estimate, let width = item.screen {
                if let suggestion = item.suggestedOpening {
                    Label("AI gợi ý \(decimalMM(suggestion)) mm · Bạn chọn \(decimalMM(width)) mm",
                          systemImage: "sparkles").font(.footnote).foregroundStyle(Paper.berry)
                }
                Text("Trên kính \(decimalMM(width)) · Ngang ước tính \(decimalMM(estimate.flat)) mm")
                    .font(.footnote).foregroundStyle(.secondary)
                details(item, estimate: estimate)
                if let change {
                    Menu {
                        ForEach(Arch.allCases, id: \.self) { arch in
                            Button(arch.title) { change(item.target,arch) }
                        }
                    } label: { Label(archTitle(item.target), systemImage: "chevron.up.chevron.down") }
                        .buttonStyle(.borderless)
                } else { Text(archTitle(item.target)).font(.subheadline) }
                if profile != nil {
                    HStack {
                        Button { scanTarget = NailTarget.all[item.target] } label: {
                            Label(session.profiles?[item.target] == nil ? "Đo vòm" : "Đo lại vòm", systemImage: "camera")
                                .frame(minHeight: 44)
                        }.accessibilityIdentifier("profile\(item.slot)")
                        Spacer()
                        Button("Đối chứng") { referenceTarget = NailTarget.all[item.target] }
                            .frame(minHeight: 44).accessibilityIdentifier("reference\(item.slot)")
                    }.buttonStyle(.borderless).font(.subheadline)
                }
                if let boundary = estimate.boundary {
                    let next = boundary.code.map { "mã " + $0 } ?? "ngoài bảng"
                    Label("Sát ranh · Chỉnh 0,1 mm có thể sang \(next).", systemImage: "arrow.left.and.right")
                        .font(.footnote).foregroundStyle(Paper.berry)
                }
                if session.flags.contains(item.target) {
                    Label("Kiểm tra lại mép và vòm móng", systemImage: "exclamationmark.triangle")
                        .foregroundStyle(Paper.berry).font(.footnote)
                }
            }
    }

    private func archTitle(_ target: Int) -> String {
        if let alpha = session.profiles?[target] { return "Vòm từ ảnh · H/W \(mm(alpha))" }
        return session.arches[target].title
    }

    @ViewBuilder private func details(_ row: Alignment, estimate: NailSizingEngine.Estimate) -> some View {
        if let eye = row.eye {
            Text(eye.label).font(.footnote).foregroundStyle(.secondary)
        }
        if row.eye?.origin == .fallback {
            Text("Chưa bắt được mắt lúc xác nhận. Có thể đo lại khi tín hiệu ổn định.")
                .foregroundStyle(Paper.berry).font(.footnote)
        }
        if let baseline = estimate.baselineArc,
           row.eye?.origin == .camera || row.eye?.origin == .simulation || session.profiles?[row.target] != nil {
            Text("Theo cách cũ \(mm(baseline)) mm · Hiện tại \(mm(estimate.arc)) mm")
                .font(.footnote).monospacedDigit()
        }
        if let reference = session.references?[row.target] {
            let error = estimate.arc-reference
            let label = abs(error) < 0.005 ? "Trùng đến 0,01 mm" :
                (error > 0 ? "Dư " : "Thiếu ") + mm(abs(error)) + " mm"
            Text("Đối chứng \(mm(reference)) mm · \(label)")
                .font(.subheadline.bold()).foregroundStyle(session.referenceNeedsReview(row.target) ? Paper.berry : Color(red:0.03,green:0.36,blue:0.29))
                .accessibilityIdentifier("difference\(row.slot)")
        }
    }

    private var trials: some View {
        Section {
            ForEach([0,1,4], id: \.self) { index in
                VStack(alignment: .leading, spacing: 8) {
                    Text(fingerNames[index]).font(.headline)
                    Text(trialText(index))
                    if let delta = session.spread(target: index) {
                        Text("Dao động \(decimalMM(delta)) mm")
                            .foregroundStyle(delta <= 0.500001 ? Color.nailMint : .yellow)
                    } else { Text("Thiếu lượt căn").foregroundStyle(.yellow) }
                }
            }
        } footer: { Text("Dao động là chênh lệch giữa lần lớn nhất và nhỏ nhất. Cần thước đối chứng để biết sai số.") }
    }

    private func trialText(_ index: Int) -> String {
        session.rows.filter { $0.target == index }.map { $0.screen.map(decimalMM) ?? "Bỏ qua" }
            .joined(separator: " · ") + " mm"
    }
    private var summary: String {
        if session.mode.trial {
            return ([session.mode.title] + [0,1,4].map { fingerNames[$0] + " · " + trialText($0) }).joined(separator: "\n")
        }
        var lines = ["Cung móng ước tính • \(session.chartName) • Đệm \(mm(session.buffer)) mm", "Size thử nghiệm, cần đối chiếu phom thật."]
        for row in session.rows {
            if row.target%5 == 0 { lines.append(setLabel(row.target/5)) }
            let title = NailTarget.all[row.target].title
            if let e = session.estimates[row.target] {
                let flag = session.flags.contains(row.target) || e.boundary != nil ? " • Cần kiểm tra" : ""
                let tip = nominal(row).map { " · Tip " + Paper.size($0) } ?? ""
                lines.append("\(title) · \(decimalMM(e.arc)) mm · \(e.code.map { "Mã " + $0 } ?? "Ngoài bảng")\(tip)\(flag)")
            } else { lines.append(title + " · Chưa đo") }
        }
        return lines.joined(separator: "\n")
    }
    private func prepareExport() {
        let file = URL.temporaryDirectory.appendingPathComponent("Do-mong-\(session.id).csv")
        do {
            try Data(("\u{FEFF}"+session.csv).utf8).write(to: file, options: [.atomic,.completeFileProtection])
            export = file
        } catch { export = nil; failed = true }
    }
}

struct SizingHistory: View {
    let engine: NailSizingEngine?
    @Environment(\.dismiss) private var dismiss
    @State private var records = [SizingSession]()
    @State private var archives = [ArchivedMeasurement]()
    @State private var archiveFailed = false
    @State private var failed = false
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing:18) {
                BookCover(caption:"\(records.count + archives.count) hồ sơ")
                ForEach(records) { item in
                    NavigationLink {
                        SizingResults(session:item,saved:.constant(true),engine:engine)
                            .navigationTitle("Hồ sơ móng").navigationBarTitleDisplayMode(.inline)
                    } label: {
                        JournalPreview(session:item,widths:item.widths(matching:engine))
                    }.buttonStyle(.plain).accessibilityIdentifier("openRecord")
                }
                if !archives.isEmpty {
                    Section("Hồ sơ ảnh cũ · Chỉ xem") {
                        ForEach(archives) { item in
                            NavigationLink {
                                List {
                                    if item.simulated { Text("Dữ liệu mô phỏng").foregroundStyle(.yellow) }
                                    Text(item.chart)
                                    if let set = item.set { Text("Bộ \(set)") }
                                    if let shade = item.shade { Text("Màu \(shade)") }
                                    ForEach(item.rows, id: \.finger) { row in
                                        VStack(alignment: .leading) {
                                            Text("\(fingerNames[row.finger]) · \(row.code.map { "Mã " + $0 } ?? "Ngoài bảng")")
                                                .font(.headline)
                                            Text("Ngang \(decimalMM(row.flat)) mm · Cung \(decimalMM(row.arc)) mm")
                                            if row.review { Text("Cần xem lại").foregroundStyle(.yellow) }
                                        }
                                    }
                                }.navigationTitle(item.left ? "Tay trái" : "Tay phải")
                            } label: {
                                Text(item.left ? "Tay trái" : "Tay phải")
                                Text(item.date.formatted(date: .abbreviated, time: .shortened)).font(.caption)
                            }
                        }
                    }
                }
                if archiveFailed { Text("Không đọc được hồ sơ ảnh cũ. Dữ liệu vẫn được giữ lại.") }
                if failed && (!archives.isEmpty || archiveFailed) { Text("Không đọc được hồ sơ đo trên màn hình.") }
                }.frame(maxWidth:490).padding(16).frame(maxWidth:.infinity)
            }.background(StudioBackground())
            .overlay {
                if records.isEmpty && archives.isEmpty && !archiveFailed {
                    ContentUnavailableView(failed ? "Không đọc được hồ sơ" : "Chưa lưu lượt đo nào",
                                           systemImage: "tray", description: Text("Mở Đo bằng camera để xem lịch sử quét."))
                }
            }
            .navigationTitle("Sổ móng của tôi").navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("Đóng") { dismiss() } }
            .onAppear {
                do { records = try SizingStore().load() } catch { failed = true }
                do { archives = try ArchivedMeasurement.load() } catch { archiveFailed = true }
            }
        }
    }
}
