import SwiftUI
import PhotosUI
import AVFoundation

struct CaptureMeter: View {
    let value: Double
    @Environment(\.accessibilityReduceMotion) private var reduced
    var body: some View {
        HStack(spacing:10) {
            GeometryReader { proxy in
                Capsule().fill(Color.white.opacity(0.24)).overlay(alignment:.leading) {
                    Capsule().fill(Color.nailMint).frame(width:proxy.size.width*min(1,max(0,value)))
                }
            }.frame(height:7)
            Text("\(Int(value*100))%").monospacedDigit().font(.footnote.bold()).foregroundStyle(.white)
        }.animation(reduced ? nil : .easeOut(duration:0.14),value:value)
            .accessibilityElement(children:.combine).accessibilityLabel("Tự chụp").accessibilityValue("\(Int(value*100))%")
    }
}

struct NailPhotoCamera: View {
    let target: Int
    let finish: (UIImage?) -> Void
    @StateObject private var camera = Camera(arch:true)
    @Environment(\.scenePhase) private var phase
    @AppStorage("studio.haptics") private var haptics = true
    @State private var hold = CaptureHold()
    @State private var fraction = 0.0
    @State private var hint = "Căn vòm móng theo nét đứt"
    @State private var automatic = true
    private var canShoot: Bool {
        phase == .active && camera.ready && !camera.busy && camera.error == nil && camera.archImage == nil
    }
    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width-34,max(185,proxy.size.height*0.52))
            ScrollView {
                VStack(spacing:16) {
                    HStack {
                        Button("Đóng") { finish(nil) }.frame(minHeight:44)
                        Spacer()
                        Manicure(hand:target/5,fingers:[target%5]).frame(width:59,height:70)
                        Text(NailTarget.all[target].title).font(.headline)
                        Spacer()
                    }
                    ZStack {
                        Color.black
                        if camera.ready {
                            LivePreview(session:camera.session,fill:true).scaleEffect(1/Camera.archFraction)
                            Path { path in
                                path.move(to:CGPoint(x:side*0.28,y:side*0.55))
                                path.addQuadCurve(to:CGPoint(x:side*0.72,y:side*0.55),
                                                  control:CGPoint(x:side/2,y:side*0.31))
                            }.stroke(fraction > 0 ? Color.nailMint : .white,
                                     style:StrokeStyle(lineWidth:3,lineCap:.round,dash:[7,5])).shadow(radius:2)
                        }
                        if let issue = camera.error {
                            VStack {
                                Text(issue)
                                Button("Thử lại") { camera.open() }.buttonStyle(.borderedProminent)
                            }.padding().background(.black.opacity(0.8))
                        } else if !camera.ready || camera.busy { ProgressView().tint(.white) }
                    }.frame(width:side,height:side).clipShape(RoundedRectangle(cornerRadius:24))
                    if automatic && camera.canTrack { CaptureMeter(value:fraction).frame(width:side-10) }
                    Text(camera.busy ? "Đang chụp…" : hint).font(.headline)
                    Text("Hướng đầu ngón vào camera, mặt móng ở trên. Dùng nền trơn tương phản với ngón.")
                        .font(.subheadline).foregroundStyle(.secondary)
                    Button { camera.capture(filtered:false) } label: {
                        Label("Chụp ngay",systemImage:"camera.fill")
                    }.buttonStyle(StudioButton()).disabled(!canShoot)
                    if camera.canTrack {
                        Toggle("Tự chụp khi giữ yên",isOn:$automatic).tint(.nailMint)
                    }
                }.padding(16).frame(maxWidth:.infinity,minHeight:proxy.size.height)
            }
        }
        .multilineTextAlignment(.center).background(StudioBackground())
        .onChange(of:phase,initial:true) { _,state in
            hold = CaptureHold()
            fraction = 0
            if state == .active { camera.open() } else { camera.stop() }
        }
        .onDisappear { camera.stop() }
        .onChange(of:automatic) { _,_ in hold = CaptureHold(); fraction = 0 }
        .onChange(of:camera.archImage) { _,image in if let image { finish(image) } }
        .task(id:camera.archFrame?.time) {
            guard canShoot, let frame = camera.archFrame else { return }
            let fresh = ProcessInfo.processInfo.systemUptime-frame.time < 0.5
            let contour = fresh && automatic ? frame.contour : nil
            fraction = hold.update(center:contour?.center,width:contour?.span ?? 0,at:frame.time)
            hint = frame.issue?.message(for:NailTarget.all[target]) ??
                (contour == nil ? "Căn vòm móng theo nét đứt" : "Giữ yên để tự chụp")
            if fraction >= 1 { camera.capture(filtered:false); return }
            do { try await Task.sleep(for:.milliseconds(540)) } catch { return }
            if !Task.isCancelled { hold = CaptureHold(); fraction = 0; hint = "Căn vòm móng theo nét đứt" }
        }
        .sensoryFeedback(.selection,trigger:fraction > 0) { _,started in started && haptics }
    }
}

