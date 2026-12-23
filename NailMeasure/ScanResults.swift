import SwiftUI

struct ScanResults: View {
    @ObservedObject var log: Logbook
    let route: ScanRoute
    let close: () -> Void
    let retake: (NailTarget) -> Void
    @State private var referenceEntry: Entry?
    @State private var history = false

    private func record(_ target: NailTarget) -> Entry? {
        guard let id = route.completed[target] else { return nil }
        return log.entries.first { $0.id == id }
    }
    private var count: Int { route.targets.compactMap(record).count }
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Label("Đã lưu \(count)/\(route.targets.count) móng",
                          systemImage: count == route.targets.count ? "checkmark.circle.fill" : "hand.raised")
                        .font(.headline).foregroundStyle(Color.nailMint)
                    Text("Ngang thẳng và dài, mm · Chưa tính độ cong")
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                ForEach(0..<2,id:\.self) { side in
                    let targets = route.targets.filter { $0.hand == side }
                    if !targets.isEmpty {
                        Section {
                            ForEach(targets) { target in
                                if let entry = record(target) {
                                    Menu {
                                        Button { referenceEntry = entry } label: {
                                            Label("Đối chiếu với thước",systemImage:"ruler")
                                        }
                                        Button { retake(target) } label: {
                                            Label("Quét lại",systemImage:"arrow.clockwise")
                                        }
                                    } label: {
                                        HStack(spacing:10) {
                                            ScanLine(name:fingerNames[target.finger],width:mm(entry.width),length:mm(entry.length))
                                            Image(systemName:"ellipsis.circle").foregroundStyle(Color.nailMint)
                                        }
                                        .frame(minHeight:44).foregroundStyle(.white)
                                    }
                                    .tint(.white)
                                    .accessibilityLabel(target.title)
                                    .accessibilityValue("Ngang \(mm(entry.width)) milimét, dài \(mm(entry.length)) milimét")
                                    .accessibilityHint("Quét lại hoặc nhập số đo từ thước")
                                } else {
                                    Button { retake(target) } label: {
                                        HStack {
                                            Text(fingerNames[target.finger]).foregroundStyle(.white)
                                            Spacer()
                                            Label("Quét bổ sung",systemImage:"viewfinder")
                                        }.frame(minHeight:44)
                                    }
                                }
                            }
                        } header: {
                            HStack(spacing:10) {
                                ScanLine(name:side == 0 ? "Tay trái" : "Tay phải",width:"Ngang",length:"Dài",strong:false)
                                Image(systemName:"ellipsis.circle").hidden()
                            }.textCase(nil)
                        }
                    }
                }
                Button { history = true } label: { Label("Lịch sử và xuất CSV",systemImage:"clock.arrow.circlepath") }
            }
            .navigationTitle("Kết quả")
            .toolbar { Button("Xong",action:close) }
            .sheet(item:$referenceEntry) { item in ReferenceForm(log:log,entry:item) }
            .sheet(isPresented:$history) { History(log:log) }
        }
    }
}

struct ReferenceForm: View {
    @ObservedObject var log: Logbook
    let entry: Entry
    @Environment(\.dismiss) private var dismiss
    @State private var width = ""
    @State private var length = ""
    @State private var error: String?
    var body: some View {
        NavigationStack {
            Form {
                Section("Quét video · mm") {
                    LabeledContent("Ngang thẳng",value:mm(entry.width))
                    LabeledContent("Chiều dài",value:mm(entry.length))
                }
                Section {
                    field("Ngang (mm)",text:$width,measured:entry.width)
                    field("Dài (mm)",text:$length,measured:entry.length)
                } header: { Text("Theo thước") } footer: {
                    Text("Đo thẳng giữa hai mép móng tại chỗ rộng nhất. Để trống nếu chưa đo. Giữ nguyên số đo từ camera.")
                }
                if let error { Text(error).foregroundStyle(.orange) }
            }
            .navigationTitle(entry.label).navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement:.cancellationAction) { Button("Hủy") { dismiss() } }
                ToolbarItem(placement:.confirmationAction) {
                    Button("Lưu",action:save)
                        .disabled((!width.isEmpty && reference(width) == nil) ||
                                  (!length.isEmpty && reference(length) == nil))
                }
            }
            .onAppear {
                width = entry.refWidth.map { String($0).replacingOccurrences(of:".",with:",") } ?? ""
                length = entry.refLength.map { String($0).replacingOccurrences(of:".",with:",") } ?? ""
            }
        }
    }

    private func field(_ label: String, text: Binding<String>, measured: Double) -> some View {
        VStack(alignment:.leading,spacing:5) {
            Text(label).font(.subheadline)
            TextField("Chưa nhập",text:text).keyboardType(.decimalPad).accessibilityLabel(label)
            if let v = reference(text.wrappedValue) {
                Text("Lệch \(mm(abs(v-measured))) mm").font(.caption).foregroundStyle(Color.nailMint)
            } else if !text.wrappedValue.isEmpty {
                Text("Nhập số lớn hơn 0 và nhỏ hơn 100.").font(.caption).foregroundStyle(.orange)
            }
        }
    }

    private func save() {
        var rows = log.entries
        guard let i = rows.firstIndex(where:{ $0.id == entry.id }) else {
            error = "Không tìm thấy lần đo này."
            return
        }
        rows[i].refWidth = reference(width)
        rows[i].refLength = reference(length)
        if log.save(rows) { dismiss() } else { error = log.message }
    }
}
