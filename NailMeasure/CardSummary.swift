import SwiftUI

struct CardSummary: View {
    let record: CardRecord
    @State private var copied = false
    private var hand: String { record.left ? "Tay trái" : "Tay phải" }
    private var group: String {
        if record.rows.count < 5 { return "Chưa đo ngón cái" }
        if let code = record.set { return "Bộ " + code }
        return "Chọn từng ngón"
    }
    private var copyText: String {
        var lines = ["\(hand) · \(group) · \(record.arch.title)",
                     "\(record.chart) · Đệm \(mm(record.buffer)) mm · Size tham khảo"]
        if record.simulated { lines.insert("SỐ LIỆU MÔ PHỎNG",at:0) }
        if let shade = record.shade { lines.append("Màu thử · \(shade)") }
        for row in record.rows {
            let source = row.finger == 0 ? "kính" : "ảnh thẻ"
            let code = row.code.map { "mã " + $0 } ?? "ngoài bảng"
            lines.append("\(fingerNames[row.finger]) (\(source)) · ngang \(decimalMM(row.flat)) mm · cung \(decimalMM(row.arc)) mm · \(code)" + (row.review ? " · kiểm tra lại" : ""))
        }
        lines.append("Cần thử phom móng trước khi đặt.")
        return lines.joined(separator:"\n")
    }
    var body: some View {
        VStack(alignment:.leading,spacing:10) {
            HStack {
                Text(hand).font(.title2.bold())
                Spacer()
                Text(group).font(.subheadline.weight(.medium)).foregroundStyle(Color.nailMint)
            }
            Text(record.arch.title + (record.shade.map { " · " + $0 } ?? "")).foregroundStyle(.secondary)
            Grid(alignment:.trailing,horizontalSpacing:12,verticalSpacing:0) {
                GridRow {
                    Text("Ngón").gridColumnAlignment(.leading)
                    Text("Ngang")
                    Text("Cung")
                    Text("Mã")
                }.font(.footnote).foregroundStyle(.secondary).padding(.bottom,6)
                ForEach(record.rows,id:\.finger) { row in
                    Divider()
                    GridRow {
                        HStack(spacing:4) {
                            Text(fingerNames[row.finger])
                            if row.review {
                                Image(systemName:"exclamationmark.triangle.fill").font(.caption2)
                                    .foregroundStyle(.yellow).accessibilityLabel("Kiểm tra lại")
                            }
                        }.frame(minHeight:44)
                        Text(decimalMM(row.flat))
                        Text(decimalMM(row.arc)).bold()
                        Text(row.code ?? "—").bold().foregroundStyle(Color.nailMint)
                    }.monospacedDigit()
                }
            }
            .frame(maxWidth:.infinity).padding(12)
            .background(.white.opacity(0.07),in:RoundedRectangle(cornerRadius:18))
            .accessibilityIdentifier("cardTable")
            Text("Đơn vị mm · Bốn ngón từ ảnh thẻ" + (record.rows.count == 5 ? " · Ngón cái đo trên kính" : ""))
                .font(.footnote).foregroundStyle(.secondary)
            if record.rows.contains(where: { $0.review }) {
                Label("Kiểm tra lại ngón sát ranh mã hoặc có số đo bất thường.",systemImage:"exclamationmark.triangle")
                    .font(.footnote).foregroundStyle(.yellow)
            }
            Text("\(record.chart) · Đệm \(mm(record.buffer)) mm. Cung và mã chỉ là ước tính. Thẻ khác độ cao với móng sẽ làm lệch kết quả. Hãy thử phom trước khi đặt.")
                .font(.footnote).foregroundStyle(.secondary)
            HStack {
                Button {
                    UIPasteboard.general.string = copyText
                    copied = true
                } label: {
                    Label(copied ? "Đã chép" : "Sao chép",systemImage:copied ? "checkmark" : "doc.on.doc")
                        .frame(maxWidth:.infinity,minHeight:44)
                }.accessibilityIdentifier("copyCard")
                ShareLink(item:copyText) {
                    Label("Chia sẻ",systemImage:"square.and.arrow.up").frame(maxWidth:.infinity,minHeight:44)
                }
            }.font(.subheadline.bold()).background(.white.opacity(0.06),in:Capsule())
        }
        .onChange(of:copyText) { _,_ in copied = false }
    }
}

struct CardHistory: View {
    @Environment(\.dismiss) private var dismiss
    @State private var records = [CardRecord]()
    @State private var failed = false
    var body: some View {
        NavigationStack {
            List(records) { item in
                NavigationLink {
                    ScrollView {
                        if item.simulated { Text("Ảnh mô phỏng").foregroundStyle(.yellow) }
                        CardSummary(record:item).padding()
                    }.navigationTitle("Kết quả ảnh").navigationBarTitleDisplayMode(.inline)
                } label: {
                    VStack(alignment:.leading,spacing:6) {
                        Text("\(item.left ? "Tay trái" : "Tay phải") · \(item.rows.count) ngón" + (item.simulated ? " · Mô phỏng" : ""))
                            .font(.headline)
                        Text(item.date.formatted(date:.abbreviated,time:.shortened)).foregroundStyle(.secondary)
                    }
                }.accessibilityIdentifier("openCardRecord")
            }
            .overlay {
                if records.isEmpty {
                    ContentUnavailableView(failed ? "Không đọc được hồ sơ" : "Chưa có hồ sơ ảnh",
                        systemImage:"rectangle.stack",description:Text("Ứng dụng lưu kết quả đo bằng thẻ, không lưu hình chụp."))
                }
            }
            .navigationTitle("Hồ sơ đo bằng thẻ").navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("Đóng") { dismiss() } }
            .onAppear {
                do { records = try CardStore().load() } catch { failed = true }
            }
        }
    }
}
