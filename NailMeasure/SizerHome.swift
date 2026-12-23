import SwiftUI

struct MintButton: ButtonStyle {
    @Environment(\.isEnabled) private var enabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.headline).multilineTextAlignment(.center)
            .padding(.horizontal, 22).padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 54)
            .foregroundStyle(Color.nailInk).background(Color.nailMint, in: Capsule())
            .opacity(enabled ? (configuration.isPressed ? 0.75 : 1) : 0.42)
    }
}

extension SizingMode {
    var title: String {
        switch self {
        case .left: return "Tay trái"
        case .right: return "Tay phải"
        case .both: return "Cả hai tay"
        case .trialA: return "A · Cố định tâm"
        case .trialB: return "B · Dịch tâm"
        }
    }
}

private struct NailDemo: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var open = true
    var body: some View {
        ZStack {
            Circle().fill(.radialGradient(colors: [Color.nailMint.opacity(0.16),.clear],
                                           center: .center, startRadius: 18, endRadius: 109))
            Capsule().fill(.linearGradient(colors: [.white.opacity(0.02),.white.opacity(0.18)],
                                             startPoint: .bottom, endPoint: .top))
                .frame(width: 106, height: 188).offset(y: 40)
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(.linearGradient(colors: [Color(red: 0.99,green: 0.86,blue: 0.78),
                        Color(red: 0.84,green: 0.47,blue: 0.49)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(alignment: .leading) {
                    Capsule().fill(.white.opacity(0.5)).frame(width: 5, height: 42).padding(.leading, 10)
                }
                .frame(width: 74, height: 98).offset(y: 14)
            HStack(spacing: 0) {
                Rectangle().frame(width: 1.5)
                Image(systemName: "arrow.left.and.right")
                    .resizable().frame(width: open ? 124 : 62, height: 13).padding(.horizontal, 6).offset(y: -68)
                Rectangle().frame(width: 1.5)
            }.foregroundStyle(Color.nailMint).frame(height: 176)
        }.frame(height: 196).clipped().accessibilityHidden(true)
            .onAppear {
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 1.2).delay(0.3)) { open = false }
            }
    }
}

