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
    // The caliper follows a fingertip, so both lines are ready to be sighted.
    let live: Bool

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

            // Dark glass mirrors the eye. An eye seen inside this ring looks straight down.
            let reach = min(4.2*unit, half - 1.4*unit)
            if reach >= 2*unit {
                let ring = CGRect(x: center-reach, y: tip - 9*unit - reach, width: 2*reach, height: 2*reach)
                ctx.fill(Path(ellipseIn: ring), with: .color(.black))
                ctx.stroke(Path(ellipseIn: ring), with: .color(.white.opacity(live ? 0.34 : 0.18)), lineWidth: 1)
                for turn in 0..<4 {
                    let angle = Double(turn) * .pi/2
                    var mark = Path()
                    mark.move(to: CGPoint(x: ring.midX + cos(angle)*reach, y: ring.midY + sin(angle)*reach))
                    mark.addLine(to: CGPoint(x: ring.midX + cos(angle)*(reach-4), y: ring.midY + sin(angle)*(reach-4)))
                    ctx.stroke(mark, with: .color(.white.opacity(0.34)), lineWidth: 1)
                }
            }

            for i in -50...50 {
                let x = w/2 + Double(i)*unit
                guard x >= 0 && x <= w else { continue }
                let long = i%5 == 0
                ctx.fill(Path(CGRect(x: x-0.35, y: 0, width: 0.7, height: long ? 16 : 8)),
                         with: .color(.white.opacity(long ? 0.42 : 0.2)))
            }
            for (index, x) in [center-half, center+half].enumerated() {
                let active = activeEdge == index
                if active || live {
                    let glow = active ? 0.3 : 0.1
                    ctx.fill(Path(CGRect(x: x-10, y: 0, width: 20, height: h)),
                             with: .linearGradient(Gradient(colors: [.clear, Color.nailMint.opacity(glow), .clear]),
                             startPoint: CGPoint(x: x-10, y: 0), endPoint: CGPoint(x: x+10, y: 0)))
                }
                ctx.fill(Path(CGRect(x: x-0.5, y: 0, width: 1, height: h)),
                         with: .color(.nailMint.opacity(live || active ? 1 : 0.66)))
                ctx.fill(Path(ellipseIn: CGRect(x: x-3, y: 21, width: 6, height: 6)), with: .color(.nailMint))
            }
        }
        .background(Color(red: 0.043, green: 0.051, blue: 0.071))
        .clipped().allowsHitTesting(false).accessibilityHidden(true)
    }
}

// The ruler strip under the readout. It slides when the opening changes.
private struct Ticks: View, Animatable {
    var value: Double
    var animatableData: Double {
        get { value }
        set { value = newValue }
    }
    let blind: Bool
    static let pitch = 7.0

    var body: some View {
        Canvas { ctx, size in
            let mid = size.width/2
            let span = Int((mid/Self.pitch).rounded(.up)) + 1
            let middle = Int((value*10).rounded())
            for tick in (middle-span)...(middle+span) where (50...220).contains(tick) {
                let x = mid + (Double(tick) - value*10)*Self.pitch
                let fade = max(0, 1 - abs(x-mid)/mid)
                let whole = tick%10 == 0
                let height = whole ? 20.0 : (tick%5 == 0 ? 14 : 8)
                ctx.fill(Path(roundedRect: CGRect(x: x-0.75, y: size.height-height-2, width: 1.5, height: height),
                              cornerRadius: 0.75),
                         with: .color(.white.opacity((whole ? 0.9 : 0.42)*fade)))
                if whole && !blind {
                    let label: Text = Text("\(tick/10)").font(.caption2.monospacedDigit())
                        .foregroundStyle(Color.white.opacity(0.62*fade))
                    ctx.draw(label, at: CGPoint(x: x, y: 8))
                }
            }
            ctx.fill(Path(roundedRect: CGRect(x: mid-1.5, y: 16, width: 3, height: size.height-16), cornerRadius: 1.5),
                     with: .color(.nailMint))
        }
    }
}

