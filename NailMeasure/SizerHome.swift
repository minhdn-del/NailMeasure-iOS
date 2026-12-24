import SwiftUI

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

// The method in one drawing: a nail between two lines, and the number that comes out.
private struct HomeMark: View, Animatable {
    // 1 when the lines sit on the edges of the nail.
    var spread: Double
    var animatableData: Double {
        get { spread }
        set { spread = newValue }
    }
    var body: some View {
        Canvas { ctx, size in
            // Drawn for a height of 150 points and scaled from there.
            let mid = Double(size.width)/2, tall = Double(size.height), k = tall/150, nail = 66*k
            let finger = CGRect(x: mid - nail/2 - 13*k, y: 46*k, width: nail + 26*k, height: tall)
            let tip = Path(roundedRect: finger, cornerRadius: 43*k)
            ctx.fill(tip, with: .color(.white.opacity(0.07)))
            ctx.stroke(tip, with: .color(.white.opacity(0.16)), lineWidth: 1)
            let plate = Path(roundedRect: CGRect(x: mid - nail/2, y: 58*k, width: nail, height: tall),
                             cornerRadius: 24*k)
            ctx.fill(plate, with: .color(Color(red: 0.94, green: 0.52, blue: 0.57).opacity(0.55)))
            ctx.stroke(plate, with: .color(.white.opacity(0.3)), lineWidth: 1)
            for side in [-1.0, 1.0] {
                let x = mid + side * nail/2 * spread
                ctx.fill(Path(CGRect(x: x - 0.75, y: 30*k, width: 1.5, height: tall)), with: .color(.nailMint))
                ctx.fill(Path(ellipseIn: CGRect(x: x - 3, y: 30*k - 3, width: 6, height: 6)), with: .color(.nailMint))
            }
        }
        .overlay(alignment: .top) {
            Text("14,2 mm").font(.subheadline.weight(.semibold)).monospacedDigit()
                .foregroundStyle(.white.opacity(spread < 1.02 ? 0.9 : 0))
        }
        .clipped().accessibilityHidden(true)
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
    // A field trial keeps a line and a square of every arch photo, and sends them in one go.
    @AppStorage(TrialLog.key) private var trial = false
    @State private var trialFiles = [URL]()
    @State private var trialPhotos = 0
    @State private var clearing = false
    // The newest record, so the sizes are one glance away.
    @State private var latest: SizingSession?
    @State private var spread = 1.5
    @Environment(\.accessibilityReduceMotion) private var reduced

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                ScrollView {
                    VStack(spacing: 14) {
                        // The drawing takes the room that is left, and the buttons stay under the thumb.
                        Spacer(minLength: 0)
                        HomeMark(spread: spread).frame(height: min(210, max(96, proxy.size.height * (latest == nil ? 0.24 : 0.16))))
                            .onAppear {
                                if reduced { spread = 1 }
                                else { withAnimation(.snappy(duration: 0.7).delay(0.25)) { spread = 1 } }
                            }
                        VStack(spacing: 6) {
                            Text("Đo trên kính").font(.title.weight(.semibold))
                            Text("Đặt ngón lên màn hình, căn hai vạch vào hai mép móng.")
                                .font(.subheadline).foregroundStyle(.secondary).frame(maxWidth: 334)
                        }
                        Spacer(minLength: 0)
                        if let latest {
                            Button { history = true } label: { RecordCard(latest) }
                                .buttonStyle(.plain).accessibilityIdentifier("latestRecord")
                                .accessibilityHint("Mở sổ móng")
                        }
                        if service.engine == nil || service.catalog == nil {
                            Text("Thiếu dữ liệu thước. Cần cài lại ứng dụng.").foregroundStyle(.orange)
                        } else if service.display?.pointsPerMM != nil {
                            if let draft { resume(draft) }
                            startBoth
                            HStack(spacing: 12) {
                                ForEach([SizingMode.left,.right], id: \.self) { mode in
                                    Button { begin(mode) } label: {
                                        HStack(spacing: 8) {
                                            Image(systemName: "hand.raised.fill").foregroundStyle(.white.opacity(0.6))
                                                .scaleEffect(x: mode == .left ? -1 : 1, y: 1)
                                            Text(mode.title)
                                        }
                                    }.buttonStyle(QuietButton()).accessibilityIdentifier(mode.rawValue)
                                }
                            }
                        } else if service.display != nil {
                            Text("Máy này cần kiểm thước trước khi đo.").foregroundStyle(.orange)
                            Button("Kiểm tra thước") { calibrate = true }.buttonStyle(StudioButton())
                        } else { ProgressView() }
                        VStack(spacing: 0) {
                            if service.display?.pointsPerMM != nil, service.engine != nil {
                                option("Đo kết hợp", "Thêm ảnh vòm cho từng móng", id: "startCombined") {
                                    begin(.both, combined: true)
                                }
                                Divider().padding(.leading, 16)
                            }
                            option("Đo bằng camera", "Cần iPhone có LiDAR", id: "cameraMenu") { camera = true }
                        }
                        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .padding(.top, 2)
                        Text("Đặt máy nằm phẳng khi đo · Size chỉ để tham khảo")
                            .font(.footnote).foregroundStyle(.secondary).padding(.top, 2)
                    }
                    .multilineTextAlignment(.center).padding(.horizontal, 21).padding(.vertical, 10)
                    .frame(maxWidth: 460, minHeight: proxy.size.height)
                    .frame(maxWidth: .infinity)
                }.scrollBounceBehavior(.basedOnSize)
            }
            .background(StudioBackground())
            // The screen names itself in its heading. The bar keeps the name for VoiceOver only.
            .navigationTitle("Đo móng").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .principal) { Color.clear.frame(width: 1, height: 1).accessibilityHidden(true) } }
            .toolbarBackground(.hidden, for: .navigationBar)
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
                            Toggle("Gợi ý độ mở", isOn: $assisted).accessibilityIdentifier("touchAI")
                            Toggle("Nhớ mẫu của tôi", isOn: $remember)
                                .onChange(of: remember) { _, enabled in
                                    if !enabled { profileData = Data() }
                                }
                        } header: { Text("Gợi ý theo bàn tay · Thử nghiệm") } footer: {
                            Text("App học từ những ngón bạn đã xác nhận để mở sẵn hai vạch cho ngón sau, và hỏi lại khi một số đo khác thường. Mặc định chỉ học trong lượt đo. Bật Nhớ mẫu để lần sau mở đúng cỡ cũ của bạn. Tắt để xóa mẫu trước khi đổi người đo. App không nhìn thấy mép móng.")
                        }
                        trialSection
                    }
                    .navigationTitle("Tùy chọn").navigationBarTitleDisplayMode(.inline)
                    .toolbar { Button("Xong") { options = false }.accessibilityIdentifier("doneSettings") }
                    .onAppear(perform: gatherTrial)
                    .confirmationDialog("Xóa ảnh vòm và nhật ký ảnh của lần thử?", isPresented: $clearing, titleVisibility: .visible) {
                        Button("Xóa", role: .destructive) { TrialLog().clear(); gatherTrial() }
                    } message: { Text("Hồ sơ đo vẫn được giữ.") }
                    .sheet(isPresented: $editPD) { PupilSettings(saved: $pd) }
                    .sheet(isPresented: $calibrate) { calibration }
                }
            }
            .sheet(isPresented: Binding(get: { calibrate && !options }, set: { if !$0 { calibrate = false } })) { calibration }
            .sheet(isPresented: $history, onDismiss: findDraft) { SizingHistory(engine:service.engine) }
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
        }.accessibilityIdentifier("startBoth")
        // Going on with a session in progress comes first.
        if draft == nil { button.buttonStyle(StudioButton()) } else { button.buttonStyle(QuietButton()) }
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

    /// One more way to measure, as a plain row.
    private func option(_ title: String, _ caption: String, id: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.headline)
                    Text(caption).font(.footnote).foregroundStyle(.secondary)
                }.multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 16).padding(.vertical, 12).frame(minHeight: 60)
            .contentShape(Rectangle())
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
    private var trialNote: String {
        "Khi bật, mỗi ảnh vòm đã đặt mốc được ghi một dòng số liệu, kèm phần ảnh vuông quanh mốc. Nhật ký gồm bảng số liệu của mọi hồ sơ"
            + (trialPhotos > 0 ? " và \(trialPhotos) ảnh vòm" : "") + ". Tất cả ở trong máy và chỉ rời máy khi bạn bấm gửi."
    }
    private var trialSection: some View {
        Section {
            Toggle("Ghi nhật ký thử", isOn: $trial).accessibilityIdentifier("trialLog")
            if !trialFiles.isEmpty {
                ShareLink(items: trialFiles) { Label("Gửi nhật ký thử", systemImage: "square.and.arrow.up") }
                    .accessibilityIdentifier("trialExport")
            }
            if trialPhotos > 0 {
                Button("Xóa \(trialPhotos) ảnh vòm đã giữ", role: .destructive) { clearing = true }
                    .accessibilityIdentifier("trialClear")
            }
        } header: { Text("Thử thực tế") } footer: { Text(trialNote) }
    }

    /// Writes the tables of a trial where the share sheet can reach them.
    private func gatherTrial() {
        let log = TrialLog()
        trialPhotos = log.photos(log.load()).count
        let records = (try? SizingStore().load()) ?? []
        trialFiles = (try? log.export(records, to: URL.temporaryDirectory.appendingPathComponent("nhat-ky-thu", isDirectory: true))) ?? []
    }
    private func findDraft() {
        latest = (try? SizingStore().load())?.first { !$0.mode.trial }
        guard let display = service.display, let engine = service.engine else { draft = nil; return }
        draft = SizingDraft().load(display: display, engine: engine)
    }
}
