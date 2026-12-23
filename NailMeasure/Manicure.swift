import SwiftUI

extension Color {
    static let petal = Color(red: 1, green: 0.76, blue: 0.81)
    static let peach = Color(red: 1, green: 0.85, blue: 0.74)
}

struct StudioBackground: View {
    var body: some View {
        ZStack {
            Color.nailInk
            RadialGradient(colors: [Color(red: 0.24, green: 0.1, blue: 0.17), .clear],
                           center: .topTrailing, startRadius: 12, endRadius: 490)
        }.ignoresSafeArea()
    }
}

struct StudioButton: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduced
    @Environment(\.isEnabled) private var enabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.headline)
            .foregroundStyle(Color.nailInk)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(.linearGradient(colors: [.peach, .petal], startPoint: .leading, endPoint: .trailing), in: Capsule())
            .shadow(color: .petal.opacity(0.13), radius: 13, y: 5)
            .opacity(enabled ? (configuration.isPressed ? 0.83 : 1) : 0.42)
            .scaleEffect(reduced || !configuration.isPressed ? 1 : 0.975)
            .animation(reduced ? nil : .easeOut(duration: 0.14), value: configuration.isPressed)
    }
}

// The back of the hand as seen by its owner. Indexing always starts at the thumb.
struct Manicure: View {
    let hand: Int
    let fingers: [Int]
    var select: ((Int) -> Void)?
    @Environment(\.accessibilityReduceMotion) private var reduced
    private static let tips: [CGPoint] = [
        .init(x: 225, y: 161), .init(x: 166, y: 55), .init(x: 117, y: 32),
        .init(x: 68, y: 53), .init(x: 23, y: 94)
    ]

    var body: some View {
        GeometryReader { g in
            let scale = min(g.size.width / 256, g.size.height / 300)
            ZStack {
                Canvas { ctx, _ in
                    ctx.scaleBy(x: scale, y: scale)
                    drawHand(&ctx)
                    for i in 0..<5 { drawNail(&ctx, i, selected: fingers.contains(i)) }
                }
                .scaleEffect(x: hand == 0 ? 1 : -1, y: 1)
                .accessibilityHidden(true)
                ForEach(0..<5, id: \.self) { i in
                    let tip = Self.tips[i]
                    let x = (hand == 0 ? tip.x : 256 - tip.x) * scale
                    if fingers.contains(i) {
                        Image(systemName: "checkmark")
                            .font(.system(size: 16 * scale, weight: .black))
                            .foregroundStyle(Color.nailInk)
                            .position(x: x, y: tip.y * scale)
                            .transition(reduced ? .opacity : .scale(scale: 0.75).combined(with: .opacity))
                            .allowsHitTesting(false).accessibilityHidden(true)
                    }
                    if let select {
                        Button { select(i) } label: {
                            Color.clear.frame(width: max(44, 44 * scale), height: 84 * scale)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .position(x: x, y: (tip.y + 11) * scale)
                        .accessibilityLabel(NailTarget(hand: hand, finger: i).title)
                        .accessibilityIdentifier("nail\(hand * 5 + i)")
                        .accessibilityAddTraits(fingers.contains(i) ? .isSelected : [])
                    }
                }
            }
            .frame(width: 256 * scale, height: 300 * scale)
            .position(x: g.size.width / 2, y: g.size.height / 2)
            .animation(reduced ? nil : .spring(response: 0.22, dampingFraction: 0.82), value: fingers)
        }
    }

    private func drawHand(_ ctx: inout GraphicsContext) {
        var p = Path()
        func pt(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: x, y: y) }
        func c(_ a: Double, _ b: Double, _ d: Double, _ e: Double, _ x: Double, _ y: Double) {
            p.addCurve(to: pt(x,y), control1: pt(a,b), control2: pt(d,e))
        }
        p.move(to: pt(68,295))
        c(70,256, 42,252, 33,200)
        c(27,171, 11,122, 8,99)
        c(4,72, 31,68, 38,92)
        c(45,115, 48,135, 56,146)
        c(59,144, 50,84, 50,56)
        c(49,24, 81,23, 84,53)
        c(86,80, 91,130, 96,134)
        c(101,123, 98,60, 99,33)
        c(99,0, 135,0, 135,33)
        c(136,74, 134,127, 139,131)
        c(144,122, 146,82, 149,55)
        c(152,25, 186,26, 184,57)
        c(180,108, 170,174, 179,178)
        c(190,180, 195,150, 219,141)
        c(242,132, 254,151, 243,168)
        c(222,196, 218,223, 197,243)
        c(181,260, 169,268, 169,295)
        c(144,301, 100,301, 68,295)
        p.closeSubpath()
        let skin: [Color] = [Color(red: 0.94, green: 0.64, blue: 0.55),
            .peach, Color(red: 0.89, green: 0.56, blue: 0.49),
            Color(red: 0.52, green: 0.27, blue: 0.28)]
        ctx.fill(p, with: .linearGradient(Gradient(colors: skin), startPoint: pt(27,18), endPoint: pt(195,295)))
        ctx.stroke(p, with: .color(.peach.opacity(0.75)), lineWidth: 1.5)
        // Two fine champagne bands echo the manicure in the cover photograph.
        for y in [116.0, 123.0] {
            var band = Path()
            band.move(to: pt(55,y))
            band.addQuadCurve(to: pt(91,y-3), control: pt(75,y-7))
            ctx.stroke(band, with: .linearGradient(Gradient(colors: [.brown, .yellow, .white, .orange, .brown]),
                       startPoint: pt(55,y), endPoint: pt(91,y)), lineWidth: 3.4)
        }
    }