// Dragging the strip changes both lines a tenth of a millimetre at a time.
private struct Wheel: View {
    @Binding var value: Double
    let blind: Bool
    let edited: () -> Void
    @State private var origin: Double?
    @State private var fine: Double?

    var body: some View {
        Ticks(value: fine ?? value, blind: blind)
            .frame(height: 46)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 2)
                .onChanged { drag in
                    let start = origin ?? value
                    origin = start
                    // The strip stays under the finger. Only the opening snaps to tenths.
                    let exact = min(22, max(5, start - drag.translation.width/Ticks.pitch/10))
                    fine = exact
                    set((exact*10).rounded()/10)
                }
                .onEnded { _ in
                    origin = nil
                    fine = nil
                })
            .accessibilityElement()
            .accessibilityLabel("Độ mở hai vạch")
            .accessibilityValue(blind ? "Ẩn số đo" : "\(decimalMM(value)) mi li mét")
            .accessibilityIdentifier("widthWheel")
            .accessibilityAdjustableAction { direction in
                set(min(22, max(5, ((value + (direction == .increment ? 0.1 : -0.1))*10).rounded()/10)))
            }
    }

    private func set(_ next: Double) {
        guard next != value else { return }
        value = next
        edited()
    }
}

/// A second, independent alignment of a finger that already has a width.
struct SecondLook {
    // Away from the first reading on purpose.
    let opening: Double
    let number, count: Int
}

struct NailSizerScreen: View {
    @ObservedObject var service: PhysicalDisplayService
    let mode: SizingMode
    let slot: Int
    let unit: Double
    let previous: Alignment?
    // Slots that already hold a width, for the progress marks.
    let measured: Set<Int>
    let cancel: () -> Void
    let back: (() -> Void)?
    let engine: NailSizingEngine
    let record: (Double?, Double, Bool, Double, EyeReading, PersonalFit.Sample?, Double?) -> Void
    var fit = PersonalFit(samples: [])
    var check: SecondLook?
    @AppStorage("screen.ai.enabled") private var assisted = true
    @AppStorage("studio.haptics") private var haptics = true
    @AppStorage("screen.useEyes") private var useEyes = false
    @AppStorage("screen.pd") private var pd = 0.0
    @AppStorage("screen.bright") private var bright = true
    // A thumb that lies across the glass once usually lies that way every time.
    @AppStorage("screen.thumbAcross") private var thumbAcross = false
    @StateObject private var eyes = EyeParallaxService()
    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var reduced
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var opening = 11.0
    @State private var shift = 0.0
    @State private var sideways = false
    @State private var activeEdge: Int?
    @State private var follower = ContactFollower()
    @State private var suggestion: Double?
    @State private var spread = 0.0
    @State private var learned = 0
    // An opening that already drew one warning.
    @State private var doubt: Double?
    @State private var moved = false
    @State private var ticks = 0
    @State private var lastTick = 0.0
    @State private var alarm = 0
    @State private var started = ProcessInfo.processInfo.systemUptime
    @State private var showHelp = false
    @State private var showAI = false
    @State private var tiltWarning = false

    private var target: Int { mode.targets[slot] }
    private var useAI: Bool { assisted && !mode.trial && check == nil }
    private var blind: Bool { mode.trial || check != nil }
    private var personal: Bool { (40...85).contains(pd) }
    private var trackEyes: Bool { useEyes && !mode.trial }
    private var placed: Bool { follower.anchor != nil }
    private var matches: Bool { suggestion.map { abs($0 - opening) < 0.05 } ?? false }
    private var doubtful: Bool { doubt.map { abs($0 - opening) < 0.05 } ?? false }
    private var now: TimeInterval { ProcessInfo.processInfo.systemUptime }
    private var lean: Double { useAI ? fit.offset() : 0 }
    private var home: EdgeFit {
        EdgeFit(width: check?.opening ?? previous?.screen ?? suggestion ?? engine.fingers[target%5].start,
                shift: follower.anchor.map { Self.centre($0 + lean) } ?? (check == nil ? previous?.shift : nil) ?? 0)
    }
    private var canReset: Bool {
        !mode.trial && (abs(opening - home.width) > 0.05 || abs(shift - home.shift) > 0.02)
    }
    // Left unrounded, so following a slide never looks like an edit.
    private static func centre(_ mm: Double) -> Double { min(8, max(-8, mm)) }

