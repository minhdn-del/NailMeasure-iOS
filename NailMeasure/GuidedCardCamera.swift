import SwiftUI
import AVFoundation

private struct CardOverlay: View {
    let layout: CardLayout
    let sample: CardObservation?

    var body: some View {
        Canvas { ctx, size in
            let width = size.width, height = size.height
            func pixel(_ p: Point) -> CGPoint { CGPoint(x:p.x*width,y:p.y*height) }
            let corner = pixel(layout.corners[0]), opposite = pixel(layout.corners[2])
            let rect = CGRect(x:corner.x,y:corner.y,width:opposite.x-corner.x,height:opposite.y-corner.y)
            let card = Path(roundedRect:rect,cornerRadius:10)
            let aligned = sample?.aligned == true
            let tint: Color = aligned ? .nailMint : .white
            var veil = Path(CGRect(origin:.zero,size:size))
            veil.addPath(card)
            var digits = [Path]()
            for i in 0..<4 {
                let center = pixel(layout.center(i))
                let w = width*CardLayout.fingerWidth
                let top = height*layout.fingerTop(i)
                let finger = CGRect(x:center.x-w/2,y:top,width:w,height:height-top+w)
                let path = Path(roundedRect:finger,cornerRadius:w/2)
                veil.addPath(path)
                digits.append(path)
            }
            ctx.fill(veil,with:.color(.black.opacity(0.40)),style:FillStyle(eoFill:true))
            ctx.stroke(card,with:.color(.black.opacity(0.55)),lineWidth:3)
            ctx.stroke(card,with:.color(tint.opacity(0.88)),style:StrokeStyle(lineWidth:1.5,dash:aligned ? [] : [6,4]))
            // Four short corner brackets stay visible on both light and dark cards.
            for i in 0..<4 {
                let v = pixel(layout.corners[i])
                let sx: CGFloat = (i == 0 || i == 3) ? 1 : -1
                let sy: CGFloat = i < 2 ? 1 : -1
                var corner = Path()
                corner.move(to:CGPoint(x:v.x,y:v.y+sy*23))
                corner.addLine(to:CGPoint(x:v.x,y:v.y+sy*9))
                corner.addQuadCurve(to:CGPoint(x:v.x+sx*9,y:v.y),control:v)
                corner.addLine(to:CGPoint(x:v.x+sx*23,y:v.y))
                ctx.stroke(corner,with:.color(.black.opacity(0.5)),style:StrokeStyle(lineWidth:6,lineCap:.round))
                ctx.stroke(corner,with:.color(tint),style:StrokeStyle(lineWidth:3.5,lineCap:.round))
            }
            if let sample, sample.corners.count == 4, !aligned {
                var observed = Path()
                observed.addLines(sample.corners.map(pixel))
                observed.closeSubpath()
                ctx.stroke(observed,with:.color(.black.opacity(0.6)),lineWidth:3)
                ctx.stroke(observed,with:.color(.yellow),lineWidth:1.6)
            }
            for i in 0..<4 {
                let hit = sample?.hits[i] == true
                let ink: Color = hit ? .nailMint : .white
                ctx.stroke(digits[i],with:.color(.black.opacity(0.45)),lineWidth:3)
                ctx.stroke(digits[i],with:.color(ink.opacity(0.95)),style:StrokeStyle(lineWidth:1.7,dash:hit ? [] : [6,4]))
                let pos = CGPoint(x:pixel(layout.center(i)).x,y:height-24)
                let pill = CGRect(x:pos.x-23,y:pos.y-11,width:46,height:22)
                let text = fingerNames[CardPlane.order(left:layout.left)[i]]
                ctx.fill(Path(roundedRect:pill,cornerRadius:11),with:.color(.black.opacity(0.8)))
                ctx.draw(Text(text).font(.system(size:12,weight:.semibold)).foregroundColor(ink),at:pos)
            }
        }.allowsHitTesting(false).accessibilityHidden(true)
    }
}

