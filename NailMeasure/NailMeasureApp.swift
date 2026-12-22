import SwiftUI
import AVFoundation

@main
struct NailMeasureApp: App {
    var body: some Scene {
        WindowGroup { Home().tint(Color(red:0.02,green:0.46,blue:0.40)) }
    }
}

struct Home: View {
    @StateObject private var camera = Camera()
    @StateObject private var log = Logbook()
    @Environment(\.scenePhase) private var phase
    @State private var history = false
    @State private var help = false
    @State private var hand = 0
    @State private var filtered = false
    @State private var delay = false
    @State private var countdown = 0
    @State private var pending: Task<Void, Never>?
    private var guidance: String {
        if let cm = camera.distance {
            if cm < 22 { return "Lùi máy ra một chút" }
            if cm > 38 { return "Đưa máy lại gần" }
        }
        return "Giữ máy song song với móng"
    }
    var body: some View {
        NavigationStack {
            Group {
                if let shot = camera.shot {
                    Overview(shot: shot, log: log, hand: hand, retake: {
                        camera.shot = nil
                        camera.open()
                    })
                } else {
                    cameraScreen
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { history = true } label: { Image(systemName: "clock.arrow.circlepath") }
                        .accessibilityLabel("Lịch sử đo")
                }
            }
            .sheet(isPresented: $history) { History(log: log) }
            .sheet(isPresented: $help) { Help(filtered:$filtered) }
            .alert("Lưu số đo", isPresented: Binding(get:{log.message != nil}, set:{if !$0 {log.message=nil}})) {
                Button("Đóng") { log.message = nil }
            } message: { Text(log.message ?? "") }
        }
        .onAppear {
            #if targetEnvironment(simulator)
            if CommandLine.arguments.contains("--fixture") {
                camera.shot = SimulatorCheck.capture()
                return
            }
            #endif
            camera.open()
        }
        .onChange(of: phase) { _, value in
            if value == .active {
                if camera.shot == nil && !camera.ready { camera.open() }
            } else if value == .background {
                cancelTimer()
                camera.stop()
            }
        }
        .onChange(of: history) { _, v in if v { cancelTimer() } }
        .onChange(of: help) { _, v in if v { cancelTimer() } }
    }
    private func cancelTimer() {
        pending?.cancel()
        countdown = 0
    }
    private func shutter() {
        if countdown > 0 { cancelTimer(); return }
        if !delay { camera.capture(filtered: filtered); return }
        countdown = 3
        pending = Task { @MainActor in
            while countdown > 0 {
                do { try await Task.sleep(for: .seconds(1)) } catch { return }
                countdown -= 1
            }
            if !Task.isCancelled { camera.capture(filtered: filtered) }
        }
    }
    private var cameraScreen: some View {
        VStack(spacing: 12) {
            Picker("Bàn tay",selection:$hand) {
                Text("Tay trái").tag(0)
                Text("Tay phải").tag(1)
            }.pickerStyle(.segmented).padding(.horizontal)
            ZStack {
                Color.black
                if camera.ready {
                    LivePreview(session: camera.session)
                    Image(systemName:"plus").foregroundStyle(.white).shadow(radius:2)
                    VStack {
                        if let cm = camera.distance {
                            Text("LiDAR   ·   \(cm) cm").monospacedDigit().bold().padding(9)
                                .background(.black.opacity(0.62), in: Capsule())
                        }
                        Spacer()
                        Text(guidance).font(.subheadline.bold()).padding(10)
                            .background(.black.opacity(0.65), in: Capsule())
                    }.padding(12).foregroundStyle(.white)
                }
                if let issue = camera.error {
                    VStack(spacing:16) {
                        Image(systemName: "camera.metering.unknown").font(.largeTitle)
                        Text(issue).multilineTextAlignment(.center)
                        Button(camera.blocked ? "Mở Cài đặt" : "Thử lại") {
                            if camera.blocked { UIApplication.shared.open(URL(string:UIApplication.openSettingsURLString)!) }
                            else { camera.open() }
                        }.buttonStyle(.borderedProminent)
                    }.padding(22).foregroundStyle(.white).background(.black.opacity(0.88),in: RoundedRectangle(cornerRadius:22))
                } else if camera.busy || !camera.ready {
                    ProgressView(camera.busy ? "Đang đo từng móng…" : "Đang mở LiDAR…")
                        .tint(.white).foregroundStyle(.white).padding(20)
                        .background(.black.opacity(0.75), in: RoundedRectangle(cornerRadius:18))
                }
                if countdown > 0 {
                    Text(countdown.description).font(.system(size:82,weight:.medium,design:.rounded)).foregroundStyle(.white).shadow(radius:6)
                }
            }.aspectRatio(0.75,contentMode:.fit).clipShape(RoundedRectangle(cornerRadius:24))
             .padding(.horizontal,12).frame(maxHeight:.infinity)
            Text("Đặt úp tay, ngón hướng lên. Chụp riêng ngón cái.")
                .font(.subheadline).multilineTextAlignment(.center).padding(.horizontal)
            HStack {
                Button { delay.toggle() } label: {
                    VStack { Image(systemName:"timer").font(.title2); Text(delay ? "Hẹn 3 giây" : "Hẹn giờ").font(.caption) }
                        .frame(width:85,height:60)
                }.disabled(countdown > 0 || camera.busy)
                Spacer()
                Button(action: shutter) {
                    ZStack {
                        Circle().stroke(lineWidth:3)
                        Circle().padding(6)
                        Image(systemName: countdown == 0 ? "camera.fill" : "xmark").font(.title2).foregroundStyle(.white)
                    }.frame(width:76,height:76)
                }.disabled(!camera.ready || camera.busy || camera.error != nil)
                 .accessibilityLabel(countdown > 0 ? "Hủy hẹn" : "Chụp và đo")
                Spacer()
                Button { help = true } label: {
                    VStack { Image(systemName:"questionmark.circle").font(.title2); Text("Cách đo").font(.caption) }
                        .frame(width:85,height:60)
                }
            }.padding(.horizontal,22).padding(.bottom,8)
        }.navigationTitle("Đo móng").navigationBarTitleDisplayMode(.inline)
    }
}

