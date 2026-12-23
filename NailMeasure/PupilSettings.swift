import SwiftUI

struct PupilSettings: View {
    @Binding var saved: Double
    @Environment(\.dismiss) private var dismiss
    @State private var input = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        TextField("PD hai mắt", text: $input)
                            .keyboardType(.decimalPad).accessibilityIdentifier("pdValue")
                        Text("mm").foregroundStyle(.secondary)
                    }
                    if !input.isEmpty && PupilDistance.parse(input) == nil {
                        Text("Nhập một số từ 40 đến 85 mm.").foregroundStyle(.yellow)
                    }
                } footer: {
                    Text("Chỉ nhập khoảng cách giữa hai đồng tử (PD) nếu bạn đã biết số đo của mình. Nếu chưa biết, giữ mặc định. PD khác với khoảng cách từ mắt đến màn hình.")
                }
                Section {
                    Button("Dùng mặc định") { saved = 0; dismiss() }.accessibilityIdentifier("clearPD")
                } footer: {
                    Text("Số này được lưu trên máy để ước tính khoảng cách bằng camera trước. CSV chỉ ghi có dùng PD riêng hay không.")
                }
            }
            .navigationTitle("Khoảng cách đồng tử").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Hủy") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Lưu") {
                        if let value = PupilDistance.parse(input) { saved = value; dismiss() }
                    }.disabled(PupilDistance.parse(input) == nil).accessibilityIdentifier("savePD")
                }
            }
            .onAppear { if saved > 0 { input = decimalMM(saved) } }
        }
    }
}