struct GuidedCardCamera: View {
    let left: Bool
    let finish: (CardPhoto?) -> Void
    @Environment(\.scenePhase) private var phase
    @StateObject private var camera = CardCapture()
    @AppStorage("card.automatic") private var automatic = true
    @State private var blocked = false
    @State private var instructions = false
    @State private var processing = false
    @State private var unreadable = false
    @State private var visible = false
    @State private var task: Task<Void,Never>?
    #if targetEnvironment(simulator)
    @State private var alignedSample = false
    @State private var replay = CardHold()
    #endif
    private var fixture: Bool {
        #if targetEnvironment(simulator)
        return CommandLine.arguments.contains("--live-card-fixture")
        #else
        return false
        #endif
    }

    private var layout: CardLayout { CardLayout(left:left,aspect:camera.aspect) }
    private var sample: CardObservation? {
        #if targetEnvironment(simulator)
        if fixture {
            let dx = alignedSample ? 0.0 : -0.095
            let rect = layout.corners.map { $0+Point(dx,0) }
            let masks = (0..<4).map { layout.center($0)+Point(dx,0) }
            return CardObservation.inspect(layout,rectangles:[rect],axes:[],masks:masks,at:0)
        }
        #endif
        return camera.observation
    }

    var body: some View {
        GeometryReader { proxy in
            let height = max(224,proxy.size.height-246)
            let width = min(proxy.size.width-24,height*camera.aspect)
            ScrollView {
                VStack(spacing:9) {
                    header
                    if blocked || unreadable || camera.error != nil {
                        unavailable.frame(minHeight:height)
                    } else {
                        viewfinder.frame(width:width,height:width/camera.aspect)
                        guidance.frame(minHeight:59)
                        controls.frame(minHeight:80)
                    }
                }.padding(.bottom,6).frame(maxWidth:.infinity,minHeight:proxy.size.height)
            }.scrollBounceBehavior(.basedOnSize)
        }.background(Color.nailInk.ignoresSafeArea()).preferredColorScheme(.dark).tint(.nailMint)
        #if targetEnvironment(simulator)
        .task(id:fixture && alignedSample && automatic && !instructions && phase == .active) {
            replay = CardHold()
            guard fixture, alignedSample, automatic, !instructions, phase == .active else { return }
            for i in 0...6 {
                try? await Task.sleep(for:.milliseconds(200))
                guard !Task.isCancelled, visible, let frame = sample else { return }
                let t = Double(i)*0.2
                let input = CardObservation.inspect(layout,rectangles:[frame.corners],axes:[],masks:frame.positions,at:t)
                if replay.update(input,now:t,automatic:automatic) { shutter(); return }
            }
        }
        #endif
        .onAppear { visible = true; start() }
        .onDisappear { visible = false; task?.cancel(); camera.stop() }
        .onChange(of:phase) { _,current in
            if current == .active { start() } else { camera.stop() }
        }
        .onChange(of:automatic) { _,value in camera.setAutomatic(value) }
        .onReceive(camera.$image.compactMap { $0 }) { data in
            guard !processing, visible else { return }
            processing = true
            task = Task {
                let result = await Task.detached(priority:.userInitiated) { CardPhoto.fromLibrary(data) }.value
                guard !Task.isCancelled, visible else { return }
                if let result { finish(result) }
                else { processing = false; unreadable = true }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for:AVCaptureSession.wasInterruptedNotification,object:camera.session)) { _ in
            camera.interrupt()
        }
        .onReceive(NotificationCenter.default.publisher(for:AVCaptureSession.runtimeErrorNotification,object:camera.session)) { _ in
            camera.interrupt()
        }
        .sheet(isPresented:$instructions,onDismiss:start) { help }
        .sensoryFeedback(.success,trigger:camera.pending) { _,value in value }
    }