    private var status: (text: String, symbol: String, lit: Bool)? {
        guard useAI else { return nil }
        guard let suggestion else {
            return (learned == 0 && previous == nil ? "AI học từ ngón này" : "Tự căn", "sparkles", false)
        }
        if matches {
            return ("AI gợi ý · ±\(decimalMM(max(0.1, (spread*10).rounded()/10))) mm", "sparkles", true)
        }
        let change = opening - suggestion
        return ("Đã chỉnh \(change > 0 ? "+" : "−")\(decimalMM(abs(change))) mm", "slider.horizontal.3", false)
    }
    private var hint: String {
        if mode == .trialA { return "Xoay thước để hai vạch chạm hai mép móng" }
        if mode.trial { return "Căn hai mép móng tại chỗ rộng nhất" }
        if doubtful { return "Khác xa các ngón đã đo · Xem lại hai mép hoặc bấm lần nữa" }
        if activeEdge != nil { return "Kéo chậm để chỉnh từng 0,1 mm" }
        if !placed { return "Đặt đệm ngón lên hình móng · Vạch tự bám theo" }
        if check != nil && !moved { return "Vạch cố ý mở lệch · Kéo cho khớp lại hai mép" }
        if matches && check == nil { return "AI đã mở sẵn · Vuốt từng bên kính để chỉnh mép" }
        if canReset { return "Nhắm một mắt, liếc lại cả hai mép rồi bấm tiếp" }
        return "Vuốt từng bên kính, đưa vạch tới chỗ móng gặp da"
    }
    private var direction: String {
        if sideways { return target < 5 ? "Đặt ngón từ bên trái" : "Đặt ngón từ bên phải" }
        return "Đặt ngón từ dưới lên"
    }
    private var next: String {
        if check != nil { return "Ghi lượt kiểm" }
        if doubtful { return "Vẫn ghi \(decimalMM(opening)) mm" }
        if previous != nil { return "Xác nhận" }
        if slot+1 == mode.targets.count { return "Hoàn tất" }
        if mode.trial { return "Ghi nhận" }
        if mode == .both && slot == 4 { return "Tiếp theo · Tay phải" }
        return "Tiếp theo · Ngón " + fingerNames[mode.targets[slot+1]%5].lowercased()
    }

