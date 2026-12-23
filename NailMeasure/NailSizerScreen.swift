import SwiftUI

private struct Caliper: View, Animatable {
    let unit: Double
    var opening, shift: Double
    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(opening, shift) }
        set { opening = newValue.first; shift = newValue.second }
    }
    let target: Int
    let sideways: Bool
    let activeEdge: Int?
    let fixed: Bool

    var body: some View {
        Canvas { ctx, size in
            let guide = Placement(size: size, unit: unit, widthMM: opening, shiftMM: shift,
                                  target: target, sideways: sideways)
            switch guide.entry {
            case .bottom: break
            case .left:
                ctx.translateBy(x: size.width, y: 0)
                ctx.rotate(by: .degrees(90))
            case .right:
                ctx.rotate(by: .degrees(90))
                ctx.scaleBy(x: 1, y: -1)
            }

            let w = guide.breadth, h = guide.depth
            let half = guide.half, center = guide.center, tip = guide.tip
            let finger = CGRect(x: center-half-3*unit, y: tip, width: 2*half+6*unit, height: h-tip+18*unit)
            let nail = CGRect(x: center-half, y: tip+2*unit, width: 2*half, height: 13*unit)
            let silhouette = Path(roundedRect: finger, cornerRadius: finger.width*0.47)
            ctx.fill(silhouette, with: .linearGradient(Gradient(colors: [.white.opacity(0.15), .white.opacity(0.035)]),
                     startPoint: CGPoint(x: center, y: tip), endPoint: CGPoint(x: center, y: h)))
            ctx.stroke(silhouette, with: .color(.white.opacity(0.14)), lineWidth: 1)
            let plate = Path(roundedRect: nail, cornerRadius: min(half, 4*unit))
            ctx.fill(plate, with: .linearGradient(Gradient(colors: [
                Color(red: 1, green: 0.82, blue: 0.78).opacity(0.78),
                Color(red: 0.94, green: 0.45, blue: 0.53).opacity(0.52),
                Color(red: 0.63, green: 0.26, blue: 0.4).opacity(0.5)]),
                startPoint: CGPoint(x: nail.minX, y: nail.minY), endPoint: CGPoint(x: nail.maxX, y: nail.maxY)))
            let shine = CGRect(x: nail.minX + half * 0.32, y: nail.minY + 3*unit, width: 3, height: 4*unit)
            ctx.fill(Path(roundedRect: shine, cornerRadius: 1.5), with: .color(.white.opacity(0.55)))
            ctx.stroke(plate, with: .color(.white.opacity(0.24)), lineWidth: 1)
            let shaft = min(h - 20, tip + 22*unit)
            var arrow = Path()
            arrow.move(to: CGPoint(x: center, y: shaft))
            arrow.addLine(to: CGPoint(x: center, y: shaft-22))
            arrow.addLines([CGPoint(x: center-8, y: shaft-14), CGPoint(x: center, y: shaft-22),
                            CGPoint(x: center+8, y: shaft-14)])
            ctx.stroke(arrow, with: .color(.white.opacity(0.65)), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))

            for i in -50...50 {
                let x = w/2 + Double(i)*unit
                guard x >= 0 && x <= w else { continue }
                let long = i%5 == 0
                ctx.fill(Path(CGRect(x: x-0.35, y: 0, width: 0.7, height: long ? 16 : 8)),
                         with: .color(.white.opacity(long ? 0.42 : 0.2)))
            }
            for (index, x) in [center-half, center+half].enumerated() {
                if activeEdge == index || fixed {
                    let glow = activeEdge == index ? 0.26 : 0.08
                    ctx.fill(Path(CGRect(x: x-10, y: 0, width: 20, height: h)),
                             with: .linearGradient(Gradient(colors: [.clear, Color.nailMint.opacity(glow), .clear]),
                             startPoint: CGPoint(x: x-10, y: 0), endPoint: CGPoint(x: x+10, y: 0)))
                }
                ctx.fill(Path(CGRect(x: x-0.5, y: 0, width: 1, height: h)), with: .color(.nailMint))
                ctx.fill(Path(ellipseIn: CGRect(x: x-3, y: 21, width: 6, height: 6)), with: .color(.nailMint))
            }
        }
        .background(Color(red: 0.043, green: 0.051, blue: 0.071))
        .clipped().allowsHitTesting(false).accessibilityHidden(true)
    }
}

