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

/// Reference arcs for every measured nail of a record, typed in one pass during a field trial.
/// The app's own numbers stay out of sight here, so the tape is read without knowing what to expect.
struct ReferenceTable: View {
    let targets: [Int]
    let existing: [Int: Double]
    /// Only the nails whose reference changed. Nil takes a reference away.
    let save: ([(target: Int, mm: Double?)]) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var texts = [Int: String]()
    @FocusState private var focus: Int?

    private func blank(_ target: Int) -> Bool {
        (texts[target] ?? "").trimmingCharacters(in: .whitespaces).isEmpty
    }
    private func value(_ target: Int) -> Double? {
        guard let n = reference(texts[target] ?? ""), (1...40).contains(n) else { return nil }
        return n
    }
    private var changes: [(target: Int, mm: Double?)] {
        targets.compactMap { target in
            if blank(target) { return existing[target] == nil ? nil : (target, nil) }
            // A stored number shown rounded is left exactly as it was stored.
            if let known = existing[target], texts[target] == mm(known) { return nil }
            guard let mm = value(target), existing[target] != mm else { return nil }
            return (target, mm)
        }
    }
    private var ready: Bool { targets.allSatisfy { blank($0) || value($0) != nil } && !changes.isEmpty }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    ForEach(targets, id: \.self) { target in
                        HStack {
                            Text(NailTarget.all[target].title)
                            Spacer()
                            TextField("mm", text: Binding(get: { texts[target] ?? "" }, set: { texts[target] = $0 }))
                                .keyboardType(.decimalPad).multilineTextAlignment(.trailing).frame(width: 96)
                                .monospacedDigit().focused($focus, equals: target)
                                .foregroundStyle(blank(target) || value(target) != nil ? Color.primary : Color.orange)
                                .accessibilityIdentifier("referenceRow\(target)")
                        }
                    }
                } footer: {
                    Text("Đánh dấu hai mép trên băng mỏng ôm theo vòm tại chỗ rộng nhất. Trải phẳng băng rồi đo giữa hai dấu. Nhập số từ 1 đến 40 mm, để trống ngón chưa đo.")
                }
            }
            .navigationTitle("Số đo đối chứng").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Hủy") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Ghi") { save(changes); dismiss() }.disabled(!ready).accessibilityIdentifier("recordReferences")
                }
                // The number pad has no key that moves on.
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Ngón tiếp") {
                        guard let focus, let index = targets.firstIndex(of: focus) else { return }
                        self.focus = index + 1 < targets.count ? targets[index + 1] : nil
                    }
                }
            }
            .onAppear {
                for target in targets { if let known = existing[target] { texts[target] = mm(known) } }
            }
        }
    }
}

extension EyeReading {
    var short: String {
        let value = "\(Int(mm.rounded()))"
        switch origin {
        case .camera: return "≈ " + value + (customIPD == true ? " · PD riêng" : "")
        case .manualDefault: return value
        case .fallback: return value + " dự phòng"
        case .simulation: return value + " mô phỏng"
        }
    }
}
