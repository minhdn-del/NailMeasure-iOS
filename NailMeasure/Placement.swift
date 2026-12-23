import Foundation

// Coordinates in the local measuring area. Only the guide changes direction.
struct Placement {
    enum Entry { case bottom, left, right }
    let entry: Entry
    let breadth, depth, unit, center, half, tip: Double

    init(size: CGSize, unit: Double, widthMM: Double, shiftMM: Double, target: Int, sideways: Bool) {
        entry = sideways && target % 5 == 0 ? (target == 0 ? .left : .right) : .bottom
        breadth = entry == .bottom ? size.width : size.height
        depth = entry == .bottom ? size.height : size.width
        self.unit = unit
        // Existing saved shifts are positive to the right in portrait and up for a thumb.
        center = breadth / 2 + (entry == .bottom ? shiftMM : -shiftMM) * unit
        half = widthMM * unit / 2
        // Reserve room for a fingertip on compact screens, without ever scaling the ruler.
        tip = max(0, min(depth - 18 * unit, max(35 * unit, depth - 30 * unit)))
    }

    // The contact pad suggests a centre only. Never infer nail width from skin contact.
    func suggestedShift(at point: CGPoint) -> Double? {
        let across = entry == .bottom ? point.x : point.y
        let along = entry == .bottom ? point.y : (entry == .left ? depth - point.x : point.x)
        let mm = (across - breadth / 2) / unit
        guard along >= tip - 3 * unit, along <= depth, abs(mm) <= 8 else { return nil }
        return (mm * (entry == .bottom ? 10 : -10)).rounded() / 10
    }

    // Centre of the visible pad for one edge.
    func pad(first: Bool) -> CGPoint { point(across: first ? 52 : breadth - 52, along: padAlong) }

    // The whole half of the free glass beyond the fingertip pulls that edge, so the other hand
    // never has to aim. It ends well before the area where a resting fingertip is accepted.
    func pull(first: Bool) -> CGRect {
        let near = 24.0, far = max(padAlong + 34, tip - 12 * unit)
        let a = point(across: first ? 0 : breadth / 2, along: near)
        let b = point(across: first ? breadth / 2 : breadth, along: far)
        return CGRect(x: min(a.x, b.x), y: min(a.y, b.y), width: abs(a.x - b.x), height: abs(a.y - b.y))
    }

    private var padAlong: Double { max(56, min(tip * 0.44, 108)) }
    private func point(across: Double, along: Double) -> CGPoint {
        switch entry {
        case .bottom: return CGPoint(x: across, y: along)
        case .left: return CGPoint(x: depth - along, y: across)
        case .right: return CGPoint(x: along, y: across)
        }
    }
}

struct EdgeFit: Equatable {
    let width, shift: Double

    // Positive travel is right/down. Keep the other edge fixed even at a limit.
    func moving(first: Bool, sideways: Bool, travelMM: Double) -> EdgeFit {
        let direction = first ? -1.0 : 1.0
        let axis = sideways ? -1.0 : 1.0
        let wanted = (travelMM * 10).rounded() / 10
        let travel = min(16 - 2 * shift * axis, max(-16 - 2 * shift * axis, wanted))
        let next = min(22, max(5, ((width + travel * direction) * 10).rounded() / 10))
        let midpoint = shift + (next - width) * direction * axis / 2
        return EdgeFit(width: next, shift: (midpoint * 20).rounded() / 20)
    }
}
