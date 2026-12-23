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

struct History: View {
    @ObservedObject var log: Logbook
    @Environment(\.dismiss) private var dismiss
    @State private var share: URL?
    @State private var delete: Entry?
    var body: some View {
        NavigationStack {
            List {
                if log.entries.isEmpty {
                    ContentUnavailableView("Chưa có lần đo", systemImage: "ruler",
                        description: Text("Quét một móng để lưu kết quả đầu tiên."))
                } else {
                    let errors = log.entries.compactMap { r in r.refWidth.map { abs(r.width-$0) } }
                    if !errors.isEmpty {
                        Section("Bề ngang · \(errors.count) lần có đối chứng") {
                            LabeledContent("Sai số tuyệt đối TB", value: "\(mm(errors.reduce(0,+)/Double(errors.count))) mm")
                            LabeledContent("Lệch nhiều nhất", value: "\(mm(errors.max() ?? 0)) mm")
                        }
                    }
                    Section("Gần nhất trước · đơn vị mm") {
                        ForEach(log.entries) { row in
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    Text(row.label).bold()
                                    Spacer()
                                    Text(row.date.formatted(date:.numeric,time:.shortened)).font(.caption)
                                }
                                Text("Ngang \(mm(row.width))   ·   Dài \(mm(row.length))").monospacedDigit()
                                if let v = row.refWidth {
                                    Text("Thước \(mm(v))   ·   Lệch ngang \(mm(abs(row.width-v)))").foregroundStyle(.teal)
                                }
                                if let v = row.refLength {
                                    Text("Thước \(mm(v))   ·   Lệch dài \(mm(abs(row.length-v)))").foregroundStyle(.teal)
                                }
                                Text("\(row.method) · \(Int(row.distance.rounded())) mm đến máy\(row.depth == DepthSource.nearby.rawValue ? " · độ sâu ở da sát móng" : "")")
                                    .font(.footnote).foregroundStyle(.secondary)
                            }.swipeActions {
                                Button("Xóa", role: .destructive) { delete = row }
                            }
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