struct CurvatureScanScreen: View {
    let target: Int
    let flat: Double
    let apply: (Double) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var photo: UIImage?
    @State private var selection: PhotosPickerItem?
    @State private var camera = false
    @State private var message: String?
    @State private var loading = false
    @State private var marking = false
    @State private var zoom = 1.0
    @State private var pan = CGSize.zero
    @GestureState private var drag = CGSize.zero
    @State private var points: [CGPoint] = []
    @State private var selected = 0
    @State private var demo = false
    @AppStorage("studio.haptics") private var haptics = true

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                let side = min(proxy.size.width-32, max(245, proxy.size.height*0.50))
                ScrollView {
                    VStack(spacing: 14) {
                        HStack(spacing: 12) {
                            Manicure(hand: target / 5, fingers: [target % 5])
                                .frame(width: 70, height: 82).accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(NailTarget.all[target].title).font(.headline)
                                Text("Móng có dấu tích").font(.subheadline).foregroundStyle(Color.petal)
                            }
                        }.accessibilityElement(children: .combine)
                            .accessibilityIdentifier("archFinger")
                        if photo != nil || demo {
                            viewport(side: side)
                            if marking { markers(side: side) } else { adjustments }
                            Button("Chọn ảnh khác") { reset() }.frame(minHeight: 40)
                        } else {
                            instructions
                        }
                    }.padding(.horizontal, 16).padding(.vertical, 10)
                        .frame(maxWidth: .infinity)
                }.scrollBounceBehavior(.basedOnSize)
            }
            .navigationTitle("Đo vòm móng").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Hủy") { dismiss() } } }
            .background(StudioBackground())
            .fullScreenCover(isPresented: $camera) {
                NailPhotoCamera(target: target) { image in
                    camera = false
                    if let image { photo = image; zoom = 1/Camera.archFraction }
                }
            }
            .task(id: selection) {
                guard let selection else { return }
                loading = true
                defer { loading = false }
                guard let data = try? await selection.loadTransferable(type: Data.self),
                      let image = UIImage(data: data) else {
                    message = "Không đọc được ảnh. Hãy chọn ảnh khác."
                    return
                }
                if !Task.isCancelled { photo = image }
            }
        }.preferredColorScheme(.dark).tint(.nailMint)
            .sensoryFeedback(.selection, trigger: points.count) { old, new in haptics && new > old }
            .sensoryFeedback(.success, trigger: photo != nil) { _, taken in haptics && taken }
    }

    private var instructions: some View {
        VStack(spacing: 16) {
            ProfileDiagram().frame(width: 240, height: 112)
            Text("Chụp ngang đầu móng").font(.title2.bold())
            Text("Căn vòm vào khung và giữ yên để máy tự chụp. Hướng đầu ngón thẳng vào camera sau, mặt móng ở trên. Giữ hai mép và đỉnh vòm rõ nét. Nếu ảnh mờ, lùi máy rồi phóng ảnh ở bước sau.")
                .foregroundStyle(.secondary)
            Button { requestCamera() } label: {
                Label("Chụp đầu móng", systemImage: "camera")
            }.buttonStyle(StudioButton()).accessibilityIdentifier("captureProfile")
            PhotosPicker(selection: $selection, matching: .images) {
                Label("Chọn ảnh có sẵn", systemImage: "photo")
                    .frame(minHeight: 44)
            }
            #if targetEnvironment(simulator)
            if CommandLine.arguments.contains("--optics-fixture") {
                Button("Mẫu mô phỏng") { demo = true }.accessibilityIdentifier("loadProfileFixture")
            }
            #endif
            if loading { ProgressView() }
            if let message { Text(message).foregroundStyle(.yellow) }
            Text("Chỉ lưu tỉ lệ vòm. Nếu không nhìn rõ đủ ba mốc, hãy dùng một trong ba mức vòm có sẵn.")
                .font(.footnote).foregroundStyle(.secondary)
        }.multilineTextAlignment(.center).disabled(loading)
    }

    private func requestCamera() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera),
              UIImagePickerController.isCameraDeviceAvailable(.rear) else {
            message = "Camera sau không khả dụng. Bạn có thể chọn ảnh có sẵn."
            return
        }
        Task {
            if await AVCaptureDevice.requestAccess(for: .video) {
                camera = true
            } else {
                message = "Chưa có quyền camera. Chọn ảnh có sẵn hoặc bật quyền trong Cài đặt."
            }
        }
    }

    private func imageLayer(side: CGFloat) -> some View {
        Group {
            if let photo {
                Image(uiImage: photo).resizable().scaledToFill()
            } else {
                ProfileDiagram()
            }
        }
        .frame(width: side, height: side)
        .scaleEffect(zoom)
        .offset(x: (pan.width+drag.width)*side, y: (pan.height+drag.height)*side)
    }

    // Reuse the displayed crop and its exact transforms so picked points and the reticle agree.
    private func loupe(_ point: CGPoint, side: CGFloat) -> some View {
        let diameter = min(108, side * 0.32)
        return imageLayer(side: side)
            .offset(x: (0.5-point.x)*side, y: (0.5-point.y)*side)
            .scaleEffect(2.5)
            .frame(width: diameter, height: diameter)
            .background(Color.nailInk)
            .clipShape(Circle())
            .overlay {
                Circle().stroke(.white, lineWidth: 2)
                Image(systemName: "plus").font(.title3.bold()).foregroundStyle(.yellow).shadow(color: .black, radius: 1)
            }
            .shadow(color: .black.opacity(0.5), radius: 4)
            .position(x: point.x < 0.5 ? side-diameter/2-10 : diameter/2+10,
                      y: point.y < 0.35 ? side-diameter/2-10 : diameter/2+10)
            .allowsHitTesting(false).accessibilityHidden(true)
    }

    private func viewport(side: CGFloat) -> some View {
        ZStack {
            imageLayer(side: side)
            if marking {
                ProfileOverlay(points: $points, selected: $selected, side: side)
                if let point = points.indices.contains(selected) ? points[selected] : points.last {
                    loupe(point, side: side)
                }
            }
        }
        .frame(width: side, height: side)
        .background(Color(white: 0.1), in: RoundedRectangle(cornerRadius: 14))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 3)
            .updating($drag) { gesture, state, _ in
                state = CGSize(width: gesture.translation.width/side, height: gesture.translation.height/side)
            }.onEnded { gesture in
                pan = limited(CGSize(width: pan.width+gesture.translation.width/side,
                                     height: pan.height+gesture.translation.height/side))
            }, including: marking ? .subviews : .gesture)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Ảnh đầu móng")
        .accessibilityIdentifier("profileImage")
    }

    private func limited(_ offset: CGSize) -> CGSize {
        let s = photo?.size ?? CGSize(width: 1,height: 1)
        let base = max(1,min(s.width,s.height))
        let x = max(0,(s.width/base*zoom-1)/2), y = max(0,(s.height/base*zoom-1)/2)
        return CGSize(width: min(x,max(-x,offset.width)), height: min(y,max(-y,offset.height)))
    }

    private var adjustments: some View {
        VStack(spacing: 12) {
            Text("Phóng ảnh và kéo móng vào giữa khung.").foregroundStyle(.secondary)
            HStack {
                Image(systemName: "minus.magnifyingglass")
                Slider(value: $zoom, in: 1...8).accessibilityLabel("Phóng ảnh")
                Image(systemName: "plus.magnifyingglass")
            }.onChange(of: zoom) { _,_ in pan = limited(pan) }
            Button("Đặt ba mốc") { marking = true }.buttonStyle(MintButton())
                .accessibilityIdentifier("markProfile")
        }
    }

    @ViewBuilder private func markers(side: CGFloat) -> some View {
        HStack(spacing: 10) {
            ForEach(0..<3, id: \.self) { i in
                Button(["1  Trái","2  Phải","3  Đỉnh"][i]) { selected = i }
                    .font(.subheadline.bold())
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background((i == selected ? Color.nailMint : .white).opacity(i == selected ? 0.2 : 0.07),
                                in: Capsule())
                    .disabled(i > points.count)
            }
        }
        HStack(spacing: 8) {
            Button("Căn ảnh") { marking = false; points = []; selected = 0 }
            Spacer()
            nudge("arrow.left", -1, 0, side)
            nudge("arrow.up", 0, -1, side)
            nudge("arrow.down", 0, 1, side)
            nudge("arrow.right", 1, 0, side)
        }
        if let alpha = try? ArchProfile.ratio(points),
           let factor = NailSizingEngine.curvatureFactor(height: alpha, chord: 1) {
            Text("Cung ước tính  \(decimalMM(flat*factor)) mm")
                .font(.headline.monospacedDigit())
            Button("Áp dụng cho ngón này") { apply(alpha); dismiss() }
                .buttonStyle(MintButton()).accessibilityIdentifier("applyProfile")
            Text("Kính lúp 2,5× theo mốc đang chọn. Dùng mũi tên để chỉnh từng điểm.").font(.footnote).foregroundStyle(.secondary)
        } else {
            Text(instruction).foregroundStyle(points.count == 3 ? Color.yellow : .white)
                .multilineTextAlignment(.center)
        }
    }

    private var instruction: String {
        if points.count < 3 { return ["Chạm mép trái của móng.", "Chạm mép phải của móng.", "Chạm đỉnh vòm ở giữa."][points.count] }
        do { _ = try ArchProfile.ratio(points) }
        catch let issue as ArchProfile.Issue { return issue.rawValue }
        catch { return "Kiểm tra lại ba điểm." }
        return ""
    }

    private func nudge(_ icon: String, _ x: Double, _ y: Double, _ side: CGFloat) -> some View {
        Button {
            guard points.indices.contains(selected) else { return }
            let p = points[selected]
            points[selected] = CGPoint(x: min(1,max(0,p.x+x/side)), y: min(1,max(0,p.y+y/side)))
        } label: { Image(systemName: icon).frame(width: 44,height: 44) }
            .disabled(!points.indices.contains(selected))
            .accessibilityIdentifier("profile-" + icon)
    }

    private func reset() {
        photo = nil
        demo = false
        selection = nil
        points = []
        selected = 0
        zoom = 1
        pan = .zero
        marking = false
        message = nil
    }
}

