import AVFoundation
import CoreImage
import Vision
import ImageIO
import UIKit

extension Capture {
    // A shutter frame is useful only if depth exists on the detected nail.
    // With no outline yet, test a small center patch solely for eligibility.
    // Its size is never displayed, used as marks or persisted.
    var hasReviewDepth: Bool {
        if let proposal = proposals.first {
            do { _ = try grid.read(proposal.marks); return true }
            catch MeasurementError.coverage { return false }
            catch MeasurementError.range { return false }
            catch MeasurementError.uneven { return false }
            catch { /* Allow corrections if the center itself has usable depth. */ }
        }
        guard let cm = grid.centerCentimeters, NailScan.centimeters.contains(cm) else { return false }
        let probe = Marks(left:Point(0.48,0.5),right:Point(0.52,0.5),
                          tip:Point(0.5,0.485),base:Point(0.5,0.515))
        return (try? grid.read(probe)) != nil
    }
}

extension Detection {
    // Hand identity comes from the uncropped dorsal view. A close-up of one
    // fingernail alone is insufficient evidence for a hand or a particular digit.
    private static func side(_ observation: VNHumanHandPoseObservation) -> Int? {
        func point(_ joint: VNHumanHandPoseObservation.JointName) -> Point? {
            guard let p = try? observation.recognizedPoint(joint), p.confidence >= 0.35 else { return nil }
            return Point(p.x,1-p.y)
        }
        guard let index = point(.indexMCP), let little = point(.littleMCP) else { return nil }
        if let wrist = point(.wrist) {
            return NailTarget.handSide(index:index,little:little,wrist:wrist)
        }
        // With the fingertip centered the wrist can fall just outside the full
        // image. Proximal -> distal joint order still identifies the dorsal side.
        guard let p = point(.indexPIP), let q = point(.littlePIP) else { return nil }
        return NailTarget.handSide(index:p,little:q,wrist:(index+little)*0.5)
    }

    // Freeze a matching frame for review. Only this explicit shutter path
    // renders the whole upright frame; the metric grid remains uncropped.
    static func snapshot(_ full: CIImage, grid: DepthGrid, context: CIContext,
                         requested: NailTarget) -> Capture? {
        guard let image = context.createCGImage(full,from:full.extent) else { return nil }
        let window = region(full, grid:grid, requested:requested)
        let candidates = try? nails(full,context:context,window:window,axes:[])
        var proposals = [Proposal]()
        if let candidates, candidates.count == 1, let p = candidates.first {
            proposals.append(Proposal(marks:window.global(p.marks),outline:p.outline.map { window.global($0) },finger:nil))
        }
        return Capture(image:UIImage(cgImage:image),grid:grid,proposals:proposals,modelError:candidates == nil)
    }

    private static func region(_ full: CIImage, grid: DepthGrid, requested: NailTarget) -> NailWindow {
        NailWindow.square(width:Int(full.extent.width),height:Int(full.extent.height),
                          lens:grid.lens,cm:grid.centerCentimeters,finger:requested.finger)
    }

    static func square(_ full: CIImage, context: CIContext, fraction: Double) -> CGImage? {
        let extent = full.extent
        let size = (extent.width*fraction/2).rounded()*2
        return context.createCGImage(full,from:CGRect(x:extent.midX-size/2,y:extent.midY-size/2,width:size,height:size))
    }

    private static func nails(_ full: CIImage, context: CIContext, window: NailWindow,
                              axes: [FingerAxis]) throws -> [Proposal] {
        guard let image = square(full,context:context,fraction:window.fraction) else { return [] }
        let regions = try centeredNails(image, axes:axes)
        guard let edges = Edges(image) else { return [] }
        return regions.map { p in
            var refined = p
            refined.marks = edges.nailEdges(p.marks)
            return refined
        }
    }