// Back of the hand, as seen by the person measuring it.
private struct FingerCue: View {
    let target: Int
    var body: some View {
        HStack(alignment: .bottom, spacing: 2) {
            ForEach(0..<5, id: \.self) { index in
                let finger = target < 5 ? 4-index : index
                Capsule().fill(finger == target%5 ? Color.nailMint : Color.white.opacity(0.28))
                    .frame(width: finger == 0 ? 7 : 5, height: [13.0, 24, 28, 25, 18][finger])
                    .rotationEffect(.degrees(finger == 0 ? (target < 5 ? 23 : -23) : 0), anchor: .bottom)
            }
        }.accessibilityHidden(true)
    }
}

struct NailSizerScreen: View {
    @ObservedObject var service: PhysicalDisplayService
    let mode: SizingMode
    let slot: Int
    let unit: Double
    let initial: Double
    let previous: Alignment?
    let cancel: () -> Void
    let back: (() -> Void)?
    let engine: NailSizingEngine
    let record: (Double?, Double, Bool, Double, EyeReading, TouchFit.Sample?, Double?) -> Void
    var singleThumb = false
    var fit = TouchFit(samples: [])
    @AppStorage("screen.ai.enabled") private var assisted = true
    @State private var radius: Double?
    @State private var suggestion: Double?
    @State private var showAI = false
    @State private var hadContact = false
    private var useAI: Bool { assisted && !mode.trial && !singleThumb }
    private var ready: Bool { fit.samples.count >= 2 }
    private var validExample: Bool {
        guard useAI, let radius, !service.tilted else { return false }
        return TouchFit.accepts(.init(target: target, radius: radius, width: opening), engine: engine)
    }
    private var matches: Bool { suggestion.map { abs($0 - opening) < 0.05 } ?? false }
    private var aiStatus: String {
        if suggestion != nil { return matches ? "AI gợi ý" : "Đã chỉnh" }
        if fixed && (!hadContact || !validExample || ready) { return "Căn tay" }
        return ready ? "AI sẵn sàng" : "AI · Mẫu \(fit.samples.count+1)/2"
    }
    @StateObject private var eyes = EyeParallaxService()
    @AppStorage("screen.useEyes") private var useEyes = false
    @AppStorage("screen.pd") private var pd = 0.0
    private var personal: Bool { (40...85).contains(pd) }
    private var trackEyes: Bool { useEyes && !mode.trial }
    @Environment(\.scenePhase) private var phase
    @AppStorage("screen.bright") private var bright = true
    @State private var opening = 11.0
    @State private var shift = 0.0
    @State private var sideways = false
    @State private var fixed = false
    @State private var activeEdge: Int?
    @Environment(\.accessibilityReduceMotion) private var reduced
    @State private var started = ProcessInfo.processInfo.systemUptime
    @State private var showHelp = false
    @State private var tiltWarning = false
    private var target: Int { mode.targets[slot] }
    private var hint: String {
        if mode.trial { return "Căn hai mép móng tại chỗ rộng nhất" }
        if activeEdge != nil { return "Kéo chậm để chỉnh từng 0,1 mm" }
        if useAI {
            if matches { return "Kiểm tra hai mép · Kéo nếu chưa khớp" }
            if !fixed { return ready ? "Giữ nhẹ trên hình móng để AI gợi ý" : "Giữ trên hình móng rồi căn hai mép làm mẫu" }
            if hadContact && radius == nil { return "Vùng chạm chưa rõ · Căn tay hoặc đặt lại tâm" }
            if hadContact && !validExample { return "Ngoài khoảng học · Vẫn có thể ghi số đo" }
            if hadContact && ready && suggestion == nil { return "Mẫu chưa khớp · Hãy căn lại hai mép" }
            if hadContact && !ready { return "Căn sát phần rộng nhất rồi xác nhận mẫu" }
        }
        if fixed { return "Kéo từng mép sát chỗ rộng nhất của móng" }
        return "Giữ trên hình móng để căn tâm · Kéo từng mép"
    }
    @Environment(\.dynamicTypeSize) private var typeSize
    private var direction: String {
        if sideways { return target < 5 ? "Đặt ngón từ bên trái" : "Đặt ngón từ bên phải" }
        return "Đặt ngón từ dưới lên"
    }
    private var next: String {
        if singleThumb { return "Thêm ngón cái" }
        if validExample && !ready && previous == nil && slot+1 < mode.targets.count {
            return "Xác nhận mẫu \(fit.samples.count+1)/2"
        }
        if previous != nil { return "Xác nhận" }
        if slot+1 == mode.targets.count { return "Hoàn tất" }
        if mode.trial { return "Ghi nhận" }
        if mode == .both && slot == 4 { return "Tiếp theo · Tay phải" }
        return "Tiếp theo · Ngón " + fingerNames[mode.targets[slot+1]%5].lowercased()
    }

