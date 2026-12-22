import SwiftUI

private struct Caliper: View {
    let unit, opening, shift: Double
    let leaveCameraClear: Bool
    let sideways, fromRight: Bool

    var body: some View {
        Canvas { ctx, size in
            let w = sideways ? size.height : size.width
            let h = sideways ? size.width : size.height
            if sideways {
                ctx.translateBy(x: fromRight ? size.width : 0, y: size.height)
                ctx.rotate(by: .degrees(-90))
                if fromRight { ctx.scaleBy(x: 1, y: -1) }
            }
            // Offset the entire measuring area away from the front lens. Preserve physical width.
            let clearance = leaveCameraClear && !sideways ? min(12*unit, max(0, w/2 - 20*unit)) : 0
            let center = w/2 + (fromRight ? clearance : -clearance) + shift * unit
            let half = opening * unit/2
            let tip = max(12*unit, min(h*0.46, h-35*unit))
            let finger = CGRect(x: center-half-3*unit, y: -18*unit, width: 2*half+6*unit, height: tip+18*unit)
            let nail = CGRect(x: center-half, y: tip-15*unit, width: 2*half, height: 12*unit)
            ctx.fill(Path(roundedRect: finger, cornerRadius: finger.width*0.48), with: .color(.white.opacity(0.065)))
            ctx.fill(Path(roundedRect: nail, cornerRadius: min(half,4*unit)), with: .color(.white.opacity(0.12)))
            for i in -25...25 {
                let x = w/2 + Double(i)*unit
                let long = i%5 == 0
                ctx.fill(Path(CGRect(x: x-0.35, y: h-(long ? 16 : 8), width: 0.7, height: long ? 16 : 8)),
                         with: .color(.white.opacity(long ? 0.42 : 0.2)))
            }
            for x in [center-half, center+half] {
                let line = CGRect(x: x-0.5, y: 0, width: 1, height: h)
                ctx.fill(Path(line), with: .color(.nailMint))
                ctx.fill(Path(ellipseIn: CGRect(x: x-3, y: h-27, width: 6, height: 6)), with: .color(.nailMint))
            }
        }.background(Color(red: 0.043, green: 0.051, blue: 0.071))
        .allowsHitTesting(false).accessibilityHidden(true)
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
    let record: (Double?, Double, Bool, Double, EyeReading) -> Void
    @StateObject private var eyes = EyeParallaxService()
    @AppStorage("screen.useEyes") private var useEyes = false
    private var trackEyes: Bool { useEyes && !mode.trial }
    @Environment(\.scenePhase) private var phase
    @AppStorage("screen.bright") private var bright = true
    @State private var opening = 11.0
    @State private var shift = 0.0
    @State private var sideways = false
    @State private var started = ProcessInfo.processInfo.systemUptime
    @State private var showHelp = false
    private var target: Int { mode.targets[slot] }
    private var title: String {
        let base = NailTarget.all[target].title
        return mode.trial ? "\(base) · Lần \(slot%3+1)/3" : "\(base) · \(slot+1)/\(mode.targets.count)"
    }

    var body: some View {
        GeometryReader { proxy in
            let height = max(39*unit, min(proxy.size.height*0.55, proxy.size.height-(trackEyes ? 355 : 326)))
            VStack(spacing: 0) {
                Caliper(unit: unit, opening: opening, shift: shift, leaveCameraClear: trackEyes, sideways: sideways, fromRight: target >= 5)
                    .frame(height: height)
                ScrollView {
                    VStack(spacing: 10) {
                        HStack {
                            Button(action: back ?? cancel) {
                                Image(systemName: back == nil ? "xmark" : "chevron.left").frame(width: 44,height: 44)
                            }.accessibilityLabel(back == nil ? "Đóng" : "Quay lại")
                            Spacer(minLength: 0)
                            Text(title).font(.headline).multilineTextAlignment(.center)
                            Spacer(minLength: 0)
                            Menu {
                                Button("Cách đặt ngón") { showHelp = true }
                                if target%5 == 0 {
                                    Button(sideways ? "Đặt dọc" : "Đặt ngang") { sideways.toggle(); shift = 0 }
                                }
                                if !mode.trial { Toggle("Camera trước • Khoảng cách mắt", isOn: $useEyes) }
                                Toggle("Tăng sáng", isOn: $bright)
                                Button("Không thấy mép • Bỏ qua") { confirm(nil) }
                                Button("Thoát lượt đo", role: .destructive, action: cancel)
                            } label: {
                                Image(systemName: "ellipsis.circle").frame(width: 44,height: 44)
                            }.accessibilityLabel("Tùy chọn đo")
                        }
                        if service.tilted {
                            Label("Đặt máy nằm phẳng", systemImage: "exclamationmark.triangle")
                                .foregroundStyle(.yellow).font(.subheadline)
                        } else if service.motionUnavailable {
                            Text("Đặt máy phẳng • Chưa có cảm biến nghiêng").font(.footnote).foregroundStyle(.secondary)
                        }
                        if trackEyes {
                            eyeStatus
                        }
                        if mode.trial {
                            Text("Nhấc và đặt lại ngón").font(.title3.bold())
                        } else {
                            Text("\(decimalMM(opening)) mm").font(.system(.largeTitle,design: .rounded).bold())
                                .monospacedDigit().accessibilityLabel("Độ mở \(decimalMM(opening)) mi li mét")
                        }
                        HStack(spacing: 14) {
                            control("minus", "Thu 0,2 mm", disabled: opening <= 5) { nudge(-0.2) }
                            Slider(value: $opening, in: 5...22, step: 0.1)
                                .accessibilityLabel("Độ mở hai vạch")
                                .accessibilityValue(mode.trial ? "Ẩn số đo" : decimalMM(opening))
                            control("plus", "Mở 0,2 mm", disabled: opening >= 22) { nudge(0.2) }
                        }.sensoryFeedback(.selection, trigger: opening)
                        if mode != .trialA {
                            HStack(spacing: 16) {
                                control(sideways ? "arrow.up" : "arrow.left", sideways ? "Dịch lên" : "Dịch trái", disabled: sideways ? shift >= 8 : shift <= -8) { shift += sideways ? 0.5 : -0.5 }
                                Button("Đặt lại tâm") { shift = 0 }.frame(minHeight: 44)
                                    .font(.subheadline).foregroundStyle(.secondary)
                                control(sideways ? "arrow.down" : "arrow.right", sideways ? "Dịch xuống" : "Dịch phải", disabled: sideways ? shift <= -8 : shift >= 8) { shift += sideways ? -0.5 : 0.5 }
                            }.sensoryFeedback(.selection, trigger: shift)
                        }
                        Button(previous != nil ? "Xác nhận" : (slot+1 == mode.targets.count ? "Hoàn tất" : "Tiếp tục")) { confirm(opening) }
                            .buttonStyle(MintButton()).accessibilityIdentifier("confirmWidth")
                        Text(mode.trial ? mode.title : "Căn theo hai mép móng, tránh mép da.")
                            .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    }.padding(.horizontal, 20).padding(.vertical, 10)
                }.scrollBounceBehavior(.basedOnSize)
            }
        }
        .background(Color.nailInk.ignoresSafeArea())
        .onChange(of: slot, initial: true) { _,_ in
            opening = mode.trial ? Double(Int.random(in: 80...160))/10 : previous?.screen ?? initial
            shift = previous?.shift ?? 0
            sideways = previous?.sideways ?? false
            started = ProcessInfo.processInfo.systemUptime
            updateScreen()
        }
        .onDisappear { service.stop(); eyes.stop() }
        .onChange(of: useEyes) { _,_ in updateScreen() }
        .onChange(of: phase) { _,_ in updateScreen() }
        .onChange(of: bright) { _,_ in updateScreen() }
        .alert("Đặt ngón tay", isPresented: $showHelp) {
            Button("Đã hiểu") {}
        } message: {
            Text("Đưa ngón từ cạnh trên vào vùng tối, đệm ngón chạm nhẹ mặt kính. Nhìn thẳng từ trên xuống. Căn vạch tại phần rộng nhất của móng. Khi có hai mũi tên, dùng chúng để dịch cả cặp vạch. Với ngón cái đặt ngang, đưa ngón từ cạnh cùng bên tay đo. Nếu bị che, chọn Bỏ qua.")
        }
    }

    private func control(_ symbol: String, _ label: String, disabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.headline).frame(width: 46, height: 46)
                .background(.white.opacity(0.09), in: Circle())
        }.accessibilityLabel(label).accessibilityIdentifier(symbol == "plus" ? "addWidth" : (symbol == "arrow.left" ? "shiftLeft" : symbol)).disabled(disabled)
    }

    private func nudge(_ delta: Double) {
        opening = min(22,max(5,((opening+delta)*10).rounded()/10))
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
        record(value.map { ($0*10).rounded()/10 }, shift, sideways, ProcessInfo.processInfo.systemUptime-started,
               eyes.reading(defaultMM: engine.eyeMM))
    }
    private func updateScreen() {
        if trackEyes && phase == .active { eyes.start(ipd: engine.assumedIPD) } else { eyes.stop() }
        if phase == .active { service.start(bright: bright) } else { service.stop() }
    }
}