    static func centeredNails(_ image: CGImage, axes: [FingerAxis]) throws -> [Proposal] {
        func centered(_ source: CGImage) throws -> [Proposal] {
            try regions(source,axes:axes,closeUp:true).filter { ($0.marks.center-Point(0.5,0.5)).length <= 0.19 }
        }
        let original = try centered(image)
        guard original.isEmpty, let edges = Edges(image), edges.exposureIssue == nil,
              let adjusted = edges.balanced(image) else { return original }
        return try centered(adjusted)
    }

    // `nearest` is the closest distance this lens can focus, when the device reports one.
    static func inspect(_ buffer: CVPixelBuffer, full: CIImage, grid: DepthGrid, context: CIContext,
                        requested: NailTarget, nearest: Int = NailScan.centimeters.lowerBound,
                        located: (Marks) -> Void = { _ in }) -> ScanSignal {
        let cm = grid.centerCentimeters
        if let cm {
            if cm < nearest { return .issue(.farther) }
            if cm > NailScan.centimeters.upperBound { return .issue(.closer) }
        }
        let crop = region(full,grid:grid,requested:requested)
        let request = VNDetectHumanHandPoseRequest()
        request.maximumHandCount = 2
        let orientation: CGImagePropertyOrientation = grid.lens.rotated ? .right : .up
        let handler = VNImageRequestHandler(cvPixelBuffer:buffer,orientation:orientation)
        try? handler.perform([request])
        let hands = request.results ?? []
        guard hands.count <= 1 else { return .issue(.showHand) }
        let whole = hands.first.map { axes($0,confidence:0.38) } ?? []
        let side = hands.first.flatMap { Self.side($0) }
        if let side, side != requested.hand { return .issue(.wrongHand) }
        // A partial hand can still supply a nail outline. Never treat an
        // unknown hand as a verified target, or bypass evidence of a mismatch.
        let hint = requested.alignment(hand:side ?? requested.hand,axes:whole,window:crop)
        if let hint, hint != .showHand { return .issue(hint) }
        let localAxes = whole.map {
            FingerAxis(finger:$0.finger,tip:crop.local($0.tip),joint:crop.local($0.joint))
        }
        guard let image = square(full,context:context,fraction:crop.fraction),
              let edges = Edges(image) else { return .issue(.focus) }
        let nearby: [Proposal]
        do { nearby = try centeredNails(image,axes:localAxes) }
        catch { return .issue(.model) }
        guard nearby.count <= 1 else { return .issue(.showHand) }
        guard let nail = nearby.first else {
            if let issue = edges.exposureIssue { return .issue(issue) }
            return .issue(hands.isEmpty ? .seek : .centerNail)
        }
        if let digit = nail.finger, digit != requested.finger { return .issue(.wrongFinger) }
        let verified = side == requested.hand && nail.finger == requested.finger && hint == nil
        let center = Point(0.5,0.5)
        let local = edges.nailEdges(nail.marks)
        guard (local.center-center).length < 0.18,
              local.points.allSatisfy({ ($0-center).length < 0.445 }) else { return .issue(.centerNail) }
        if let issue = edges.scanIssue(local) { return .issue(issue) }
        let marks = crop.global(local)
        located(marks)
        return measure(marks,grid:grid,requested:requested,verified:verified)
    }

    static func measure(_ marks: Marks, grid: DepthGrid, requested: NailTarget, verified: Bool) -> ScanSignal {
        do {
            let reading = try grid.read(marks)
            // LiDAR resolves a nail with very few true returns. An unreadable
            // tilt is recorded, never a reason to refuse a sound scale.
            return .sample(NailSample(target:requested,reading:reading,center:marks.center,
                                      tilt:grid.tilt(at:marks,reading:reading),verified:verified,marks:marks,
                                      relief:grid.relief(at:marks,distance:reading.distance)))
        } catch MeasurementError.range {
            if let cm = grid.centerCentimeters {
                return .issue(cm < NailScan.centimeters.lowerBound ? .farther : .closer)
            }
            return .issue(.depth)
        } catch MeasurementError.coverage {
            return .issue(.sparse)
        } catch MeasurementError.uneven {
            return .issue(.uneven)
        } catch {
            return .issue(.outline)
        }
    }
}
