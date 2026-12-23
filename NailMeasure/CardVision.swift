import UIKit
import Vision
import CoreImage

enum CardVision {
    static func rectangles(_ handler: VNImageRequestHandler) -> [[Point]] {
        let request = VNDetectRectanglesRequest()
        request.minimumAspectRatio = 0.46
        request.maximumAspectRatio = 0.79
        request.minimumSize = 0.10
        request.maximumObservations = 8
        request.minimumConfidence = 0.6
        request.quadratureTolerance = 18
        try? handler.perform([request])
        return (request.results ?? []).map { r in
            [r.topLeft,r.topRight,r.bottomRight,r.bottomLeft].map { Point($0.x,1-$0.y) }
        }
    }

    static func pose(_ handler: VNImageRequestHandler) -> (axes:[FingerAxis], multiple:Bool) {
        let request = VNDetectHumanHandPoseRequest()
        request.maximumHandCount = 2
        try? handler.perform([request])
        guard let hands = request.results, let hand = hands.first else { return ([],false) }
        guard hands.count == 1 else { return ([],true) }
        return (Detection.axes(hand,confidence:0.34),false)
    }

    static func still(_ image: CGImage, aspect: Double) -> CardPhoto {
        let handler = VNImageRequestHandler(cgImage:image,orientation:.up)
        let layout = CardLayout(left:true,aspect:aspect)
        let cards = rectangles(handler).filter {
            max($0[2].y,$0[3].y) < 0.72 && CardPlane($0,aspect:aspect) != nil
        }
        let corners = cards.min { layout.cost($0) < layout.cost($1) } ?? []
        let hands = pose(handler)
        let axes = hands.axes
        let edges = Edges(image)
        var found = hands.multiple ? [] : (try? Detection.regions(image,axes:axes,closeUp:false)) ?? []
        if let edges {
            for i in found.indices { found[i].marks = edges.adjust(found[i].marks) }
        }
        var verified = Set<Int>()
        let size = CGSize(width:image.width,height:image.height)
        let plane = CardPlane(corners,aspect:aspect)
        // The card sets the crop scale only. Always measure the final coordinates
        // against the corners that the user actually confirms in the next step.
        let fraction = corners.count == 4 ? (corners[1].x-corners[0].x)*0.48 : 0.32
        for finger in axes where finger.finger != 0 {
            guard let crop = NailCrop(axis:finger,image:size,span:size.width*fraction),
                  let patch = image.cropping(to:crop.rect) else { continue }
            let axis = FingerAxis(finger:finger.finger,tip:crop.local(finger.tip),joint:crop.local(finger.joint))
            let candidates = (try? Detection.regions(patch,axes:[axis],closeUp:true)) ?? []
            let relevant = candidates.filter { $0.finger == finger.finger }
            guard relevant.count == 1, let local = relevant.first else { continue }
            var detail = crop.restore(local)
            if let edges { detail.marks = edges.adjust(detail.marks) }
            let mark = detail.marks
            if let plane, plane.span([mark.left,mark.right]) == nil { continue }
            guard let edges, edges.scanIssue(mark) == nil else { continue }
            if CardRefinement.merge(detail,into:&found,aspect:aspect) {
                verified.insert(finger.finger)
            }
        }
        // A tight crop may hide the palm and prevent Vision from assigning
        // joints. Refine isolated contours without inventing finger identities.
        // These nails stay in the manual review queue.
        if let plane, let edges {
            let unknown = found.indices.filter { i in
                let p = found[i]
                return p.finger == nil && plane.span([p.marks.left,p.marks.right]) != nil
            }
            if unknown.count <= 4 {
                for i in unknown {
                    let m = found[i].marks
                    guard let crop = NailCrop(center:m.center,image:size,span:size.width*fraction),
                          let patch = image.cropping(to:crop.rect),
                          let masks = try? Detection.regions(patch,axes:[],closeUp:true) else { continue }
                    let near = masks.filter { ($0.marks.center-crop.local(m.center)).length < 0.10 }
                    guard near.count == 1, let region = near.first else { continue }
                    var detail = crop.restore(region)
                    detail.marks = edges.adjust(detail.marks)
                    let refined = detail.marks
                    if CardRefinement.matches(found[i],detail,aspect:aspect),
                       plane.span([refined.left,refined.right]) != nil, edges.scanIssue(refined) == nil {
                        found[i] = detail
                    }
                }
            }
        }
        var warnings = [Int:ScanHint]()
        if let edges {
            for nail in found {
                if let i = nail.finger, let issue = edges.scanIssue(nail.marks) { warnings[i] = issue }
            }
        }
        return CardPhoto(image:UIImage(cgImage:image),corners:corners,proposals:found,simulated:false,
                         verified:verified,warnings:warnings,multiple:hands.multiple)
    }

    // Evaluate small luminance samples only in the fingertip region.
    static func lighting(_ buffer: CVPixelBuffer) -> CardCue? {
        guard CVPixelBufferGetPlaneCount(buffer) == 2,
              CVPixelBufferLockBaseAddress(buffer,.readOnly) == kCVReturnSuccess else { return nil }
        defer { CVPixelBufferUnlockBaseAddress(buffer,.readOnly) }
        guard let base = CVPixelBufferGetBaseAddressOfPlane(buffer,0) else { return nil }
        let values = base.assumingMemoryBound(to:UInt8.self)
        let w = CVPixelBufferGetWidthOfPlane(buffer,0), h = CVPixelBufferGetHeightOfPlane(buffer,0)
        let stride = CVPixelBufferGetBytesPerRowOfPlane(buffer,0)
        var dark = 0, bright = 0
        for y in 0..<12 {
            let row = (h*(48+3*y)/100)*stride
            for x in 0..<20 {
                let value = values[row+w*(12+4*x)/100]
                if value < 38 { dark += 1 }
                if value > 247 { bright += 1 }
            }
        }
        if dark > 180 { return .light }
        if bright > 100 { return .glare }
        return nil
    }
}
