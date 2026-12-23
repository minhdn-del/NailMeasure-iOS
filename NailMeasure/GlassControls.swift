import SwiftUI
import UIKit

// SwiftUI's DragGesture does not expose UITouch.majorRadius.
private struct ContactSurface: UIViewRepresentable {
    let unit: Double
    let update: (CGPoint?, Double?) -> Void

    final class Sensor: UIView {
        var unit = 0.0
        var update: ((CGPoint?, Double?) -> Void)?
        private func sample(_ touches: Set<UITouch>) {
            guard let touch = touches.first, touch.type == .direct else { return }
            var radius = TouchFit.radius(points: touch.majorRadius, tolerance: touch.majorRadiusTolerance, unit: unit)
            #if targetEnvironment(simulator)
            if ProcessInfo.processInfo.arguments.contains("--contact-fixture") { radius = 4.5 }
            #endif
            update?(touch.location(in: self), radius)
        }
        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { sample(touches) }
        override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) { sample(touches) }
        override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { update?(nil, nil) }
        override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { update?(nil, nil) }
    }
    func makeUIView(context: Context) -> Sensor { Sensor() }
    func updateUIView(_ view: Sensor, context: Context) {
        view.unit = unit
        view.update = update
    }
}

/// The fingertip stays on the glass. The other hand operates the two large pads.
struct GlassControls: View {
    let guide: Placement
    @Binding var opening: Double
    @Binding var shift: Double
    @Binding var fixed: Bool
    @Binding var activeEdge: Int?
    @Environment(\.accessibilityReduceMotion) private var reduced
    @AppStorage("studio.haptics") private var haptics = true
    let onLock: (Double, Double?) -> Void
    let status: String?
    let predicted: Bool
    let explain: () -> Void
    @Environment(\.scenePhase) private var phase
    @State private var anchor: CGPoint?
    @State private var radii: [Double] = []
    @State private var progress = 0.0
    @State private var centered = false

    private var sideways: Bool { guide.entry != .bottom }
    private var candidate: CGPoint? { fixed || phase != .active ? nil : anchor }

    private func track(_ point: CGPoint?, radius: Double?) {
        guard !fixed, phase == .active, let point, guide.suggestedShift(at: point) != nil else {
            anchor = nil
            radii = []
            return
        }
        if let last = anchor, hypot(point.x - last.x, point.y - last.y) < guide.unit * 0.9 {
            if radii.count >= 16 { radii.removeFirst() }
        } else {
            anchor = point
            radii = []
        }
        if let radius { radii.append(radius) } else { radii = [] }
    }

    var body: some View {
        ZStack {
            ContactSurface(unit: guide.unit, update: track)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityHidden(true)
            if let p = candidate {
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
                EdgePad(edge: edge, sideways: sideways, opening: $opening, shift: $shift,
                        fixed: $fixed, activeEdge: $activeEdge)
                    .position(padPosition(edge))
            }
            if let status {
                Button(action: explain) {
                    HStack(spacing: 4) {
                        Image(systemName: "sparkles")
                            .symbolEffect(.bounce, value: predicted && !reduced)
                        Text(status).monospacedDigit()
                    }
                    .font(.caption.weight(.bold)).lineLimit(1).minimumScaleFactor(0.7)
                    .foregroundStyle(predicted ? Color.nailInk : .white)
                    .padding(.horizontal, 8).frame(height: 36)
                    .background {
                        Capsule().fill(.linearGradient(colors: predicted ? [.nailMint, .cyan] :
                            [Color(red: 0.18, green: 0.15, blue: 0.34), Color(red: 0.1, green: 0.19, blue: 0.26)],
                            startPoint: .leading, endPoint: .trailing))
                            .overlay(Capsule().stroke(.white.opacity(0.24)))
                            .shadow(color: predicted ? .nailMint.opacity(0.24) : .clear, radius: 12)
                    }
                    .frame(width: sideways ? 116 : min(128, guide.breadth - 192), height: 46)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(status)
                .accessibilityIdentifier("touchFitStatus")
                .accessibilityHint("Tìm hiểu cách AI gợi ý độ mở")
                .position(x: sideways ? padPosition(0).x : guide.breadth/2,
                          y: sideways ? guide.breadth/2 : padPosition(0).y)
            }
        }
        .task(id: candidate) {
            progress = 0
            guard let p = candidate, let mm = guide.suggestedShift(at: p) else { return }
            if !reduced { withAnimation(.linear(duration: 0.38)) { progress = 1 } }
            do { try await Task.sleep(for: .milliseconds(380)) } catch { return }
            guard !Task.isCancelled, !fixed, phase == .active, anchor == p else { return }
            onLock(mm, TouchFit.stableRadius(radii))
            anchor = nil
            radii = []
            centered.toggle()
        }
        .onChange(of: phase) { _, _ in anchor = nil; radii = [] }
        .onChange(of: fixed) { _, _ in anchor = nil; radii = [] }
        .sensoryFeedback(.alignment, trigger: centered) { _, _ in haptics }
    }

    private func padPosition(_ edge: Int) -> CGPoint {
        let across = edge == 0 ? 52.0 : guide.breadth - 52
        let along = max(48, min(guide.tip * 0.44, 108))
        switch guide.entry {
        case .bottom: return CGPoint(x: across, y: along)
        case .left: return CGPoint(x: guide.depth - along, y: across)
        case .right: return CGPoint(x: along, y: across)
        }
    }
}

private struct EdgePad: View {
    let edge: Int
    let sideways: Bool
    @Binding var opening: Double
    @Binding var shift: Double
    @Binding var fixed: Bool
    @Binding var activeEdge: Int?
    @State private var origin: EdgeFit?
    @GestureState private var dragging = false
    @Environment(\.accessibilityReduceMotion) private var reduced
    private var selected: Bool { activeEdge == edge }
    private var title: String {
        if sideways { return edge == 0 ? "Mép trên" : "Mép dưới" }
        return edge == 0 ? "Mép trái" : "Mép phải"
    }

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: sideways ? "arrow.up.and.down" : "arrow.left.and.right")
                .font(.headline)
            Text(title).font(.caption.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.65)
        }
        .foregroundStyle(selected ? Color.nailInk : Color.nailMint)
        .frame(width: 82, height: 62)
        .background(selected ? Color.nailMint : Color.nailMint.opacity(0.09), in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.nailMint.opacity(0.32)))
        .scaleEffect(selected && !reduced ? 1.05 : 1)
        .animation(reduced ? nil : .spring(response: 0.22, dampingFraction: 0.86), value: selected)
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
        .accessibilityValue("Độ mở \(decimalMM(opening)) mi li mét")
        .accessibilityAdjustableAction { direction in
            let step = direction == .increment ? 0.1 : -0.1
            move(from: EdgeFit(width: opening, shift: shift), by: edge == 0 ? -step : step)
        }
    }

    private func move(from start: EdgeFit?, by travel: Double) {
        guard let start else { return }
        let result = start.moving(first: edge == 0, sideways: sideways, travelMM: travel)
        fixed = true
        opening = result.width
        shift = result.shift
    }
}
