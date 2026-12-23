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
}