    private var header: some View {
        HStack {
            Button { camera.stop(); finish(nil) } label: { Image(systemName:"xmark").frame(width:44,height:44) }
                .accessibilityLabel("Đóng camera").accessibilityIdentifier("cancelGuide")
            Spacer()
            Text(left ? "Tay trái" : "Tay phải").font(.headline)
            if fixture { Text("Mô phỏng").font(.caption).foregroundStyle(.yellow) }
            Spacer()
            Button { camera.stop(); instructions = true } label: {
                Image(systemName:"questionmark.circle").font(.title3).frame(width:44,height:44)
            }.accessibilityLabel("Cách đặt thẻ").disabled(processing || camera.pending)
        }.padding(.horizontal,12).foregroundStyle(.white)
    }

    private var viewfinder: some View {
        ZStack {
            Color(white:0.09)
            if camera.running { LivePreview(session:camera.session) }
            #if targetEnvironment(simulator)
            if fixture {
                GeometryReader { g in
                    Color(red:0.10,green:0.13,blue:0.15)
                    CardDiagram(left:left).offset(x:alignedSample ? 0 : -0.095*g.size.width)
                }
            }
            #endif
            CardOverlay(layout:layout,sample:sample)
            VStack {
                Label(sample?.aligned == true ? "Thẻ đã khớp" : "Thẻ ID-1",systemImage:sample?.aligned == true ? "checkmark.circle.fill" : "rectangle")
                    .font(.caption.bold()).foregroundStyle(sample?.aligned == true ? Color.nailMint : Color.white)
                    .padding(.horizontal,12).padding(.vertical,5).background(.black.opacity(0.82),in:Capsule())
                Spacer()
            }.padding(.top,4)
            if processing || camera.pending || (!camera.running && !fixture) {
                ProgressView(processing ? "Đang tìm viền móng…" : (camera.pending ? "Đang chụp…" : "Đang mở camera…"))
                    .padding().background(.black.opacity(0.8),in:RoundedRectangle(cornerRadius:14))
            }
        }
        .clipShape(RoundedRectangle(cornerRadius:22,style:.continuous))
        .overlay { RoundedRectangle(cornerRadius:22).stroke(.white.opacity(0.16)) }
    }

    private var guidance: some View {
        let cue = sample?.cue ?? .search
        let matched = sample?.hits.filter { $0 }.count ?? 0
        let ready = sample?.ready == true
        let title = ready && !automatic ? "Đã khớp · Bấm để chụp" : cue.rawValue
        return VStack(spacing:6) {
            Label(title,systemImage:symbol(cue)).font(.headline)
                .foregroundStyle(ready ? Color.nailMint : .white)
                .accessibilityIdentifier("cameraHint")
            Text(ready && automatic ? "Đủ 4 ngón · Tự chụp sau 1 giây" :
                 "\(matched)/4 ngón · Có thể bấm chụp bất cứ lúc nào")
                .font(.footnote).foregroundStyle(.secondary)
        }.multilineTextAlignment(.center).padding(.horizontal,12)
    }

    private func symbol(_ cue: CardCue) -> String {
        switch cue {
        case .left: return "arrow.left"
        case .right: return "arrow.right"
        case .up: return "arrow.up"
        case .down: return "arrow.down"
        case .closer: return "arrow.down.right.and.arrow.up.left"
        case .farther: return "arrow.up.left.and.arrow.down.right"
        case .steady: return "checkmark.circle.fill"
        case .light,.glare: return "sun.max"
        case .hand,.side,.multiple: return "hand.raised"
        case .rotate: return "rotate.right"
        default: return "viewfinder"
        }
    }

    private var completion: Double {
        #if targetEnvironment(simulator)
        if fixture { return replay.progress }
        #endif
        return camera.progress
    }

