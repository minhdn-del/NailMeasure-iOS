import SwiftUI

struct ReferenceArcScreen: View {
    let target: Int
    let existing: Double?
    let save: (Double?) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    private var value: Double? {
        guard let n = reference(text), (1...40).contains(n) else { return nil }
        return n
    }
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        TextField("VD 12,5", text: $text)
                            .keyboardType(.decimalPad).accessibilityIdentifier("referenceMM")
                        Text("mm").foregroundStyle(.secondary)
                    }
                } header: { Text(NailTarget.all[target].title) } footer: {
                    Text("Đánh dấu hai mép trên băng mỏng ôm theo vòm tại chỗ rộng nhất. Trải phẳng băng rồi đo giữa hai dấu. Nhập số từ 1 đến 40 mm.")
                }
                Section {
                    Button("Ghi số đối chứng") { if let value { save(value); dismiss() } }
                        .disabled(value == nil).accessibilityIdentifier("recordReference")
                    if existing != nil {
                        Button("Bỏ số đối chứng", role: .destructive) { save(nil); dismiss() }
                    }
                } footer: {
                    Text("Số đối chứng dùng để tính chênh lệch. Ứng dụng giữ nguyên thuật toán và mã size.")
                }
            }
            .navigationTitle("Đối chứng cung móng").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Hủy") { dismiss() } } }
            .onAppear { if let existing { text = mm(existing) } }
        }
    }
}

extension EyeReading {
    var label: String {
        let value = Int(mm.rounded())
        switch origin {
        case .camera: return "Mắt ≈ \(value) mm" + (customIPD == true ? " · PD riêng" : "")
        case .manualDefault: return "Mặc định \(value) mm"
        case .fallback: return "Dự phòng \(value) mm"
        case .simulation: return "Mô phỏng \(value) mm"
        }
    }
}
