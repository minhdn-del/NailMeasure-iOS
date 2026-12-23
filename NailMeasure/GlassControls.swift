import SwiftUI
import UIKit

// SwiftUI gestures cannot tell the resting fingertip from the hand that adjusts the caliper.
private struct ContactSurface: UIViewRepresentable {
    let update: (CGPoint?) -> Void

    final class Sensor: UIView {
        var update: ((CGPoint?) -> Void)?
        // Only the first finger to land is the one being measured.
        private weak var finger: UITouch?

        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
            // A finished touch whose end never arrived must not block the next finger.
            if let finger, finger.phase == .ended || finger.phase == .cancelled { self.finger = nil }
            guard finger == nil, let touch = touches.first(where: { $0.type == .direct }) else { return }
            finger = touch
            update?(touch.location(in: self))
        }
        override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
            guard let finger, touches.contains(finger) else { return }
            update?(finger.location(in: self))
        }
        override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { finish(touches) }
        override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { finish(touches) }

        private func finish(_ touches: Set<UITouch>) {
            guard let finger, touches.contains(finger) else { return }
            self.finger = nil
            update?(nil)
        }
    }
    func makeUIView(context: Context) -> Sensor { Sensor() }
    func updateUIView(_ view: Sensor, context: Context) { view.update = update }
}

/// The fingertip stays on the glass. The other hand pulls either edge from anywhere on its half
/// of the free glass. The two pads show where.
struct GlassControls: View {
    let guide: Placement
    @Binding var opening: Double
    @Binding var shift: Double
    @Binding var activeEdge: Int?
    // Whether the caliper already follows a fingertip.
    let placed: Bool
    // The person aligns by eye alone, without the figure.
    let blind: Bool
    let place: (Double) -> Void
    let slide: (Double) -> Void
    let lift: () -> Void
    let edited: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduced
    @Environment(\.scenePhase) private var phase
    @AppStorage("studio.haptics") private var haptics = true
    @State private var spot: CGPoint?
    @State private var held = false
    @State private var progress = 0.0
    @State private var caught = 0

    private var sideways: Bool { guide.entry != .bottom }
    private var nail: CGPoint {
        let along = guide.tip + 8.5 * guide.unit
        switch guide.entry {
        case .bottom: return CGPoint(x: guide.center, y: along)
        case .left: return CGPoint(x: guide.depth - along, y: guide.center)
        case .right: return CGPoint(x: along, y: guide.center)
        }
    }

    private func track(_ point: CGPoint?) {
        guard phase == .active, let point, let mm = guide.suggestedShift(at: point) else {
            if held { lift() }
            held = false
            spot = nil
            return
        }
        if held {
            slide(mm)
        } else if spot.map({ hypot(point.x - $0.x, point.y - $0.y) >= guide.unit * 0.9 }) ?? true {
            spot = point
        }
    }

