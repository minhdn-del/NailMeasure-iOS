import CoreGraphics
import CoreImage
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
    // Apply a bounded contrast blend only for the segmentation pass. Both
    // the original photo and all coordinates stay unchanged.
    private static let toneContext = CIContext()
    func balanced(_ image: CGImage) -> CGImage? {
        let samples = stride(from:0,to:luma.count,by:max(1,luma.count/1500)).map { Int(luma[$0]) }.sorted()
        guard samples.count > 12 else { return nil }
        let median = samples[samples.count/2]
        let span = samples[samples.count*9/10] - samples[samples.count/10]
        let amount = span < 85 ? 0.62 : 0.30
        let brightness = min(0.11,max(-0.08,(132-Double(median))/670))
        let raw = CIImage(cgImage:image)
        let corrected = raw.applyingFilter("CIHighlightShadowAdjust",parameters:[
            "inputHighlightAmount":0.72, "inputShadowAmount":0.24
        ]).applyingFilter("CIColorControls",parameters:[
            "inputContrast":1.12, "inputBrightness":brightness, "inputSaturation":1.02
        ])
        let blend = raw.applyingFilter("CIDissolveTransition",parameters:[
            kCIInputTargetImageKey:corrected,kCIInputTimeKey:amount
        ])
        return Self.toneContext.createCGImage(blend,from:raw.extent)
    }

    var arch: ArchContour? {
        ArchContour.find(w:w,h:h) { x,y in Int(luma[y*w+x]) }
    }

    var exposureIssue: ScanHint? {
        let stride = max(1,min(w,h)/50)
        var values = [UInt8]()
        for y in Swift.stride(from:h/3,to:2*h/3,by:stride) {
            for x in Swift.stride(from:w/3,to:2*w/3,by:stride) { values.append(luma[y*w+x]) }
        }
        guard !values.isEmpty else { return nil }
        values.sort()
        if values[values.count/2] < 35 { return .light }
        if values[values.count*9/10] > 250 { return .glare }
        return nil
    }

    // Evaluate the actual nail and the four local borders. The desk/background
    // should not decide whether the nail itself is dark, washed out or blurred.
    func scanIssue(_ marks: Marks) -> ScanHint? {
        let a = marks.right-marks.left, b = marks.base-marks.tip
        let center = (marks.center + (marks.tip+marks.base)*0.5)*0.5
        let shortest = min(a.length,b.length) * Double(min(w,h))
        guard shortest >= 32 else { return .closer }
        var brightness = [Double]()
        for i in -5...5 {
            for j in -5...5 where i*i+j*j <= 25 {
                let p = center + a*(0.08*Double(i)) + b*(0.08*Double(j))
                brightness.append(sample(Point(p.x*Double(w),p.y*Double(h))))
            }
        }
        brightness.sort()
        guard brightness[brightness.count/2] >= 42 else { return .light }
        guard brightness[brightness.count*9/10] < 249 else { return .glare }
        let points = marks.points
        var sharp = 0
        for i in points.indices {
            let p = points[i] * Double(w)
            let delta = p - points[i ^ 1]*Double(w)
            let unit = delta*(1/max(1,delta.length))
            let cross = Point(unit.y,-unit.x)
            var gradients = [Double]()
            for j in -3...3 {
                let q = p+cross*Double(j)
                gradients.append(abs(sample(q-unit*2)-sample(q+unit*2)))
            }
            if gradients.sorted()[3] >= 5 { sharp += 1 }
        }
        return sharp >= 3 ? nil : .focus
    }

    func nailEdges(_ m: Marks) -> Marks {
        let first = adjust(m)
        guard w == h else { return first }
        return NailSidewalls.refine(first,pixels:w) { point in sample(point*Double(w)) }
    }

    func adjust(_ m: Marks) -> Marks {
        Marks(left:snap(m.left,opposing:m.right), right:snap(m.right,opposing:m.left),
              tip:snap(m.tip,opposing:m.base), base:snap(m.base,opposing:m.tip))
    }
}
