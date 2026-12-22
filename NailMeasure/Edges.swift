import CoreGraphics
import Foundation

// Only nudge existing estimates. Require a coherent contrast transition along
// several adjacent scan lines; avoid selecting a distant finger silhouette.
struct Edges {
    let w, h: Int
    var luma: [UInt8]
    init?(_ image: CGImage) {
        let width = min(1536,image.width), height = width*image.height/image.width
        w = width
        h = height
        var bitmap = [UInt8](repeating: 0, count: width*height)
        let ok = bitmap.withUnsafeMutableBytes { raw -> Bool in
            guard let ctx = CGContext(data: raw.baseAddress, width: width, height: height, bitsPerComponent: 8,
                                      bytesPerRow: width, space: CGColorSpaceCreateDeviceGray(),
                                      bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            ctx.interpolationQuality = .high
            ctx.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard ok else { return nil }
        luma = bitmap
    }
    private func sample(_ p: Point) -> Double {
        let x = min(w-1,max(0,Int(p.x))), y = min(h-1,max(0,Int(p.y)))
        return Double(luma[y*w+x])
    }
    private func snap(_ start: Point, opposing: Point) -> Point {
        let s = Point(start.x * Double(w), start.y * Double(h))
        let diff = Point((start.x-opposing.x)*Double(w), (start.y-opposing.y)*Double(h))
        guard diff.length > 16 else { return start }
        let dir = diff * (1/diff.length)
        let along = Point(dir.y,-dir.x)
        let limit = max(2,min(20,Int(diff.length*0.16)))
        var best = 6.0
        var winner = s
        for offset in -limit...limit {
            let q = s + dir*Double(offset)
            var slopes = [Double]()
            for row in -4...4 {
                let p = q + along*(Double(row)*max(1,diff.length*0.022))
                let inner = sample(p-dir*1.5) + sample(p-dir*3)
                let outer = sample(p+dir*1.5) + sample(p+dir*3)
                slopes.append((inner-outer)*0.5)
            }
            let strength = abs(slopes.sorted()[4])
            let score = strength * (1-0.38*Double(abs(offset))/Double(limit))
            if score > best { best = score; winner = q }
        }
        let result = Point(winner.x/Double(w),winner.y/Double(h))
        return result.inside ? result : start
    }
    func adjust(_ m: Marks) -> Marks {
        Marks(left:snap(m.left,opposing:m.right), right:snap(m.right,opposing:m.left),
              tip:snap(m.tip,opposing:m.base), base:snap(m.base,opposing:m.tip))
    }
}