struct Help: View {
    @Binding var filtered: Bool
    @Environment(\.dismiss) var dismiss
    var body: some View {
        NavigationStack {
            List {
                Section("1 · Chụp") {
                    Text("Đặt 4 ngón hơi tách trên nền mờ, đủ sáng. Đưa các móng vào giữa khung, cách máy khoảng 25–35 cm. Giữ phẳng và tránh bóng đèn phản chiếu.")
                    Text("Chụp riêng ngón cái hoặc ngón bị bỏ sót. Có thể hẹn 3 giây để giảm rung.")
                }
                Section("2 · Kiểm tra mốc") {
                    Text("Chạm hình móng để phóng to. Đặt hai mốc ngang vào hai mép chỗ rộng nhất, hai mốc dọc vào đầu và gốc lộ ra. Có thể chạm vị trí thiếu để tự đặt mốc.")
                }
                Section("3 · Kiểm tra sai số") {
                    Text("Đo ngang thẳng bằng thước, tránh đo theo đường cong. Nhập số thước rồi lưu. Nhấc tay, đặt lại và chụp 3 lần. Lịch sử có thể xuất CSV.")
                    Text("Bản thử chỉ ước tính hình chiếu thẳng. Nghiêng tay hoặc viền nhận sai sẽ làm thay đổi kết quả. Ảnh chỉ xử lý trên máy, không lưu vào lịch sử.")
                }
                Section {
                    Toggle("Lọc độ sâu",isOn:$filtered)
                } footer: { Text("Mặc định tắt. Thử bật nếu LiDAR thường xuyên thiếu điểm. Cách lọc có thể ảnh hưởng số đo và được ghi trong CSV.") }
            }.navigationTitle("Cách đo").navigationBarTitleDisplayMode(.inline)
             .toolbar { Button("Xong") { dismiss() } }
        }
    }
}