    var body: some View {
        GeometryReader { proxy in
            let available = proxy.size.height
            let preferred = (typeSize.isAccessibilitySize ? 420.0 : 331.0) + (trackEyes ? 24 : 0)
            let panel = min(preferred, max(240, available - 43*unit))
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 5) {
                        header
                        if trackEyes { eyeStatus.frame(minHeight: 20) }
                        HStack(spacing: 8) {
                            if mode.trial {
                                Text("Nhấc ngón, đặt lại").font(.headline)
                            } else {
                                Text("\(decimalMM(opening)) mm").font(.system(.largeTitle,design: .rounded).bold())
                                    .monospacedDigit().accessibilityLabel("Độ mở \(decimalMM(opening)) mi li mét")
                            }
                            if target%5 == 0 {
                                Spacer(minLength: 0)
                                Button {
                                    sideways.toggle()
                                    resetCenter()
                                    activeEdge = nil
                                } label: {
                                    Label(sideways ? "Đặt dọc" : "Đặt ngang", systemImage: sideways ? "arrow.up" : (target < 5 ? "arrow.right" : "arrow.left"))
                                        .font(.subheadline.bold()).padding(.horizontal, 12).frame(minHeight: 44)
                                        .background(Color.nailMint.opacity(0.1), in: Capsule())
                                }.accessibilityIdentifier("turnThumb")
                            }
                        }.frame(minHeight: 44)
                        adjust
                        Button { confirm(opening) } label: {
                            HStack {
                                Text(next).contentTransition(.identity)
                                    .transaction { $0.animation = nil }
                                Image(systemName: "checkmark")
                            }
                        }.buttonStyle(MintButton()).accessibilityLabel(next).accessibilityIdentifier("confirmWidth")
                        if service.tilted {
                            Label("Đặt máy nằm phẳng", systemImage: "exclamationmark.triangle")
                                .foregroundStyle(.yellow).font(.subheadline).padding(.top, 5)
                        } else {
                            Label(direction, systemImage: sideways ? (target < 5 ? "arrow.right" : "arrow.left") : "arrow.up")
                                .font(.subheadline.weight(.medium)).padding(.top, 5)
                                .accessibilityIdentifier("entryDirection")
                            Text(hint)
                                .font(.footnote).foregroundStyle(fixed ? Color.nailMint : Color.secondary)
                                .accessibilityIdentifier("fitHint")
                        }
                    }
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 18).padding(.vertical, 4)
                    .frame(minHeight: panel)
                }
                .scrollBounceBehavior(.basedOnSize)
                .frame(height: panel)
                Divider()
                Caliper(unit: unit, opening: opening, shift: shift, target: target, sideways: sideways,
                        activeEdge: activeEdge, fixed: fixed && !mode.trial)
                    .animation(reduced || suggestion == nil ? nil : .easeOut(duration: 0.22), value: suggestion)
                    .overlay {
                        if !mode.trial {
                            GeometryReader { proxy in
                                GlassControls(guide: Placement(size: proxy.size, unit: unit, widthMM: opening,
                                    shiftMM: shift, target: target, sideways: sideways),
                                    opening: $opening, shift: $shift, fixed: $fixed, activeEdge: $activeEdge,
                                    onLock: lockContact, status: useAI ? aiStatus : nil, predicted: matches,
                                    explain: { showAI = true })
                                    .id(slot * 2 + (sideways ? 1 : 0))
                            }
                        }
                    }
            }
        }
        .ignoresSafeArea(.container, edges: .bottom)
        .background(Color.nailInk.ignoresSafeArea())
        .onChange(of: slot, initial: true) { _,_ in
            opening = mode.trial ? Double(Int.random(in: 80...160))/10 : previous?.screen ?? initial
            shift = previous?.shift ?? 0
            sideways = previous?.sideways ?? false
            fixed = previous != nil
            radius = nil
            suggestion = previous?.suggestedOpening
            hadContact = false
            activeEdge = nil
            started = ProcessInfo.processInfo.systemUptime
            updateScreen()
        }
        .onDisappear { service.stop(); eyes.stop() }
        .onChange(of: useEyes) { _,_ in updateScreen() }
        .onChange(of: phase) { _,_ in updateScreen() }
        .onChange(of: bright) { _,_ in updateScreen() }
        .alert("AI gợi ý độ mở", isPresented: $showAI) {
            Button("Đã hiểu") {}
        } message: {
            Text("Giữ nhẹ đệm ngón trên hình móng. Với hai ngón đầu, hãy tự căn hai mép và xác nhận mẫu. AI so sánh vùng chạm với các mẫu đã căn để gợi ý cho ngón sau. Chạm kính không cho biết mép móng thật. Hãy kiểm tra trước khi bấm tiếp. Bấm Đặt lại tâm để thử lại hoặc tắt AI trong Tùy chọn.")
        }
        .alert("iPhone đang nghiêng", isPresented: $tiltWarning) {
            Button("Căn lại", role: .cancel) {}
            Button("Vẫn ghi nhận") { save(opening) }
        } message: {
            Text("Đặt máy nằm phẳng và nhìn thẳng xuống để kiểm tra lại hai mép móng.")
        }
        .alert("Đặt ngón tay", isPresented: $showHelp) {
            Button("Đã hiểu") {}
        } message: {
            Text(mode.trial ? "Đặt máy nằm phẳng và căn hai vạch ở nơi rộng nhất của móng." : "Đặt iPhone nằm phẳng. Giữ đệm ngón trên hình móng đến khi vòng sáng khép lại. Điểm chạm chỉ gợi ý tâm. Nhìn thẳng xuống, dùng tay kia kéo các ô Mép để căn phần rộng nhất. Nút +/− đổi độ mở, mũi tên dịch cả hai vạch. Đặt lại tâm để thử lại.")
        }
    }

    private var header: some View {
        HStack(spacing: 6) {
            Button(action: back ?? cancel) {
                Image(systemName: back == nil ? "xmark" : "chevron.left").frame(width: 44,height: 44)
            }.accessibilityLabel(back == nil ? "Đóng" : "Quay lại").accessibilityIdentifier("previousFinger")
            Spacer(minLength: 0)
            FingerCue(target: target)
                .animation(reduced ? nil : .easeOut(duration: 0.2), value: target)
            VStack(spacing: 1) {
                Text(NailTarget.all[target].title).font(.headline)
                Text(singleThumb ? "Bổ sung cho ảnh" : mode.trial ? "Lần \(slot%3+1)/3 · \(mode.title)" : "Ngón \(slot+1) / \(mode.targets.count)")
                    .font(.caption).foregroundStyle(.secondary).monospacedDigit()
            }
            Spacer(minLength: 0)
            Menu {
                Button("Cách đặt ngón") { showHelp = true }
                if !mode.trial { Toggle("Camera trước • Khoảng cách mắt", isOn: $useEyes) }
                Toggle("Tăng sáng", isOn: $bright)
                Button("Không thấy mép • Bỏ qua") { confirm(nil) }
                Button("Thoát lượt đo", role: .destructive, action: cancel)
            } label: {
                Image(systemName: "ellipsis.circle").frame(width: 44,height: 44)
            }.accessibilityLabel("Tùy chọn đo")
        }
    }

    @ViewBuilder private var adjust: some View {
        HStack(spacing: 14) {
            control("minus", "Thu 0,2 mm", disabled: opening <= 5) { nudge(-0.2) }
            Slider(value: Binding(get: { opening }, set: { fixed = true; opening = $0 }), in: 5...22, step: 0.1)
                .accessibilityLabel("Độ mở hai vạch")
                .accessibilityValue(mode.trial ? "Ẩn số đo" : decimalMM(opening))
            control("plus", "Mở 0,2 mm", disabled: opening >= 22) { nudge(0.2) }
        }.sensoryFeedback(.selection, trigger: opening)
        if mode != .trialA {
            HStack(spacing: 12) {
                control(sideways ? "arrow.up" : "arrow.left", sideways ? "Dịch lên" : "Dịch trái", disabled: sideways ? shift >= 8 : shift <= -8) { offsetCenter(sideways ? 0.5 : -0.5) }
                Button {
                    resetCenter()
                } label: {
                    Label("Đặt lại tâm", systemImage: fixed && !mode.trial ? "lock.fill" : "scope")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }.font(.subheadline).disabled(shift == 0 && (!fixed || mode.trial))
                    .accessibilityIdentifier("centerGuide")
                control(sideways ? "arrow.down" : "arrow.right", sideways ? "Dịch xuống" : "Dịch phải", disabled: sideways ? shift <= -8 : shift >= 8) { offsetCenter(sideways ? -0.5 : 0.5) }
            }
        }
    }

    private func control(_ symbol: String, _ label: String, disabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.headline).frame(width: 46, height: 46)
                .background(.white.opacity(0.09), in: Circle())
        }.accessibilityLabel(label).accessibilityIdentifier(symbol == "plus" ? "addWidth" : (symbol == "arrow.left" ? "shiftLeft" : symbol)).disabled(disabled)
    }

    private func resetCenter() {
        if matches { opening = previous?.screen ?? initial }
        shift = 0
        fixed = false
        radius = nil
        suggestion = nil
        hadContact = false
    }
    private func lockContact(_ mm: Double, _ signal: Double?) {
        guard !fixed, phase == .active else { return }
        shift = mm
        fixed = true
        hadContact = true
        guard useAI, !service.tilted, let signal else { return }
        radius = signal
        if let width = fit.predict(target: target, radius: signal, engine: engine) {
            suggestion = width
            opening = width
        }
    }

    private func nudge(_ delta: Double) {
        fixed = true
        opening = min(22,max(5,((opening+delta)*10).rounded()/10))
    }
    private func offsetCenter(_ delta: Double) {
        fixed = true
        shift = min(8, max(-8, shift + delta))
    }
    private var eyeStatus: some View {
        TimelineView(.periodic(from: .now, by: 0.25)) { _ in
            let reading = eyes.reading(defaultMM: engine.eyeMM)
            let valid = reading.origin == .camera || reading.origin == .simulation
            Label("\(eyes.hint) · \(valid ? "≈" : "dùng") \(Int(reading.mm.rounded())) mm",
                  systemImage: valid ? "eye" : "eye.slash")
                .font(.footnote.monospacedDigit())
                .foregroundStyle(valid ? Color.nailMint : Color.yellow)
                .accessibilityIdentifier("eyeStatus")
        }
    }

    private func confirm(_ value: Double?) {
        if value != nil && service.tilted { tiltWarning = true; return }
        save(value)
    }
    private func save(_ value: Double?) {
        if value != nil { UISelectionFeedbackGenerator().selectionChanged() }
        var reading = eyes.reading(defaultMM: engine.eyeMM)
        if reading.origin == .camera { reading.customIPD = personal }
        let width = value.map { ($0*10).rounded()/10 }
        let sample = TouchFit.label(target: target, radius: useAI && !service.tilted ? radius : nil,
                                    width: width, suggestion: suggestion, engine: engine)
        record(width, shift, sideways, ProcessInfo.processInfo.systemUptime-started, reading, sample, suggestion)
    }
    private func updateScreen() {
        if trackEyes && phase == .active { eyes.start(ipd: personal ? pd : engine.assumedIPD) } else { eyes.stop() }
        if phase == .active { service.start(bright: bright) } else { service.stop() }
    }
}