private struct ProfileOverlay: View {
    @Binding var points: [CGPoint]
    @Binding var selected: Int
    let side: CGFloat
    @State private var moving: Int?

    var body: some View {
        Canvas { ctx, size in
            let pts = points.map { CGPoint(x: $0.x*size.width, y: $0.y*size.height) }
            if pts.count >= 2 {
                var chord = Path()
                chord.move(to: pts[0])
                chord.addLine(to: pts[1])
                ctx.stroke(chord, with: .color(.white), style: StrokeStyle(lineWidth: 1, dash: [5,4]))
                let dx = pts[1].x - pts[0].x, dy = pts[1].y - pts[0].y
                let mid = CGPoint(x: (pts[0].x + pts[1].x)/2, y: (pts[0].y + pts[1].y)/2)
                var axis = Path()
                axis.move(to: mid)
                axis.addLine(to: CGPoint(x: mid.x + dy/2, y: mid.y - dx/2))
                ctx.stroke(axis, with: .color(.yellow.opacity(0.7)), style: StrokeStyle(lineWidth: 1, dash: [3,4]))
                if let ratio = try? ArchProfile.ratio(points) {
                    let a = pts[0], b = pts[1]
                    let dx = b.x-a.x, dy = b.y-a.y
                    // Render the same circular arc used by curvatureFactor.
                    var curve = Path()
                    for i in 0...80 {
                        let u = Double(i)/80
                        var v = 0.0
                        if ratio > 0.0001 {
                            let radius = (0.25 + ratio*ratio)/(2*ratio)
                            v = sqrt(max(0,radius*radius-(u-0.5)*(u-0.5))) - radius + ratio
                        }
                        let p = CGPoint(x: a.x+u*dx+v*dy, y: a.y+u*dy-v*dx)
                        if i == 0 { curve.move(to: p) } else { curve.addLine(to: p) }
                    }
                    ctx.stroke(curve, with: .color(.nailMint), lineWidth: 2)
                }
            }
            for (i,p) in pts.enumerated() {
                let circle = Path(ellipseIn: CGRect(x: p.x-9,y: p.y-9,width: 18,height: 18))
                ctx.stroke(circle, with: .color(.black.opacity(0.8)), lineWidth: 5)
                ctx.stroke(circle, with: .color(i == selected ? .yellow : .nailMint), lineWidth: 2)
                ctx.fill(Path(ellipseIn: CGRect(x: p.x-2,y: p.y-2,width: 4,height: 4)), with: .color(.white))
            }
        }
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 0)
            .onChanged { value in
                if moving == nil {
                    let start = value.startLocation
                    let near = points.indices.filter { i in
                        hypot(points[i].x*side-start.x, points[i].y*side-start.y) < 18
                    }
                    moving = points.count == 3 ? near.first ?? selected : selected
                }
                guard let i = moving else { return }
                let p = CGPoint(x: min(1,max(0,value.location.x/side)), y: min(1,max(0,value.location.y/side)))
                if points.indices.contains(i) { points[i] = p }
                else if i == points.count { points.append(p) }
                selected = i
            }.onEnded { _ in
                moving = nil
                if points.count < 3 { selected = points.count }
            })
    }
}

