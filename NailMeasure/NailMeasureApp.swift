import SwiftUI
import AVFoundation

@main
struct NailMeasureApp: App {
    init() {
        #if targetEnvironment(simulator)
        // UI tests begin like a new person, without remembered choices or a session in progress.
        if CommandLine.arguments.contains("--fresh") {
            for key in ["screen.arch", "screen.thumbAcross", "scan.introduced"] { UserDefaults.standard.removeObject(forKey: key) }
            SizingDraft().clear()
            TrialLog().clear()
        }
        #endif
    }
    var body: some Scene {
        WindowGroup {
            #if targetEnvironment(simulator)
            if CommandLine.arguments.contains(where: { ["--fixture","--guide","--scan","--large-type","--results","--review"].contains($0) }) {
                MeasureHome()
            } else { SizerHome() }
            #else
            SizerHome()
            #endif
        }
    }
}

enum ShutterMode: String, CaseIterable {
    case automatic = "Tự chụp"
    case tap = "Bấm tay"
    case delay = "Hẹn 3 giây"
    var icon: String {
        switch self {
        case .automatic: return "viewfinder"
        case .tap: return "hand.tap"
        case .delay: return "timer"
        }
    }
}

struct Home: View {
    @StateObject private var camera = Camera()
    @AppStorage("studio.haptics") private var haptics = true
    @ObservedObject var log: Logbook
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var phase
    @State private var history = false
    @State private var help = false
    @State private var step = ShotStep.leftFour
    @State private var sessionStart = Date()
    @State private var finished = false
    @State private var filtered = true
    @State private var mode = ShutterMode.automatic
    @State private var countdown = 0
    @State private var pending: Task<Void, Never>?
    @State private var guide = GuideResult()
    @State private var hold = HoldStill()
    @State private var progress = 0.0
    @State private var lastReset = 0.0
    @State private var stale: Task<Void,Never>?
    private var auto: Bool { mode == .automatic && camera.canTrack }
    private var canShoot: Bool {
        phase == .active && camera.ready && !camera.busy && camera.shot == nil &&
        camera.error == nil && !history && !help && !finished && log.message == nil
    }
    private var records: [Entry] { log.entries.filter { $0.date >= sessionStart } }
    private var previewOnly: Bool {
        #if targetEnvironment(simulator)
        return CommandLine.arguments.contains("--guide")
        #else
        return false
        #endif
    }
    var body: some View {
        NavigationStack {
            Group {
                if finished {
                    SessionSummary(entries:records, revisit:select, restart:{
                        sessionStart = Date()
                        select(.leftFour)
                    })
                } else if let shot = camera.shot {
                    Overview(shot:shot,log:log,step:step,sessionStart:sessionStart,
                             retake:{ select(step) }, advance:advance)
                } else {
                    cameraScreen
                }
            }
            .toolbar {
                ToolbarItem(placement: camera.shot == nil ? .topBarLeading : .topBarTrailing) {
                    Button { dismiss() } label: { Image(systemName:"xmark") }
                        .accessibilityLabel("Đóng chế độ ảnh").disabled(camera.busy)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { history = true } label: { Image(systemName: "clock.arrow.circlepath") }
                        .accessibilityLabel("Lịch sử đo").disabled(camera.busy)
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
            if previewOnly {
                step = ShotStep(rawValue:Int(CommandLine.arguments.last ?? "") ?? 0) ?? .leftFour
                guide = SimulatorCheck.guide(step)
                return
            }
            #endif
            camera.open()
        }
        .onDisappear {
            resetCapture()
            camera.stop()
        }
        .onChange(of: phase) { _, value in
            if previewOnly { return }
            resetCapture()
            if value == .active {
                if camera.shot == nil && !camera.ready && !finished { camera.open() }
            } else if value == .background { camera.stop() }
        }
        .onChange(of: history) { _, _ in resetCapture() }
        .onChange(of: help) { _, _ in resetCapture() }
        .onChange(of: camera.guideFrame?.time) { _, _ in evaluate() }
        .sensoryFeedback(.selection,trigger:progress > 0) { _,started in haptics && started && !previewOnly }
        .sensoryFeedback(.selection, trigger: step) { _, _ in haptics && !previewOnly }
        .sensoryFeedback(.success, trigger: camera.shot != nil) { _, captured in haptics && captured }
        .onChange(of: camera.busy) { _, busy in if busy { resetCapture() } }
    }

    private func select(_ newStep: ShotStep) {
        guard !camera.busy else { return }
        resetCapture()
        step = newStep
        finished = false
        camera.shot = nil
        if !camera.ready && !previewOnly { camera.open() }
    }
    private func advance() {
        if let next = step.next { select(next) }
        else {
            resetCapture()
            finished = true
            camera.shot = nil
            camera.stop()
        }
    }
    private func resetCapture() {
        pending?.cancel()
        stale?.cancel()
        countdown = 0
        progress = 0
        guide = GuideResult()
        hold = HoldStill()
        lastReset = ProcessInfo.processInfo.systemUptime
    }
    private func evaluate() {
        let now = ProcessInfo.processInfo.systemUptime
        guard !previewOnly, canShoot, let frame = camera.guideFrame, frame.time > lastReset,
              now-frame.time < 0.48 else { return }
        let distance = now-camera.depthTime < 0.62 ? camera.distance : nil
        guide = GuideResult.assess(step,axes:frame.axes,cm:distance,level:frame.level)
        if guide.prompt == .hold, let issue = step.fingers.compactMap({ frame.quality[$0] }).first {
            guide.prompt = issue
        }
        stale?.cancel()
        stale = Task { @MainActor in
            do { try await Task.sleep(for:.milliseconds(650)) } catch { return }
            if Task.isCancelled { return }
            hold = HoldStill()
            progress = 0
            guide = GuideResult(prompt:.manual)
        }
        if auto && countdown == 0 {
            progress = hold.update(guide,step:step,cm:distance,time:frame.time)
            if progress >= 1 { camera.capture(filtered:filtered) }
        }
    }
    private func shutter() {
        if countdown > 0 { resetCapture(); return }
        guard canShoot else { return }
        if mode != .delay { camera.capture(filtered:filtered); return }
        countdown = 3
        pending = Task { @MainActor in
            while countdown > 0 {
                do { try await Task.sleep(for:.seconds(1)) } catch { return }
                guard !Task.isCancelled else { return }
                countdown -= 1
            }
            if canShoot { camera.capture(filtered:filtered) }
        }
    }
    private var cameraScreen: some View {
        VStack(spacing:10) {
            HStack(spacing:7) {
                ForEach(ShotStep.allCases) { item in
                    let marked = Set(records.filter { $0.hand == item.hand }.map(\.finger))
                    let done = Set(item.fingers).isSubset(of:marked)
                    Button { select(item) } label: {
                        VStack(spacing:4) {
                            Capsule().fill(item == step ? Color.accentColor : (done ? Color.teal : Color.secondary.opacity(0.2))).frame(height:4)
                            HStack(spacing:3) {
                                if done { Image(systemName:"checkmark").font(.caption2.bold()) }
                                Text(["4 trái","Cái trái","4 phải","Cái phải"][item.rawValue])
                            }.font(.footnote.weight(item == step ? .bold : .regular)).lineLimit(1).minimumScaleFactor(0.78)
                        }.frame(maxWidth:.infinity,minHeight:44).contentShape(Rectangle())
                    }
                    .accessibilityLabel("Bước \(item.rawValue+1) trên 4, \(item.title)")
                    .accessibilityAddTraits(item == step ? .isSelected : [])
                    .foregroundStyle(item == step || done ? Color.accentColor : .secondary)
                }
            }.padding(.horizontal,18).disabled(camera.busy || countdown > 0)
            GeometryReader { bounds in
                let width = min(bounds.size.width, bounds.size.height*0.75)
                viewfinder
                    .frame(width:width,height:width/0.75)
                    .clipShape(RoundedRectangle(cornerRadius:22))
                    .frame(maxWidth:.infinity,maxHeight:.infinity)
            }.padding(.horizontal,12)
            HStack(spacing: 10) {
                Manicure(hand: step.hand, fingers: step.fingers)
                    .frame(width: 50, height: 58).accessibilityHidden(true)
                Text(step.hint).font(.subheadline).fixedSize(horizontal: false, vertical: true)
            }.padding(.horizontal, 18)
            controls
        }
        .navigationTitle(step.title).navigationBarTitleDisplayMode(.inline)
    }
    private var viewfinder: some View {
        ZStack {
            Color.black
            if camera.ready || previewOnly {
                if previewOnly {
                    LinearGradient(colors:[Color(white:0.28),Color(white:0.13)],startPoint:.top,endPoint:.bottom)
                } else {
                    LivePreview(session:camera.session).scaleEffect(step.zoom)
                }
                if camera.error == nil && !camera.busy {
                    GuideOverlay(step:step,
                                 result:camera.canTrack || previewOnly ? guide : GuideResult(prompt:.manual),
                                 cm:previewOnly ? 29 : camera.distance,auto:auto || previewOnly,progress:progress)
                }
            }
            if let issue = camera.error {
                VStack(spacing:16) {
                    Image(systemName:"camera.metering.unknown").font(.largeTitle)
                    Text(issue).multilineTextAlignment(.center)
                    Button(camera.blocked ? "Mở Cài đặt" : "Thử lại") {
                        if camera.blocked { UIApplication.shared.open(URL(string:UIApplication.openSettingsURLString)!) }
                        else { camera.open() }
                    }.buttonStyle(StudioButton())
                }.padding(22).foregroundStyle(.white).background(.black.opacity(0.88),in:RoundedRectangle(cornerRadius:22))
            } else if camera.busy || (!camera.ready && !previewOnly) {
                ProgressView(camera.busy ? "Đang đo từng móng…" : "Đang mở LiDAR…")
                    .tint(.white).foregroundStyle(.white).padding(20)
                    .background(.black.opacity(0.75),in:RoundedRectangle(cornerRadius:18))
            }
            if countdown > 0 {
                Text(countdown.description).font(.system(size:76,weight:.medium))
                    .foregroundStyle(.white).shadow(radius:6).offset(y:45)
            }
        }
    }
    private var controls: some View {
        HStack {
            Button {
                resetCapture()
                switch mode {
                case .automatic: mode = .tap
                case .tap: mode = .delay
                case .delay: mode = camera.canTrack ? .automatic : .tap
                }
            } label: {
                let shown: ShutterMode = mode == .automatic && !auto && !previewOnly ? .tap : mode
                VStack { Image(systemName:shown.icon).font(.title2); Text(shown.rawValue).font(.caption) }
                    .frame(width:85,height:60)
            }.disabled(countdown > 0 || camera.busy).accessibilityHint("Chạm để thay đổi chế độ chụp")
            Spacer()
            Button(action:shutter) {
                ZStack {
                    Circle().stroke(lineWidth:3)
                    Circle().padding(6)
                    Image(systemName:countdown == 0 ? "camera.fill" : "xmark").font(.title2).foregroundStyle(.white)
                    Circle().trim(from:0,to:progress)
                        .stroke(.mint,style:StrokeStyle(lineWidth:5,lineCap:.round)).rotationEffect(.degrees(-90))
                }.frame(width:72,height:72)
            }.disabled(!canShoot && !previewOnly)
             .accessibilityLabel(countdown > 0 ? "Hủy hẹn" : "Chụp và đo")
            Spacer()
            Button { help = true } label: {
                VStack { Image(systemName:"questionmark.circle").font(.title2); Text("Cách đo").font(.caption) }
                    .frame(width:85,height:60)
            }.disabled(camera.busy)
        }.padding(.horizontal,22).padding(.bottom,6)
    }
}

struct SessionSummary: View {
    let entries: [Entry]
    let revisit: (ShotStep) -> Void
    let restart: () -> Void
    var body: some View {
        List {
            let n = Set(entries.map { $0.hand*5+$0.finger }).count
            Section {
                Label("Đã lưu \(n)/10 móng", systemImage:n == 10 ? "checkmark.circle.fill" : "hand.raised")
                    .font(.headline)
                Text(n == 10 ? "Mở lịch sử để đối chiếu với thước và xuất CSV." :
                     "Chọn bước còn thiếu để chụp bổ sung. Các số đã lưu vẫn ở trong lịch sử.")
            }
            Section("Chạm để chụp lại") {
                ForEach(ShotStep.allCases) { step in
                    let ids = Set(entries.filter { $0.hand == step.hand }.map(\.finger))
                    let count = ids.intersection(step.fingers).count
                    Button { revisit(step) } label: {
                        HStack {
                            Text(step.title)
                            Spacer()
                            Text("\(count)/\(step.fingers.count)").monospacedDigit()
                            Image(systemName:count == step.fingers.count ? "checkmark.circle.fill" : "chevron.right")
                        }.frame(minHeight:40)
                    }
                }
            }
            Button("Bắt đầu lượt đo mới",action:restart)
        }.navigationTitle("Kết quả lượt đo").navigationBarTitleDisplayMode(.inline)
    }
}

struct Help: View {
    @Binding var filtered: Bool
    @Environment(\.dismiss) var dismiss
    var body: some View {
        NavigationStack {
            List {
                Section("1 · Đặt tay theo hình") {
                    Text("Đặt tay trên mặt bàn ngang, nền mờ, đủ sáng. Khớp từng móng với ô nét đứt. Chụp riêng ngón cái. Chạm thanh bước để đổi tay.")
                    Text("Khung chỉ giúp căn vị trí. Không cần ép tay trùng mọi đường viền. Chấm trắng là vị trí ước tính từ đầu ngón.")
                }
                Section("2 · Dịch điện thoại") {
                    Text("Giữ máy song song mặt bàn, cách khoảng 25–35 cm. Dịch điện thoại theo mũi tên. Từng ô sẽ chuyển xanh khi khớp.")
                    Text("Tự chụp sau khoảng 1,2 giây giữ yên. Có thể bấm nút chụp bất cứ lúc nào. Nút bên trái chuyển giữa tự chụp, bấm tay và hẹn 3 giây.")
                }
                Section("3 · Kiểm tra rồi chuyển bước") {
                    Text("Chạm từng móng để phóng to và nhập số thước. Nếu thiếu, chạm giữa móng để đặt bốn mốc. Xác nhận tên ngón và lưu trước khi chuyển bước.")
                    Text("Đo ngang thẳng bằng thước, tránh đo theo đường cong. Nhấc tay, đặt lại rồi thử 3 lần. Lịch sử có thể xuất CSV.")
                    Text("Ô xanh chỉ báo vị trí đầu ngón. Kết quả vẫn có thể lệch nếu tay nghiêng hoặc nhận nhầm mép. Ảnh xử lý trên iPhone, không lưu vào lịch sử.")
                }
                Section {
                    Toggle("Lọc độ sâu",isOn:$filtered)
                } footer: { Text("Bật sẵn để giảm điểm khuyết. Cách lọc có thể ảnh hưởng số đo và được ghi trong CSV.") }
            }.navigationTitle("Cách đo").navigationBarTitleDisplayMode(.inline)
             .toolbar { Button("Xong") { dismiss() } }
        }
    }
}