    var body: some View {
        ZStack {
            ContactSurface(update: track)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityHidden(true)
            if !placed && spot == nil && !reduced {
                // Invites the fingertip until the first contact.
                Circle().stroke(Color.nailMint.opacity(0.55), lineWidth: 1.5)
                    .frame(width: 15 * guide.unit, height: 15 * guide.unit)
                    .phaseAnimator([false, true]) { ring, wide in
                        ring.scaleEffect(wide ? 1.5 : 0.92).opacity(wide ? 0 : 0.9)
                    } animation: { wide in wide ? Animation.easeOut(duration: 1.25) : Animation.linear(duration: 0.01) }
                    .position(nail)
                    .allowsHitTesting(false).accessibilityHidden(true)
            }
            if let p = spot {
                Circle().stroke(.white.opacity(0.2), lineWidth: 3)
                    .overlay {
                        Circle().trim(from: 0, to: reduced ? 1 : progress)
                            .stroke(AngularGradient(colors: [.nailMint, .cyan, .white, .nailMint], center: .center),
                                    style: StrokeStyle(lineWidth: 4, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                            .shadow(color: .nailMint.opacity(0.7), radius: 6)
                    }
                    .frame(width: 112, height: 112).position(p)
                    .allowsHitTesting(false).accessibilityHidden(true)
            }
            ForEach(0..<2, id: \.self) { edge in
                let zone = guide.pull(first: edge == 0), pad = guide.pad(first: edge == 0)
                EdgePad(edge: edge, sideways: sideways, pad: CGPoint(x: pad.x - zone.minX, y: pad.y - zone.minY),
                        opening: $opening, shift: $shift, activeEdge: $activeEdge, blind: blind, edited: edited)
                    .frame(width: zone.width, height: zone.height)
                    .position(x: zone.midX, y: zone.midY)
            }
        }
        .task(id: spot) {
            progress = 0
            guard let p = spot, let mm = guide.suggestedShift(at: p) else { return }
            if !reduced { withAnimation(.linear(duration: 0.3)) { progress = 1 } }
            do { try await Task.sleep(for: .milliseconds(300)) } catch { return }
            guard !Task.isCancelled, phase == .active, spot == p else { return }
            held = true
            place(mm)
            caught += 1
            spot = nil
        }
        .onChange(of: phase) { _, _ in
            if held { lift() }
            held = false
            spot = nil
        }
        .sensoryFeedback(.alignment, trigger: caught) { _, _ in haptics }
    }
}

private struct EdgePad: View {
    let edge: Int
    let sideways: Bool
    // Where the visible pad sits inside the area that responds.
    let pad: CGPoint
    @Binding var opening: Double
    @Binding var shift: Double
    @Binding var activeEdge: Int?
    let blind: Bool
    let edited: () -> Void
    @State private var origin: EdgeFit?
    @GestureState private var dragging = false
    @Environment(\.accessibilityReduceMotion) private var reduced
    private var selected: Bool { activeEdge == edge }
    private var title: String {
        if sideways { return edge == 0 ? "Mép trên" : "Mép dưới" }
        return edge == 0 ? "Mép trái" : "Mép phải"
    }

    var body: some View {
        ZStack {
            Color.clear
            handle.position(pad)
        }
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 1, coordinateSpace: .global)
            .updating($dragging) { _, state, _ in state = true }
            .onChanged { drag in
                guard activeEdge == nil || selected else { return }
                if origin == nil {
                    origin = EdgeFit(width: opening, shift: shift)
                    activeEdge = edge
                }
                // Six points of travel per 0.1 mm step, independent of display zoom.
                let distance = sideways ? drag.translation.height : drag.translation.width
                move(from: origin, by: distance / 60)
            })
        .onChange(of: dragging) { _, down in
            if !down {
                origin = nil
                if selected { activeEdge = nil }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityIdentifier(edge == 0 ? "edgeFirst" : "edgeLast")
        .accessibilityValue(blind ? "Ẩn số đo" : "Độ mở \(decimalMM(opening)) mi li mét")
        .accessibilityAdjustableAction { direction in
            let step = direction == .increment ? 0.1 : -0.1
            move(from: EdgeFit(width: opening, shift: shift), by: edge == 0 ? -step : step)
        }
    }

    private var handle: some View {
        VStack(spacing: 4) {
            Image(systemName: sideways ? "arrow.up.and.down" : "arrow.left.and.right")
                .font(.headline)
                .symbolEffect(.bounce, value: selected && !reduced)
            Text(title).font(.caption.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.65)
        }
        .foregroundStyle(selected ? Color.nailInk : Color.nailMint)
        .frame(width: 86, height: 64)
        .background {
            if selected { RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color.nailMint) }
        }
        .studioGlass(in: RoundedRectangle(cornerRadius: 22, style: .continuous), interactive: true,
                     fallback: Color.nailMint.opacity(0.09))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Color.nailMint.opacity(0.32)))
        .shadow(color: Color.nailMint.opacity(selected ? 0.35 : 0), radius: 12)
        .scaleEffect(selected && !reduced ? 1.06 : 1)
        .animation(reduced ? nil : .spring(response: 0.22, dampingFraction: 0.86), value: selected)
    }

    private func move(from start: EdgeFit?, by travel: Double) {
        guard let start else { return }
        let result = start.moving(first: edge == 0, sideways: sideways, travelMM: travel)
        guard result.width != opening || result.shift != shift else { return }
        opening = result.width
        shift = result.shift
        edited()
    }
}