    var body: some View {
        GeometryReader { proxy in
            let preferred = (typeSize.isAccessibilitySize ? 452.0 : 346.0) + (trackEyes ? 24 : 0)
            let panel = min(preferred, max(240, proxy.size.height - 43*unit))
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 6) {
                        header
                        if trackEyes { eyeStatus.frame(minHeight: 20) }
                        readout
                        tools
                        Wheel(value: $opening, blind: blind, edited: tick)
                        Button { confirm(opening) } label: {
                            // The label changes meaning, so it switches at once instead of fading.
                            HStack {
                                Text(next).contentTransition(.identity)
                                Image(systemName: doubtful ? "exclamationmark.triangle" : "checkmark")
                                    .contentTransition(.identity)
                            }
                            .transaction { $0.animation = nil }
                            .id(doubtful)
                        }.buttonStyle(StudioButton()).accessibilityLabel(next).accessibilityIdentifier("confirmWidth")
                            .disabled(check != nil && !moved)
                        footer
                    }
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 18).padding(.vertical, 4)
                    .frame(minHeight: panel)
                }
                .scrollBounceBehavior(.basedOnSize)
                .frame(height: panel)
                Divider()
                Caliper(unit: unit, opening: opening, shift: shift, target: target, sideways: sideways,
                        activeEdge: activeEdge, live: placed && !mode.trial)
                    .overlay {
                        if mode != .trialA {
                            GeometryReader { area in
                                GlassControls(guide: Placement(size: area.size, unit: unit, widthMM: opening,
                                    shiftMM: shift, target: target, sideways: sideways),
                                    opening: $opening, shift: $shift, activeEdge: $activeEdge,
                                    placed: placed, blind: blind, place: place, slide: slide,
                                    lift: { follower.lift() }, edited: tick)
                                    .id(slot * 2 + (sideways ? 1 : 0))
                            }
                        }
                    }
            }
        }
        .ignoresSafeArea(.container, edges: .bottom)
        .background(StudioBackground())
        // The finger enters over the bottom edge, where a stray swipe would leave the app.
        .defersSystemGestures(on: .bottom)
        .persistentSystemOverlays(.hidden)
        .onChange(of: slot, initial: true) { _, _ in load() }
        .onDisappear { service.stop(); eyes.stop() }
        .onChange(of: useEyes) { _, _ in updateScreen() }
        .onChange(of: phase) { _, _ in updateScreen() }
        .onChange(of: bright) { _, _ in updateScreen() }
        .sensoryFeedback(.selection, trigger: ticks) { _, _ in haptics }
        .sensoryFeedback(.warning, trigger: alarm) { _, _ in haptics }
        .alert("AI cá nhân", isPresented: $showAI) {
            Button("Đã hiểu") {}
        } message: {
            Text("Mười móng của một người thường to nhỏ theo nhau. Sau mỗi ngón bạn xác nhận, AI ước lượng lại các ngón còn lại và mở sẵn hai vạch gần đúng chỗ. Số sau dấu ± là khoảng AI còn chưa chắc. Màn hình không nhìn thấy mép móng, nên bạn vẫn là người căn và quyết định. Có thể tắt AI trong Tùy chọn.")
        }
        .alert("iPhone đang nghiêng", isPresented: $tiltWarning) {
            Button("Căn lại", role: .cancel) {}
            Button("Vẫn ghi nhận") { save(opening) }
        } message: {
            Text("Đặt máy nằm phẳng và nhìn thẳng xuống để kiểm tra lại hai mép móng.")
        }
        .sheet(isPresented: $showHelp) { SizerHelp(trial: mode.trial, pads: mode != .trialA) }
    }

    private var header: some View {
        HStack(spacing: 6) {
            Button(action: back ?? cancel) {
                // The same glass buttons as on the camera screens.
                RoundGlyph(name: back == nil ? "xmark" : "chevron.left")
            }.accessibilityLabel(back == nil ? "Đóng" : "Quay lại").accessibilityIdentifier("previousFinger")
            Spacer(minLength: 0)
            Manicure(hand: target/5, fingers: [target%5])
                .frame(width: 47, height: 55).accessibilityHidden(true)
            VStack(spacing: 3) {
                Text(NailTarget.all[target].title).font(.system(.headline, design: .serif, weight: .semibold))
                Text(progress)
                    .font(.caption).foregroundStyle(.secondary).monospacedDigit()
                if !mode.trial { marks }
            }
            Spacer(minLength: 0)
            Menu {
                Button("Cách đo trên kính") { showHelp = true }
                if !mode.trial { Toggle("Camera trước • Khoảng cách mắt", isOn: $useEyes) }
                Toggle("Tăng sáng", isOn: $bright)
                Button("Không thấy mép • Bỏ qua") { confirm(nil) }
                Button("Thoát lượt đo", role: .destructive, action: cancel)
            } label: {
                RoundGlyph(name: "ellipsis")
            }.accessibilityLabel("Tùy chọn đo")
        }
    }

    private var progress: String {
        if let check { return "Đo kiểm \(check.number) / \(check.count)" }
        return mode.trial ? "Lần \(slot%3+1)/3 · \(mode.title)" : "Ngón \(slot+1) / \(mode.targets.count)"
    }

    // One mark per finger of the session.
    private var marks: some View {
        HStack(spacing: 3) {
            ForEach(mode.targets.indices, id: \.self) { index in
                Capsule()
                    .fill(index == slot ? Color.nailMint
                          : (measured.contains(index) ? Color.nailMint.opacity(0.5) : Color.white.opacity(0.16)))
                    .frame(width: index == slot ? 14 : 6, height: 5)
                    .padding(.leading, index == 5 ? 5 : 0)
            }
        }
        .animation(reduced ? nil : .snappy(duration: 0.25), value: slot)
        .accessibilityHidden(true)
    }

    private var readout: some View {
        HStack(spacing: 8) {
            control("minus", "Thu 0,1 mm", "reduceWidth", disabled: opening <= 5) { nudge(-0.1) }
            Spacer(minLength: 0)
            if mode.trial {
                Text("Nhấc ngón, đặt lại").font(.headline)
            } else if check != nil {
                VStack(spacing: 2) {
                    Text("Căn lại bằng mắt").font(.headline)
                    Text("Ẩn số để hai lượt độc lập").font(.caption).foregroundStyle(.secondary)
                }.lineLimit(1).minimumScaleFactor(0.7)
            } else {
                Text("\(decimalMM(opening)) mm").font(.system(.largeTitle, design: .rounded).bold())
                    .monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
                    .contentTransition(.numericText(value: opening))
                    .foregroundStyle(doubtful ? Color.orange : Color.white)
                    .animation(reduced ? nil : .snappy(duration: 0.18), value: opening)
                    .accessibilityLabel("Độ mở \(decimalMM(opening)) mi li mét")
            }
            Spacer(minLength: 0)
            control("plus", "Mở 0,1 mm", "addWidth", disabled: opening >= 22) { nudge(0.1) }
        }.frame(minHeight: 46)
    }

    private var tools: some View {
        HStack(spacing: 8) {
            if let status {
                Button { showAI = true } label: {
                    HStack(spacing: 5) {
                        Image(systemName: status.symbol).symbolEffect(.bounce, value: status.lit && !reduced)
                        Text(status.text).monospacedDigit().lineLimit(1).minimumScaleFactor(0.7)
                    }
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(status.lit ? Color.nailInk : Color.white)
                    .padding(.horizontal, 12).frame(minHeight: 34)
                    .background {
                        Capsule().fill(.linearGradient(colors: status.lit ? [.nailMint, .cyan] :
                            [Color(red: 0.18, green: 0.15, blue: 0.34), Color(red: 0.1, green: 0.19, blue: 0.26)],
                            startPoint: .leading, endPoint: .trailing))
                            .overlay(Capsule().stroke(.white.opacity(0.24)))
                            .shadow(color: status.lit ? .nailMint.opacity(0.24) : .clear, radius: 10)
                    }
                    .frame(minHeight: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(status.text)
                .accessibilityIdentifier("fitStatus")
                .accessibilityHint("Tìm hiểu cách AI gợi ý độ mở")
            }
            if canReset {
                Button(action: reset) {
                    Image(systemName: "arrow.counterclockwise").font(.subheadline.bold())
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Đặt lại hai vạch").accessibilityIdentifier("resetGuide")
                .transition(.scale.combined(with: .opacity))
            }
            if target%5 == 0 {
                Button {
                    sideways.toggle()
                    if !mode.trial { thumbAcross = sideways }
                    follower.reset()
                    shift = 0
                    activeEdge = nil
                } label: {
                    Label(sideways ? "Đặt dọc" : "Đặt ngang", systemImage: sideways ? "arrow.up" : (target < 5 ? "arrow.right" : "arrow.left"))
                        .font(.footnote.bold()).padding(.horizontal, 12).frame(minHeight: 34)
                        .background(Color.nailMint.opacity(0.1), in: Capsule())
                        .frame(minHeight: 44).contentShape(Rectangle())
                }.accessibilityIdentifier("turnThumb")
            }
        }
        .frame(minHeight: 44)
        .animation(reduced ? nil : .snappy(duration: 0.2), value: canReset)
    }

    @ViewBuilder private var footer: some View {
        if service.tilted {
            Label("Đặt máy nằm phẳng", systemImage: "exclamationmark.triangle")
                .foregroundStyle(.yellow).font(.subheadline).padding(.top, 4)
        } else {
            Label(direction, systemImage: sideways ? (target < 5 ? "arrow.right" : "arrow.left") : "arrow.up")
                .font(.subheadline.weight(.medium)).padding(.top, 4)
                .accessibilityIdentifier("entryDirection")
            Text(hint)
                .font(.footnote)
                .foregroundStyle(doubtful ? Color.orange : (placed ? Color.nailMint : Color.secondary))
                .accessibilityIdentifier("fitHint")
        }
    }

    private func control(_ symbol: String, _ label: String, _ id: String, disabled: Bool,
                         action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.headline).frame(width: 46, height: 46)
                .studioGlass(in: Circle(), interactive: true)
        }
        // Holding the button keeps stepping, so a long way needs one press.
        .buttonRepeatBehavior(.enabled)
        .accessibilityLabel(label).accessibilityIdentifier(id).disabled(disabled)
    }

    private func load() {
        let guess = useAI ? fit.guess(target: target, engine: engine) : nil
        // A skipped finger starts again from what the other fingers now say.
        let proposed = check?.opening ?? (previous?.screen == nil ? guess.flatMap { $0.learned > 0 ? $0.width : nil }
            : previous?.suggestedOpening)
        let width = mode.trial ? Double(Int.random(in: 80...160))/10
            : check?.opening ?? previous?.screen ?? proposed ?? engine.fingers[target%5].start
        withAnimation(reduced ? nil : .snappy(duration: 0.34)) {
            opening = width
            shift = check == nil ? previous?.shift ?? 0 : 0
        }
        sideways = previous?.sideways ?? (!mode.trial && target%5 == 0 && thumbAcross)
        moved = false
        suggestion = proposed
        spread = guess?.spread ?? 0
        learned = guess?.learned ?? 0
        follower.reset()
        doubt = nil
        activeEdge = nil
        started = now
        updateScreen()
    }

    private func place(_ mm: Double) {
        let first = !placed
        let travel = follower.place(mm, at: now)
        let centre = Self.centre(first ? mm + lean : shift + travel)
        withAnimation(reduced ? nil : .snappy(duration: 0.28)) { shift = centre }
    }
    private func slide(_ mm: Double) {
        // Never fight the hand that is adjusting an edge.
        guard activeEdge == nil else { return }
        let travel = follower.move(mm, at: now)
        if travel != 0 { shift = Self.centre(shift + travel) }
    }
    private func nudge(_ delta: Double) {
        let next = min(22, max(5, ((opening+delta)*10).rounded()/10))
        guard next != opening else { return }
        opening = next
        tick()
    }
    // One tap per tenth when moving slowly, thinned out during a fast sweep.
    private func tick() {
        moved = true
        guard now - lastTick >= 0.035 else { return }
        lastTick = now
        ticks += 1
    }
    private func reset() {
        let start = home
        withAnimation(reduced ? nil : .snappy(duration: 0.24)) {
            opening = start.width
            shift = start.shift
        }
        doubt = nil
        moved = false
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
        // One question for an opening far from this person's other nails. A second tap keeps it.
        if let value, useAI, !doubtful,
           let distance = fit.surprise(target: target, width: value, engine: engine), distance > 2.8 {
            doubt = value
            alarm += 1
            return
        }
        save(value)
    }
    private func save(_ value: Double?) {
        if haptics && value != nil {
            if check.map({ $0.number == $0.count }) ?? (slot+1 == mode.targets.count) { UINotificationFeedbackGenerator().notificationOccurred(.success) }
            else { UISelectionFeedbackGenerator().selectionChanged() }
        }
        var reading = eyes.reading(defaultMM: engine.eyeMM)
        if reading.origin == .camera { reading.customIPD = personal }
        let width = value.map { ($0*10).rounded()/10 }
        // An opening accepted as proposed says nothing new, so it never becomes evidence.
        var sample: PersonalFit.Sample?
        if useAI, let width, !(suggestion.map { abs($0 - width) < 0.05 } ?? false) {
            sample = PersonalFit.Sample(target: target, width: width, offset: follower.anchor.map { shift - $0 })
        }
        record(width, shift, sideways, now-started, reading, sample, suggestion)
    }
    private func updateScreen() {
        if trackEyes && phase == .active { eyes.start(ipd: personal ? pd : engine.assumedIPD) } else { eyes.stop() }
        if phase == .active { service.start(bright: bright) } else { service.stop() }
    }
}

