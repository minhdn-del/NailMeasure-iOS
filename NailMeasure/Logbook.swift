import SwiftUI

let fingerNames = ["Cái","Trỏ","Giữa","Áp út","Út"]
func mm(_ v: Double) -> String { String(format: "%.2f", v).replacingOccurrences(of: ".", with: ",") }
func reference(_ text: String) -> Double? {
    let normalized = text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
    guard let v = Double(normalized), v.isFinite, v > 0, v < 100 else { return nil }
    return v
}
struct Entry: Identifiable, Codable {
    var id = UUID()
    var date = Date()
    let hand: Int
    let finger: Int
    let method: String
    let width: Double
    let length: Double
    let initialWidth: Double?
    let initialLength: Double?
    var refWidth: Double?
    var refLength: Double?
    let distance: Double
    let spread: Double
    let samples: Int
    let filtered: Bool
    // Where the LiDAR scale was read. Absent in records saved before 0.12.0.
    var depth: String?
    var label: String { fingerNames[finger] + (hand == 0 ? " trái" : " phải") }
    var csv: String {
        let fmt: (Double?) -> String = { v in v.map { String(format: "%.3f", locale: Locale(identifier:"en_US_POSIX"), $0) } ?? "" }
        let wError = refWidth.map { abs($0-width) }
        let lError = refLength.map { abs($0-length) }
        return [ISO8601DateFormatter().string(from: date),label,method,
                fmt(width),fmt(length),fmt(initialWidth),fmt(initialLength),fmt(refWidth),
                fmt(refLength),fmt(wError),fmt(lError),fmt(distance),fmt(spread),
                String(samples),filtered ? "1" : "0",depth ?? ""].joined(separator: ",")
    }
}

final class Logbook: ObservableObject {
    @Published private(set) var entries = [Entry]()
    @Published var message: String?
    private var unreadable = false
    private let file: URL

    init(file: URL = URL.applicationSupportDirectory.appendingPathComponent("measurements.json")) {
        self.file = file
        guard FileManager.default.fileExists(atPath: file.path) else { return }
        do { entries = try JSONDecoder().decode([Entry].self, from: Data(contentsOf: file)) }
        catch {
            unreadable = true
            message = "Không đọc được lịch sử đo. Tạm dừng lưu để giữ dữ liệu cũ."
        }
    }
    @discardableResult
    func save(_ entries: [Entry]) -> Bool {
        guard !unreadable else {
            message = "Lịch sử chưa đọc được. Hãy mở lại ứng dụng trước khi lưu."
            return false
        }
        do {
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(entries).write(to: file, options: [.atomic,.completeFileProtection])
            self.entries = entries
            return true
        } catch {
            message = "Không thể lưu kết quả trên iPhone."
            return false
        }
    }
    func export() throws -> URL {
        let path = URL.temporaryDirectory.appendingPathComponent("Do-mong.csv")
        let header = "time_utc,finger,method,width_mm,length_mm,auto_width_mm,auto_length_mm,reference_width_mm,reference_length_mm,absolute_width_error_mm,absolute_length_error_mm,distance_mm,p90_p10_mm,samples,filtered,depth_source"
        let csv = "\u{FEFF}" + ([header] + entries.map(\.csv)).joined(separator: "\r\n")
        try Data(csv.utf8).write(to: path, options: [.atomic, .completeFileProtection])
        return path
    }
}

extension ScanRoute {
    mutating func save(_ reading: Reading, for target: NailTarget, in log: Logbook) -> Bool {
        guard current == target, saved == nil else { return false }
        let entry = Entry(hand:target.hand,finger:target.finger,method:"Quét video",
                          width:reading.width,length:reading.length,
                          initialWidth:reading.width,initialLength:reading.length,
                          refWidth:nil,refLength:nil,distance:reading.distance,spread:reading.spread,
                          samples:reading.samples,filtered:reading.filtered,depth:reading.source.rawValue)
        log.message = nil
        guard log.save([entry]+log.entries) else { return false }
        confirm(entry.id,for:target)
        return saved == entry.id
    }
}

/// Finger, straight width and length in fixed columns. A ruler reading adds its own lines.
struct ScanLine: View {
    let name: String
    var note = ""
    let width, length: String
    var strong = true
    @ScaledMetric(relativeTo: .body) private var scaled: CGFloat = 62
    private var column: CGFloat { min(scaled, 96) }
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(name).fontWeight(strong ? .bold : .regular)
            Text(note).font(.caption).foregroundStyle(.secondary)
            Spacer(minLength: 0)
            Text(width).fontWeight(strong ? .bold : .medium).frame(width: column, alignment: .trailing)
            Text(length).fontWeight(strong ? .bold : .medium).frame(width: column, alignment: .trailing)
        }
        .fontDesign(.rounded).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
        .accessibilityElement(children: .combine)
    }
}