    private func drawNail(_ ctx: inout GraphicsContext, _ index: Int, selected: Bool) {
        let point = Self.tips[index]
        var local = ctx
        local.translateBy(x: point.x, y: point.y)
        local.rotate(by: .degrees([33.0, 5, 0, -5, -14][index]))
        let w = [26.0, 23, 24, 22, 19][index]
        let h = w * 1.38
        let rect = CGRect(x: -w/2, y: -h/2, width: w, height: h)
        let nail = Path(roundedRect: rect, cornerRadius: w * 0.48)
        if selected {
            local.fill(Path(ellipseIn: CGRect(x: -32,y: -32,width: 64,height: 64)),
                       with: .radialGradient(Gradient(colors: [.nailMint, .clear]), center: .zero, startRadius: 4, endRadius: 32))
            let ring = Path(roundedRect: rect.insetBy(dx: -4, dy: -4), cornerRadius: w * 0.7)
            local.stroke(ring, with: .color(.white), lineWidth: 2.5)
        }
        let colors: [Color] = selected ? [.white, .nailMint, .cyan] :
            [.peach, Color(red: 0.9, green: 0.48, blue: 0.56), Color(red: 0.53, green: 0.18, blue: 0.31)]
        local.fill(nail, with: .linearGradient(Gradient(colors: colors), startPoint: rect.origin,
                  endPoint: CGPoint(x: w/2,y: h/2)))
        local.stroke(nail, with: .color(.white.opacity(0.54)), lineWidth: 1.2)
        local.fill(Path(roundedRect: CGRect(x: -w*0.31,y: -h*0.26,width: 2.2,height: h*0.34), cornerRadius: 1.1),
                   with: .color(.white.opacity(0.8)))
    }
}

struct FingerPicker: View {
    @Binding var digit: NailTarget
    let confirm: () -> Void
    @AppStorage("studio.haptics") private var haptics = true
    private var hand: Binding<Int> {
        Binding(get: { digit.hand }, set: { digit = NailTarget(hand: $0, finger: digit.finger) })
    }
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Picker("Bàn tay", selection: hand) {
                    Text("Tay trái").tag(0)
                    Text("Tay phải").tag(1)
                }.pickerStyle(.segmented)
                Text("Úp tay như hình rồi chạm móng bạn muốn quét.")
                    .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                Manicure(hand: digit.hand, fingers: [digit.finger]) { select($0) }
                    .frame(maxWidth: 310).frame(height: 295)
                    .background(Circle().fill(.radialGradient(colors: [.petal.opacity(0.16),.clear],
                        center: .center, startRadius: 30, endRadius: 146)))
                Text(digit.title).font(.system(.title2, design: .serif, weight: .semibold))
                    .accessibilityIdentifier("selectedDigit")
                HStack(spacing: 5) {
                    ForEach(0..<5, id: \.self) { i in
                        let finger = digit.hand == 0 ? 4-i : i
                        Button { select(finger) } label: {
                            Text(fingerNames[finger]).font(.subheadline.weight(.medium))
                                .lineLimit(1).minimumScaleFactor(0.65)
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .foregroundStyle(finger == digit.finger ? Color.nailInk : Color.white)
                                .background(finger == digit.finger ? Color.nailMint : .white.opacity(0.09), in: Capsule())
                        }.buttonStyle(.plain).accessibilityIdentifier("name\(finger)")
                    }
                }
                Button(action: confirm) {
                    Label("Quét " + digit.title.lowercased(), systemImage: "viewfinder")
                }.buttonStyle(StudioButton()).accessibilityIdentifier("scanSelected")
            }.padding(20).frame(maxWidth: 480).frame(maxWidth: .infinity)
        }
        .background(StudioBackground())
        .sensoryFeedback(.selection, trigger: digit) { _, _ in haptics }
        .navigationTitle("Chọn móng").navigationBarTitleDisplayMode(.inline)
    }
    private func select(_ finger: Int) { digit = NailTarget(hand: digit.hand, finger: finger) }
}
