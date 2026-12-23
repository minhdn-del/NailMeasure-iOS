import SwiftUI
import PhotosUI
import AVFoundation

struct CardStart: View {
    @Binding var left: Bool
    let accept: (CardPhoto) -> Void
    @State private var library: PhotosPickerItem?
    @State private var camera = false
    @State private var captured: UIImage?
    @State private var working = false
    @State private var message: String?
    @State private var history = false

    var body: some View {
        ScrollView {
            VStack(spacing:14) {
                Picker("Tay cần đo",selection:$left) {
                    Text("Tay trái").tag(true)
                    Text("Tay phải").tag(false)
                }.pickerStyle(.segmented).accessibilityIdentifier("cardHand")
                CardDiagram(left:left).frame(height:208).clipShape(RoundedRectangle(cornerRadius:20))
                Text("Một ảnh, bốn ngón").font(.title2.bold())
                Text("Đặt thẻ trống nằm ngang phía trên bốn đầu ngón. Kê mặt thẻ ngang tầm mặt móng và chụp thẳng từ trên xuống.")
                    .multilineTextAlignment(.center)
                Text("Dùng thẻ ID-1 85,60 × 53,98 mm, thấy đủ bốn góc. Tránh thẻ có số hoặc thông tin cá nhân.")
                    .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                if working {
                    ProgressView("Đang tìm thẻ và viền móng…").padding()
                } else {
                    Button { requestCamera() } label: {
                        Label("Chụp bốn ngón",systemImage:"camera")
                    }.buttonStyle(MintButton()).accessibilityIdentifier("captureCard")
                    PhotosPicker(selection:$library,matching:.images) {
                        Label("Chọn ảnh có sẵn",systemImage:"photo").frame(minHeight:44)
                    }.accessibilityIdentifier("pickCard")
                    #if targetEnvironment(simulator)
                    if CommandLine.arguments.contains("--card-fixture") {
                        Button("Mẫu mô phỏng") {
                            if let sample = CardDiagram.fixture(left:left) { accept(sample) }
                        }.accessibilityIdentifier("cardFixture")
                    }
                    #endif
                }
                Text("Thử nghiệm · Ảnh chỉ xử lý trên iPhone. Ứng dụng chỉ lưu số đo và lựa chọn của bạn khi bạn bấm lưu.")
                    .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
            }.padding(.horizontal,20).padding(.vertical,10).disabled(working)
        }
        .toolbar {
            ToolbarItem(placement:.topBarTrailing) {
                Button { history = true } label: { Label("Hồ sơ ảnh",systemImage:"clock.arrow.circlepath") }
                    .accessibilityIdentifier("cardHistory")
            }
        }
        .sheet(isPresented:$history) { CardHistory() }
        .fullScreenCover(isPresented:$camera,onDismiss: {
            if let image = captured {
                captured = nil
                working = true
                Task { finish(await Task.detached(priority:.userInitiated) { CardPhoto.fromCamera(image) }.value) }
            }
        }) {
            NailPhotoCamera { image in captured = image; camera = false }.ignoresSafeArea()
        }
        .task(id:library) {
            guard let library else { return }
            working = true
            guard let data = try? await library.loadTransferable(type:Data.self) else { finish(nil); return }
            let photo = await Task.detached(priority:.userInitiated) { CardPhoto.fromLibrary(data) }.value
            if !Task.isCancelled { finish(photo) }
        }
        .alert("Chưa thể dùng ảnh",isPresented:Binding(get:{message != nil},set:{ if !$0 { message = nil } })) {
            Button("Đóng") {}
        } message: { Text(message ?? "") }
    }

    private func finish(_ photo: CardPhoto?) {
        working = false
        if let photo { accept(photo) }
        else {
            library = nil
            message = "Chọn ảnh rõ, có cạnh ngắn ít nhất 480 pixel và thấy đủ thẻ cùng bốn móng."
        }
    }
    private func requestCamera() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera),
              UIImagePickerController.isCameraDeviceAvailable(.rear) else {
            message = "Không có camera sau. Bạn có thể chọn ảnh có sẵn."
            return
        }
        Task {
            if await AVCaptureDevice.requestAccess(for:.video) { camera = true }
            else { message = "Chọn ảnh có sẵn hoặc bật quyền camera trong Cài đặt." }
        }
    }
}