    private var controls: some View {
        HStack {
            Group {
                #if targetEnvironment(simulator)
                if fixture {
                    Button("Căn thử") { alignedSample.toggle() }.accessibilityIdentifier("alignSample")
                } else { torchButton }
                #else
                torchButton
                #endif
            }.frame(maxWidth:.infinity,minHeight:54)
            Button(action:shutter) {
                ZStack {
                    Circle().fill(.white).frame(width:60,height:60)
                    Circle().stroke(.white.opacity(0.55),lineWidth:3)
                    Circle().trim(from:0,to:completion).stroke(Color.nailMint,style:StrokeStyle(lineWidth:5,lineCap:.round))
                        .rotationEffect(.degrees(-90))
                }.frame(width:72,height:72)
            }.accessibilityLabel("Chụp ảnh").accessibilityIdentifier("guideShutter")
            Button { automatic.toggle() } label: {
                VStack(spacing:6) {
                    Image(systemName:automatic ? "timer" : "hand.tap").font(.title3)
                    Text(automatic ? "Tự chụp" : "Bấm tay").font(.caption.bold())
                }.frame(maxWidth:.infinity,minHeight:54)
            }.accessibilityIdentifier("guideAuto").foregroundStyle(automatic ? Color.nailMint : .white)
        }.disabled((!camera.running && !fixture) || processing || camera.pending)
    }

    private var torchButton: some View {
        Button { camera.toggleTorch() } label: {
            VStack(spacing:6) {
                Image(systemName:camera.torch ? "flashlight.on.fill" : "flashlight.off.fill").font(.title3)
                Text(camera.torch ? "Tắt đèn" : "Bật đèn").font(.caption.bold())
            }.frame(maxWidth:.infinity,minHeight:54)
        }.disabled(!camera.hasTorch).foregroundStyle(camera.torch ? Color.yellow : .white)
            .opacity(camera.hasTorch ? 1 : 0.4)
    }

    private var unavailable: some View {
        VStack(spacing:18) {
            Image(systemName:"camera").font(.largeTitle)
            Text(blocked ? "Cần quyền camera để chụp" : (camera.error ?? "Không đọc được ảnh")).font(.headline)
            if blocked, let url = URL(string:UIApplication.openSettingsURLString) {
                Link("Mở Cài đặt",destination:url)
            } else if !unreadable {
                Button("Thử lại",action:start)
            }
            Button("Quay lại để chọn ảnh có sẵn") { finish(nil) }.buttonStyle(MintButton())
        }.multilineTextAlignment(.center).padding(24)
    }

    private var help: some View {
        VStack(spacing:18) {
            CardDiagram(left:left).frame(height:190).clipShape(RoundedRectangle(cornerRadius:18))
            Text("Đặt thẻ ngang trên đầu ngón").font(.title2.bold())
            Text("Dùng thẻ trống đúng 85,60 × 53,98 mm. Kê thẻ ngang tầm mặt móng. Giữ camera song song với thẻ, đưa bốn góc vào khung trắng. Viền vàng là vị trí máy đang nhận.")
            Text("Giữ yên khi khung và bốn ngón chuyển xanh. Bạn vẫn có thể chụp tay nếu máy chưa nhận đủ.")
                .foregroundStyle(.secondary)
            Button("Quay lại camera") { instructions = false }.buttonStyle(MintButton())
        }.multilineTextAlignment(.center).padding(22).presentationDetents([.large])
    }

    private func start() {
        guard visible, phase == .active, !fixture, !processing, !instructions else { return }
        switch AVCaptureDevice.authorizationStatus(for:.video) {
        case .authorized:
            blocked = false
            camera.open(left:left,automatic:automatic)
        case .notDetermined:
            Task {
                let granted = await AVCaptureDevice.requestAccess(for:.video)
                if granted { start() } else { blocked = true }
            }
        default: blocked = true
        }
    }

    private func shutter() {
        #if targetEnvironment(simulator)
        if fixture { finish(CardDiagram.fixture(left:left,matched:true)); return }
        #endif
        camera.capture()
    }
}