struct SizerHome: View {
    @StateObject private var service = PhysicalDisplayService()
    @State private var session: SizingSession?
    @State private var camera = false
    @State private var card = false
    @State private var history = false
    @State private var calibrate = false
    @State private var options = false
    @State private var editPD = false
    @AppStorage("screen.pd") private var pd = 0.0
    @State private var pendingTrial: SizingMode?
    @AppStorage("screen.useEyes") private var useEyes = false
    @AppStorage("screen.bright") private var bright = true
    @AppStorage("screen.ai.enabled") private var assisted = true
    @AppStorage("screen.ai.remember") private var remember = false
    @AppStorage("screen.ai.profile") private var profileData = Data()

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                ScrollView {
                    VStack(spacing: 13) {
                        Spacer(minLength: 0)
                        NailDemo()
                        Text("Đo trên màn hình").font(.largeTitle.bold())
                        Text(assisted ? "Đặt máy nằm phẳng. Giữ từng ngón trên hình móng và căn hai ngón mẫu. AI sẽ gợi ý độ mở cho các ngón tiếp theo khi đủ dữ liệu." : "Đặt iPhone nằm phẳng. Giữ đệm ngón trên hình móng để căn tâm, mặt móng hướng lên. Dùng tay kia kéo từng vạch sát mép móng.")
                            .foregroundStyle(.secondary).frame(maxWidth: 350)
                        Spacer(minLength: 0)
                        if service.engine == nil || service.catalog == nil {
                            Text("Thiếu dữ liệu thước. Cần cài lại ứng dụng.").foregroundStyle(.orange)
                        } else if service.display?.pointsPerMM != nil {
                            Button { begin(.both) } label: {
                                Label("Đo cả hai tay", systemImage: "hand.raised.fingers.spread")
                            }.buttonStyle(MintButton()).accessibilityIdentifier("startBoth")
                            HStack(spacing: 12) {
                                ForEach([SizingMode.left,.right], id: \.self) { mode in
                                    Button { begin(mode) } label: {
                                        Text(mode.title).font(.headline).padding(.vertical, 10)
                                            .frame(maxWidth: .infinity, minHeight: 48)
                                            .background(.white.opacity(0.08), in: Capsule())
                                    }.buttonStyle(.plain).accessibilityIdentifier(mode.rawValue)
                                }
                            }
                        } else if service.display != nil {
                            Text("Máy này cần kiểm thước trước khi đo.").foregroundStyle(.orange)
                            Button("Kiểm tra thước") { calibrate = true }.buttonStyle(MintButton())
                        } else { ProgressView() }
                        Text(useEyes ? "Camera trước khi đo • Size tham khảo" : "Bản thử nghiệm • Size chỉ để tham khảo").font(.footnote).foregroundStyle(.secondary)
                        if service.engine != nil {
                            Button { card = true } label: {
                                Label("Chụp 4 ngón với thẻ", systemImage: "rectangle.on.rectangle.angled")
                                    .font(.headline).frame(maxWidth: .infinity, minHeight: 48)
                                    .background(Color.nailMint.opacity(0.1), in: Capsule())
                            }.accessibilityIdentifier("startCard")
                        }
                        Button { camera = true } label: {
                            Label("Đo bằng camera và LiDAR", systemImage: "camera").frame(minHeight: 44)
                        }.font(.subheadline)
                    }
                    .multilineTextAlignment(.center).padding(.horizontal, 24).padding(.bottom, 12)
                    .frame(maxWidth: 460, minHeight: proxy.size.height)
                    .frame(maxWidth: .infinity)
                }.scrollBounceBehavior(.basedOnSize)
            }
            .background(Color.nailInk.ignoresSafeArea())
            .navigationTitle("Đo móng").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { history = true } label: { Label("Hồ sơ", systemImage: "clock.arrow.circlepath") }.accessibilityIdentifier("history")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { options = true } label: { Label("Thước và tùy chọn", systemImage: "slider.horizontal.3") }
                        .accessibilityIdentifier("settings")
                }
            }
            .sheet(isPresented: $options, onDismiss: {
                if let pendingTrial { begin(pendingTrial) }
                pendingTrial = nil
            }) {
                NavigationStack {
                    Form {
                        Section {
                            Button("Kiểm tra thước") { calibrate = true }.accessibilityIdentifier("calibration").disabled(service.display == nil)
                            Toggle("Tăng sáng khi đo", isOn: $bright)
                        } footer: {
                            Text("Độ sáng sẽ được khôi phục khi rời màn đo.")
                        }
                        Section {
                            Toggle("Ước tính khoảng cách mắt", isOn: $useEyes)
                                .accessibilityIdentifier("useEyes")
                            if useEyes, let engine = service.engine {
                                Button { editPD = true } label: {
                                    LabeledContent("Khoảng cách đồng tử", value: pd == 0 ? "Mặc định \(Int(engine.assumedIPD)) mm" : "\(decimalMM(pd)) mm")
                                }.accessibilityIdentifier("editPD")
                            }
                        } header: { Text("Camera trước • Thử nghiệm") } footer: {
                            Text("Chỉ bật trong lúc căn móng. Để thoáng ống kính trên cùng, nhìn thẳng xuống. Khi không đủ tín hiệu, ứng dụng dùng 330 mm. Ảnh mặt chỉ xử lý trên máy.")
                        }
                        Section {
                            ForEach([SizingMode.trialA,.trialB], id: \.self) { mode in
                                Button(mode.title) {
                                    pendingTrial = mode
                                    options = false
                                }.accessibilityIdentifier(mode.rawValue).disabled(service.display?.pointsPerMM == nil || service.engine == nil)
                            }
                        } header: { Text("Thử độ lặp lại") } footer: {
                            Text("Đo ba lần từng ngón cái, trỏ và út tay trái. Nhấc ngón sau mỗi lần. Ứng dụng ẩn số đo đến khi kết thúc.")
                        }
                        Section {
                            Toggle("AI gợi ý độ mở", isOn: $assisted).accessibilityIdentifier("touchAI")
                            Toggle("Nhớ mẫu của tôi", isOn: $remember)
                                .onChange(of: remember) { _, enabled in
                                    if !enabled { profileData = Data() }
                                }
                        } header: { Text("AI trên màn hình · Thử nghiệm") } footer: {
                            Text("AI học từ vùng chạm và độ mở bạn xác nhận. Mặc định chỉ học trong lượt đo. Bật Nhớ mẫu để giữ mẫu trên máy khi lưu hồ sơ. Tắt để xóa mẫu trước khi đổi người đo. AI không nhìn thấy mép móng.")
                        }
                    }
                    .navigationTitle("Tùy chọn").navigationBarTitleDisplayMode(.inline)
                    .toolbar { Button("Xong") { options = false }.accessibilityIdentifier("doneSettings") }
                    .sheet(isPresented: $editPD) { PupilSettings(saved: $pd) }
                    .sheet(isPresented: $calibrate) { calibration }
                }
            }
            .sheet(isPresented: Binding(get: { calibrate && !options }, set: { if !$0 { calibrate = false } })) { calibration }
            .sheet(isPresented: $history) { SizingHistory() }
            .fullScreenCover(isPresented: $card) {
                if let engine = service.engine { CardFlow(service:service,engine:engine) }
            }
            .fullScreenCover(isPresented: $camera) { MeasureHome() }
            .fullScreenCover(item: $session) { run in
                if let engine = service.engine {
                    SizingFlow(service: service, engine: engine, session: run)
                }
            }
        }
        .background(ScreenReader(service: service))
        .preferredColorScheme(.dark).tint(.nailMint)
    }

    @ViewBuilder private var calibration: some View {
        if let d = service.display { RulerCalibration(service: service, display: d) }
    }

    private func begin(_ mode: SizingMode) {
        guard let d = service.display, d.pointsPerMM != nil, let engine = service.engine else { return }
        session = SizingSession(mode: mode, display: d, engine: engine)
    }
}