private struct SizerHelp: View {
    let trial: Bool
    let pads: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("1 · Đặt ngón") {
                    Text("Đặt iPhone nằm phẳng ở nơi đủ sáng. Đặt đệm ngón lên hình móng, móng ngửa lên.")
                    if pads {
                        Text("Giữ yên nửa giây đến khi vòng sáng khép lại. Hai vạch chạy tới ngón và bám theo khi bạn xê dịch hoặc nhấc lên đặt lại.")
                    }
                }
                Section("2 · Nhìn thẳng xuống") {
                    Text("Móng nằm cao hơn mặt kính khoảng 1 cm, nên nhìn xiên sẽ lệch. Nhắm một mắt và đưa mắt lên ngay trên đầu ngón.")
                    Text("Mẹo: vùng kính tối soi được mắt bạn. Khi thấy con mắt đang mở nằm trong vòng tròn phía trên đầu ngón là bạn đang nhìn thẳng.")
                }
                Section("3 · Căn hai mép") {
                    if pads {
                        Text("Dùng tay kia vuốt trên nửa kính trái hoặc phải, phía trên đầu ngón, để kéo từng vạch tới đúng mép móng ở chỗ rộng nhất. Không cần chạm trúng ô Mép. Mỗi nấc rung là 0,1 mm.")
                    }
                    Text("Thước cuộn và nút +/− đổi cả hai vạch cùng lúc. Giữ nút để chạy liên tục. Liếc lại cả hai mép một lượt rồi mới bấm nút hồng.")
                }
                if !trial {
                    Section("AI cá nhân") {
                        Text("Từ ngón thứ hai, AI mở sẵn hai vạch theo những ngón bạn đã xác nhận. Tay thứ hai thường chỉ cần kiểm tra lại.")
                        Text("Nếu một số đo khác xa các ngón còn lại, app hỏi lại một lần. Bấm lần nữa để giữ số đó. Màn hình không nhìn thấy mép móng, nên bạn luôn là người quyết định.")
                    }
                    Section("Đo kiểm") {
                        Text("Lệch 0,1 mm cũng có thể đổi mã khi móng nằm sát ranh hai cỡ. Hồ sơ chỉ mời đo lại những ngón đó.")
                        Text("Vạch mở lệch khỏi số cũ và số đo được ẩn, để lượt hai không bị lượt một kéo theo. Hai lượt cách nhau không quá 0,5 mm được lấy trung bình. Lệch hơn thì app giữ số mới và nhắc đo thêm.")
                    }
                }
            }
            .navigationTitle("Cách đo trên kính").navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("Xong") { dismiss() }.accessibilityIdentifier("closeSizerHelp") }
        }
    }
}