struct History: View {
    @ObservedObject var log: Logbook
    @Environment(\.dismiss) private var dismiss
    @State private var share: URL?
    @State private var delete: Entry?
    private struct Day: Identifiable { let id: String; var rows: [Entry] }
    // Newest first, one group per day.
    private var days: [Day] {
        log.entries.reduce(into: [Day]()) { list, row in
            let day = Paper.date(row.date)
            if let index = list.firstIndex(where: { $0.id == day }) { list[index].rows.append(row) }
            else { list.append(Day(id: day, rows: [row])) }
        }
    }
    // How far the camera was from a ruler, over every compared entry.
    private var errors: [Double] {
        log.entries.compactMap { row in row.refWidth.map { abs(row.width-$0) } }
    }

    @ViewBuilder private var accuracy: some View {
        let list = errors
        if !list.isEmpty {
            let mean = list.reduce(0,+)/Double(list.count)
            // Each entry shows a signed difference. These two are sizes without the sign.
            Section("Độ lớn lệch ngang so với thước · mm") {
                LabeledContent("Số lần đối chứng", value: "\(list.count)")
                LabeledContent("Trung bình", value: mm(mean))
                LabeledContent("Nhiều nhất", value: mm(list.max() ?? 0))
            }.monospacedDigit()
        }
    }

    private func record(_ row: Entry) -> some View {
        VStack(spacing: 5) {
            ScanLine(name: row.label, note: Paper.time(row.date), width: mm(row.width), length: mm(row.length))
            if row.refWidth != nil || row.refLength != nil { compared(row) }
            HStack(spacing: 12) {
                Label("\(Int(row.distance.rounded())) mm", systemImage: "arrow.up.and.down")
                if row.depth == DepthSource.nearby.rawValue {
                    Label("Độ sâu ở da", systemImage: "square.stack.3d.down.right")
                }
                if row.method != "Quét video" { Text(row.method) }
                Spacer(minLength: 0)
            }.font(.caption2.monospacedDigit()).foregroundStyle(.secondary).lineLimit(1)
        }.padding(.vertical, 2)
    }

    @ViewBuilder private func compared(_ row: Entry) -> some View {
        let width: String = row.refWidth.map { mm($0) } ?? "–"
        let length: String = row.refLength.map { mm($0) } ?? "–"
        let widthError: String = row.refWidth.map { Paper.signed(row.width-$0) } ?? "–"
        let lengthError: String = row.refLength.map { Paper.signed(row.length-$0) } ?? "–"
        ScanLine(name: "Thước", width: width, length: length, strong: false).foregroundStyle(.secondary)
        ScanLine(name: "Lệch", width: widthError, length: lengthError, strong: false).foregroundStyle(.teal)
    }

    var body: some View {
        NavigationStack {
            List {
                if log.entries.isEmpty {
                    ContentUnavailableView("Chưa có lần đo", systemImage: "ruler",
                        description: Text("Quét một móng để lưu kết quả đầu tiên."))
                } else {
                    accuracy
                    ForEach(days) { group in
                        Section {
                            ForEach(group.rows) { row in
                                record(row).swipeActions {
                                    Button("Xóa", role: .destructive) { delete = row }
                                }
                            }
                        } header: {
                            ScanLine(name: group.id, width: "Ngang", length: "Dài", strong: false).textCase(nil)
                        }
                    }
                }
            }
            .navigationTitle("Lịch sử đo")
            .toolbar {
                ToolbarItem(placement:.cancellationAction) { Button("Đóng") { dismiss() } }
                ToolbarItem(placement:.primaryAction) {
                    if let share { ShareLink(item: share) { Label("Xuất CSV", systemImage:"square.and.arrow.up") } }
                }
            }
            .onChange(of: log.entries.map(\.id), initial: true) { _, _ in
                share = log.entries.isEmpty ? nil : try? log.export()
            }
            .confirmationDialog("Xóa lần đo này?", isPresented: Binding(get: {delete != nil},set:{ if !$0 {delete = nil} }),
                                titleVisibility: .visible, presenting: delete) { row in
                Button("Xóa",role:.destructive) { log.save(log.entries.filter { $0.id != row.id }) }
            }
        }
    }
}
