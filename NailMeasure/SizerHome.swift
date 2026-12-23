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

private struct StudioCover: View {
    @Environment(\.accessibilityReduceMotion) private var reduced
    @State private var gleam = false
    var body: some View {
        Image("Studio").resizable().scaledToFit()
            .overlay {
                if !reduced {
                    GeometryReader { g in
                        Image(systemName: "sparkle").font(.system(size: 24)).foregroundStyle(.white)
                            .shadow(color: .peach, radius: 6)
                            .scaleEffect(gleam ? 1 : 0.48).opacity(gleam ? 1 : 0)
                            .position(x: g.size.width*0.43, y: g.size.height*0.76)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 32, style: .continuous).stroke(.white.opacity(0.13)))
            .accessibilityHidden(true)
            .task {
                guard !reduced else { return }
                do { try await Task.sleep(for: .milliseconds(260)) } catch { return }
                withAnimation(.easeOut(duration: 0.23)) { gleam = true }
                do { try await Task.sleep(for: .milliseconds(290)) } catch { return }
                withAnimation(.easeOut(duration: 0.24)) { gleam = false }
            }
    }
}

struct SizerHome: View {
    @StateObject private var service = PhysicalDisplayService()
    @State private var session: SizingSession?
    // A session that stopped halfway on this same ruler.
    @State private var draft: SizingSession?
    @State private var camera = false
    @AppStorage("studio.haptics") private var haptics = true
    @State private var history = false
    @State private var calibrate = false
    @State private var options = false
    @State private var editPD = false
    @AppStorage("screen.pd") private var pd = 0.0
    @State private var pendingTrial: SizingMode?
    // The run in hand goes on to the arch photos when the glass is done.
    @State private var combined = false
    @AppStorage("screen.useEyes") private var useEyes = false
    @AppStorage("screen.bright") private var bright = true
    @AppStorage("screen.arch") private var archChoice = ""
    @AppStorage("screen.ai.enabled") private var assisted = true
    @AppStorage("screen.ai.remember") private var remember = false
    @AppStorage("screen.ai.profile") private var profileData = Data()

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                ScrollView {
                    VStack(spacing: 14) {
                        StudioCover().frame(maxWidth: min(410, max(272, proxy.size.height * 0.46)))
                        VStack(spacing: 8) {
                            if assisted {
                                Label("AI CÁ NHÂN", systemImage: "sparkles")
                                    .font(.caption.bold()).tracking(1.4).foregroundStyle(Color.petal)
                            }
                            Text("Đo trên màn hình")
                                .font(.system(.largeTitle, design: .serif, weight: .semibold))
                                .minimumScaleFactor(0.8)
                            Text(assisted ? "Đặt ngón lên kính, hai vạch tự bám theo. Từ ngón thứ hai, AI mở sẵn thước theo bàn tay bạn." : "Đặt máy nằm phẳng, móng hướng lên. Dùng tay kia căn hai vạch ở phần rộng nhất.")
                                .font(.subheadline).foregroundStyle(.white.opacity(0.76)).frame(maxWidth: 334)
                        }
                        Spacer(minLength: 0)
                        if service.engine == nil || service.catalog == nil {
                            Text("Thiếu dữ liệu thước. Cần cài lại ứng dụng.").foregroundStyle(.orange)
                        } else if service.display?.pointsPerMM != nil {
                            if let draft { resume(draft) }
                            startBoth
                            HStack(spacing: 12) {
                                ForEach([SizingMode.left,.right], id: \.self) { mode in
                                    Button { begin(mode) } label: {
                                        HStack(spacing: 8) {
                                            Image(systemName: "hand.raised.fill").foregroundStyle(Color.petal)
                                                .scaleEffect(x: mode == .left ? -1 : 1, y: 1)
                                            Text(mode.title).font(.headline)
                                        }.padding(.vertical, 6)
                                            .frame(maxWidth: .infinity, minHeight: 48)
                                            .background(Color.petal.opacity(0.09), in: Capsule())
                                            .overlay(Capsule().stroke(Color.petal.opacity(0.24)))
                                    }.buttonStyle(.plain).accessibilityIdentifier(mode.rawValue)
                                }
                            }
                        } else if service.display != nil {
                            Text("Máy này cần kiểm thước trước khi đo.").foregroundStyle(.orange)
                            Button("Kiểm tra thước") { calibrate = true }.buttonStyle(MintButton())
                        } else { ProgressView() }
                        if service.display?.pointsPerMM != nil, service.engine != nil {
                            option("wand.and.stars", "Đo kết hợp", "Kính đo bề ngang, ảnh đo vòm từng móng · Mọi iPhone",
                                   id: "startCombined") { begin(.both, combined: true) }
                        }
                        option("camera.viewfinder", "Đo bằng camera", "Quét từng móng hoặc cả bộ · Cần LiDAR",
                               id: "cameraMenu") { camera = true }
                        Text(useEyes ? "Camera trước khi đo · Size tham khảo" : "Đặt máy nằm phẳng · Size chỉ để tham khảo")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    .multilineTextAlignment(.center).padding(.horizontal, 21).padding(.vertical, 10)
                    .frame(maxWidth: 460, minHeight: proxy.size.height)
                    .frame(maxWidth: .infinity)
                }.scrollBounceBehavior(.basedOnSize)
            }
            .background(StudioBackground())
            .navigationTitle("Đo móng").navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .tint(Color.petal)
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
                            Toggle("Rung khi thao tác", isOn: $haptics).accessibilityIdentifier("studioHaptics")
                        } footer: {
                            Text(haptics ? "Đã bật rung nhẹ. Độ sáng sẽ được khôi phục khi rời màn đo." : "Đã tắt rung. Độ sáng sẽ được khôi phục khi rời màn đo.")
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
                            Text("AI học từ những ngón bạn đã xác nhận để mở sẵn hai vạch cho ngón sau, và hỏi lại khi một số đo khác thường. Mặc định chỉ học trong lượt đo. Bật Nhớ mẫu để lần sau mở đúng cỡ cũ của bạn. Tắt để xóa mẫu trước khi đổi người đo. AI không nhìn thấy mép móng.")
                        }
                    }
                    .navigationTitle("Tùy chọn").navigationBarTitleDisplayMode(.inline)
                    .toolbar { Button("Xong") { options = false }.accessibilityIdentifier("doneSettings") }
                    .sheet(isPresented: $editPD) { PupilSettings(saved: $pd) }
                    .sheet(isPresented: $calibrate) { calibration }
                }
            }
            .sheet(isPresented: Binding(get: { calibrate && !options }, set: { if !$0 { calibrate = false } })) { calibration }
            .sheet(isPresented: $history) { SizingHistory(engine:service.engine) }
            .fullScreenCover(isPresented: $camera) { MeasureHome() }
            .fullScreenCover(item: $session, onDismiss: findDraft) { [combined] run in
                if let engine = service.engine {
                    SizingFlow(service: service, engine: engine, session: run, combined: combined)
                }
            }
            .onChange(of: service.display, initial: true) { _, _ in findDraft() }
        }
        .background(ScreenReader(service: service))
        .preferredColorScheme(.dark).tint(.nailMint)
    }

    @ViewBuilder private var startBoth: some View {
        let button = Button { begin(.both) } label: {
            HStack { Text("Đo cả hai tay"); Image(systemName: "arrow.right") }
                .font(.headline).frame(maxWidth: .infinity, minHeight: draft == nil ? nil : 48)
                .background(Color.petal.opacity(draft == nil ? 0 : 0.09), in: Capsule())
                .overlay { if draft != nil { Capsule().stroke(Color.petal.opacity(0.24)) } }
        }.accessibilityIdentifier("startBoth")
        // Going on with a session in progress comes first.
        if draft == nil { button.buttonStyle(StudioButton()) } else { button.buttonStyle(.plain) }
    }

    private func resume(_ run: SizingSession) -> some View {
        HStack(spacing: 10) {
            Button { combined = false; open(run) } label: {
                VStack(spacing: 1) {
                    HStack(spacing: 8) {
                        Image(systemName: "play.fill").font(.subheadline)
                        Text("Đo tiếp · \(run.mode.title)")
                        Text("\(run.rows.count)/\(run.mode.targets.count)").monospacedDigit()
                    }
                    // The hour tells whose hand it was when several people are measured in a row.
                    Text("Bắt đầu \(Paper.time(run.date)) · \(Paper.date(run.date))").font(.caption.monospacedDigit())
                }.lineLimit(1).minimumScaleFactor(0.7)
            }.buttonStyle(StudioButton()).accessibilityIdentifier("resumeDraft")
            Button {
                SizingDraft().clear()
                draft = nil
            } label: {
                Image(systemName: "xmark").font(.headline).frame(width: 56, height: 56)
                    .background(.white.opacity(0.08), in: Circle())
            }.buttonStyle(.plain).accessibilityLabel("Bỏ lượt đang dở").accessibilityIdentifier("discardDraft")
        }
    }

    @ViewBuilder private var calibration: some View {
        if let d = service.display { RulerCalibration(service: service, display: d) }
    }

    /// One more way to measure, in the same shape as the others.
    private func option(_ symbol: String, _ title: String, _ caption: String, id: String,
                        action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 13) {
                Image(systemName: symbol).font(.title2).foregroundStyle(Color.petal)
                    .frame(width: 44, height: 44).background(Color.petal.opacity(0.10), in: Circle())
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.headline)
                    Text(caption).font(.caption).foregroundStyle(.secondary)
                }.multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").foregroundStyle(Color.petal)
            }.padding(12).background(.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 22))
        }.buttonStyle(.plain).accessibilityIdentifier(id)
    }

    private func begin(_ mode: SizingMode, combined: Bool = false) {
        guard let d = service.display, d.pointsPerMM != nil, let engine = service.engine else { return }
        self.combined = combined
        var run = SizingSession(mode: mode, display: d, engine: engine)
        // The curve belongs to the person, so it is asked once and can change on every record.
        if let arch = Arch(rawValue: archChoice) { run.choose(arch, engine: engine) }
        open(run)
    }
    private func open(_ run: SizingSession) {
        if haptics { UISelectionFeedbackGenerator().selectionChanged() }
        session = run
    }
    private func findDraft() {
        guard let display = service.display, let engine = service.engine else { draft = nil; return }
        draft = SizingDraft().load(display: display, engine: engine)
    }
}