private struct ProfileDiagram: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            let l = CGPoint(x: w*0.16, y: h*0.58)
            let r = CGPoint(x: w*0.84, y: h*0.58)
            let peak = CGPoint(x: w*0.5, y: h*0.58-w*0.14)
            var finger = Path()
            finger.move(to: l)
            finger.addQuadCurve(to: r, control: CGPoint(x: w*0.5, y: h*0.58-w*0.28))
            finger.addCurve(to: l, control1: CGPoint(x: w*0.90,y: h*0.58+w*0.25),
                            control2: CGPoint(x: w*0.1, y: h*0.58+w*0.25))
            ctx.fill(finger, with: .linearGradient(Gradient(colors: [Color(red: 0.98,green: 0.73,blue: 0.64),
                Color(red: 0.47, green: 0.23, blue: 0.22)]), startPoint: peak, endPoint: CGPoint(x: w/2,y:h)))
            var line = Path()
            line.move(to: l)
            line.addQuadCurve(to: r, control: CGPoint(x: w/2, y: h*0.58-w*0.28))
            ctx.stroke(line, with: .color(.white), style: StrokeStyle(lineWidth: 6,lineCap: .round))
            for p in [l,r,peak] {
                ctx.fill(Path(ellipseIn: CGRect(x:p.x-5,y:p.y-5,width:10,height:10)),with:.color(.nailMint))
            }
        }.accessibilityHidden(true)
    }
}
