import SwiftUI

struct SizingResults: View {
    let session: SizingSession
    @Binding var saved: Bool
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

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 6) {
                    ViewThatFits(in: .horizontal) {
                        HStack {
                            Text(session.mode.title).font(.title3.bold())
                            Spacer()
                            duration
                        }
                        VStack(alignment: .leading) {
                            Text(session.mode.title).font(.headline)
                            duration
                        }
                    }
                    if !session.mode.trial {
                        Text("\(session.chartName) · Đệm \(mm(session.buffer)) mm")
                            .font(.subheadline)
                        Text("Cung và mã chỉ để tham khảo. Chạm ngón để xem chi tiết.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }.padding(.vertical, 4)
            }
            if session.mode.trial {
                trials
            } else {
                ForEach([0,1], id: \.self) { hand in
                    let rows = session.rows.filter { $0.target/5 == hand }
                    if !rows.isEmpty {
                        Section {
                            ForEach(rows, id: \.slot) { item in
                                row(item)
                                    .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
                            }
                        } header: {
                            Text("\(hand == 0 ? "Tay trái" : "Tay phải") • \(setLabel(hand))")
                        }
                    }
                }
            }
            Section {
                Button {
                    UIPasteboard.general.string = summary
                    copied = true
                } label: { Label(copied ? "Đã sao chép" : "Sao chép kết quả", systemImage: "doc.on.doc") }
                if let export {
                    ShareLink(item: export) { Label("Chia sẻ CSV",systemImage: "square.and.arrow.up") }
                } else {
                    Button("Tạo tệp CSV") { prepareExport() }
                }
            } footer: {
                Text("CSV gồm mã máy, các lượt căn, khoảng cách mắt, tỉ lệ vòm và số đối chứng nếu có. Ảnh không được lưu.")
            }
        }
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
                    }.buttonStyle(MintButton()).disabled(saved).accessibilityIdentifier("saveSession")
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
        VStack(alignment: .leading, spacing: 8) {
            let estimate = session.estimates[item.target]
            let warning = session.flags.contains(item.target) || estimate?.boundary != nil ||
                item.eye?.origin == .fallback || estimate == nil
            let open = expanded == item.slot
            Button {
                expanded = open ? nil : item.slot
            } label: {
                HStack(spacing: 8) {
                    Text(fingerNames[item.target%5]).font(.headline)
                    if warning {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.caption).foregroundStyle(.yellow).accessibilityLabel("Cần xem lại")
                    }
                    Spacer(minLength: 0)
                    if let estimate {
                        Text("\(decimalMM(estimate.arc)) mm").monospacedDigit()
                        Text(estimate.code.map { "Mã " + $0 } ?? "Ngoài bảng")
                            .font(.subheadline.bold()).foregroundStyle(Color.nailMint)
                            .padding(.horizontal, 9).padding(.vertical, 5)
                            .background(Color.nailMint.opacity(0.10), in: Capsule())
                    } else {
                        Text("Chưa đo").foregroundStyle(.secondary)
                    }
                    Image(systemName: open ? "chevron.up" : "chevron.down")
                        .font(.caption.bold()).foregroundStyle(.secondary)
                }
                .frame(minHeight: 44).contentShape(Rectangle())
            }.buttonStyle(.plain).accessibilityIdentifier("finger\(item.slot)")
                .accessibilityValue(open ? "Đang mở" : "Đã thu gọn")
            if open, let edit {
                Button("Đo lại") { edit(item.slot) }.buttonStyle(.borderless)
                    .frame(minHeight: 44)
                    .accessibilityLabel("Đo lại \(NailTarget.all[item.target].title)")
                    .accessibilityIdentifier("redo\(item.slot)")
            }
            if open, let estimate, let width = item.screen {
                if let suggestion = item.suggestedOpening {
                    Label("AI gợi ý \(decimalMM(suggestion)) mm · Bạn chọn \(decimalMM(width)) mm",
                          systemImage: "sparkles").font(.footnote).foregroundStyle(Color.nailMint)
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
                        .font(.footnote).foregroundStyle(.yellow)
                }
                if session.flags.contains(item.target) {
                    Label("Kiểm tra lại mép và vòm móng", systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.yellow).font(.footnote)
                }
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
                .foregroundStyle(.yellow).font(.footnote)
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
                .font(.subheadline.bold()).foregroundStyle(session.referenceNeedsReview(row.target) ? Color.yellow : Color.nailMint)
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
                lines.append("\(title) · \(decimalMM(e.arc)) mm · \(e.code.map { "Mã " + $0 } ?? "Ngoài bảng")\(flag)")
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
    @Environment(\.dismiss) private var dismiss
    @State private var records = [SizingSession]()
    @State private var archives = [ArchivedMeasurement]()
    @State private var archiveFailed = false
    @State private var failed = false
    var body: some View {
        NavigationStack {
            List {
                ForEach(records) { item in
                    NavigationLink {
                        SizingResults(session: item, saved: .constant(true))
                            .navigationTitle("Hồ sơ").navigationBarTitleDisplayMode(.inline)
                    } label: {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(item.mode.title).font(.headline)
                            Text(item.date.formatted(date: .abbreviated, time: .shortened)).foregroundStyle(.secondary)
                        }
                    }.accessibilityIdentifier("openRecord")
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
            }
            .overlay {
                if records.isEmpty && archives.isEmpty && !archiveFailed {
                    ContentUnavailableView(failed ? "Không đọc được hồ sơ" : "Chưa lưu lượt đo nào",
                                           systemImage: "tray", description: Text("Mở Đo bằng camera để xem lịch sử quét."))
                }
            }
            .navigationTitle("Hồ sơ trên màn hình").navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("Đóng") { dismiss() } }
            .onAppear {
                do { records = try SizingStore().load() } catch { failed = true }
                do { archives = try ArchivedMeasurement.load() } catch { archiveFailed = true }
            }
        }
    }
}
