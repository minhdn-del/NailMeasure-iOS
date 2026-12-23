import SwiftUI

/// The fingertip stays on the glass. The other hand operates the two large pads.
struct GlassControls: View {
    let guide: Placement
    @Binding var opening: Double
    @Binding var shift: Double
    @Binding var fixed: Bool
    @Binding var activeEdge: Int?
    @Environment(\.accessibilityReduceMotion) private var reduced
    @GestureState private var anchor: CGPoint?
    @State private var progress = 0.0
    @State private var centered = false

    private var sideways: Bool { guide.entry != .bottom }
    private var candidate: CGPoint? { fixed ? nil : anchor }

    var body: some View {
        ZStack {
            Color.clear.contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 0).updating($anchor) { drag, point, _ in
                    let p = drag.location
                    guard guide.suggestedShift(at: p) != nil else { point = nil; return }
                    if let last = point, hypot(p.x - last.x, p.y - last.y) < guide.unit * 0.9 { return }
                    point = p
                })
                .accessibilityHidden(true)
            if let p = candidate {
                Circle().stroke(.white.opacity(0.2), lineWidth: 3)
                    .overlay {
                        Circle().trim(from: 0, to: reduced ? 1 : progress)
                            .stroke(Color.nailMint, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                    }
                    .frame(width: 112, height: 112).position(p)
                    .allowsHitTesting(false).accessibilityHidden(true)
            }
            ForEach(0..<2, id: \.self) { edge in
                EdgePad(edge: edge, sideways: sideways, opening: $opening, shift: $shift,
                        fixed: $fixed, activeEdge: $activeEdge)
                    .position(padPosition(edge))
            }
        }
        .task(id: candidate) {
            progress = 0
            guard let p = candidate, let mm = guide.suggestedShift(at: p) else { return }
            if !reduced { withAnimation(.linear(duration: 0.38)) { progress = 1 } }
            do { try await Task.sleep(for: .milliseconds(380)) } catch { return }
            guard !Task.isCancelled, !fixed, anchor == p else { return }
            shift = mm
            fixed = true
            centered.toggle()
        }
        .sensoryFeedback(.alignment, trigger: centered)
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
