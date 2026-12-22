import AVFoundation
import CoreImage
import Vision
import ImageIO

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

    static func inspect(_ buffer: CVPixelBuffer, grid: DepthGrid, context: CIContext) -> ScanSignal {
        let request = VNDetectHumanHandPoseRequest()
        request.maximumHandCount = 2
        let orientation: CGImagePropertyOrientation = grid.lens.rotated ? .right : .up
        let handler = VNImageRequestHandler(cvPixelBuffer:buffer,orientation:orientation)
        do { try handler.perform([request]) }
        catch { return .issue(.seek) }
        guard let hands = request.results, let hand = hands.first else { return .issue(.seek) }
        guard hands.count == 1, let side = Self.side(hand) else { return .issue(.showHand) }

        let full = CIImage(cvPixelBuffer:buffer).oriented(orientation)
        let extent = full.extent
        let whole = Self.axes(hand,confidence:0.38)
        let center = Point(0.5,0.5)
        func distance(_ axis: FingerAxis) -> Double {
            let offset = axis.tip*0.7 + axis.joint*0.3 - center
            return hypot(offset.x,offset.y*extent.height/extent.width)
        }
        guard let nearest = whole.min(by:{ distance($0) < distance($1) }) else {
            return .issue(.showHand)
        }
        let cm = grid.centerCentimeters
        if let cm {
            if cm < 19 { return .issue(.farther) }
            if cm > 38 { return .issue(.closer) }
        }
        let crop = NailWindow.square(width:Int(extent.width),height:Int(extent.height),
                                     lens:grid.lens,cm:cm,finger:nearest.finger)
        guard distance(nearest) < 0.36*crop.fraction else { return .issue(.seek) }
        let axes = whole.map {
            FingerAxis(finger:$0.finger,tip:crop.local($0.tip),joint:crop.local($0.joint))
        }
        guard let axis = axes.first(where:{ $0.finger == nearest.finger }) else { return .issue(.showHand) }
        let direction = axis.joint - axis.tip
        guard direction.y > direction.length*0.6 else { return .issue(.upright) }
        let size = (extent.width*crop.fraction).rounded()
        let rect = CGRect(x:extent.midX-size/2,y:extent.midY-size/2,width:size,height:size)
        guard let image = context.createCGImage(full,from:rect) else { return .issue(.focus) }
        let proposals: [Proposal]
        do { proposals = try regions(image,axes:axes,closeUp:true) }
        catch { return .issue(.model) }
        let nearby = proposals.filter { ($0.marks.center-center).length <= 0.19 }
        guard nearby.count <= 1 else { return .issue(.wrongFinger) }
        guard let nail = nearby.first else {
            if let edges = Edges(image), let issue = edges.exposureIssue { return .issue(issue) }
            return .issue(.centerNail)
        }
        guard nail.finger == axis.finger else { return .issue(.showHand) }
        guard let edges = Edges(image) else { return .issue(.focus) }
        let local = edges.adjust(nail.marks)
        guard (local.center-center).length < 0.18,
              local.points.allSatisfy({ ($0-center).length < 0.445 }) else { return .issue(.centerNail) }
        if let issue = edges.scanIssue(local) { return .issue(issue) }
        let marks = crop.global(local)
        do {
            let reading = try grid.read(marks)
            guard let tilt = grid.tilt(at:marks,reading:reading) else {
                if reading.samples < 12 && reading.distance > 260 { return .issue(.closer) }
                return .issue(.depth)
            }
            let target = NailTarget(hand:side,finger:axis.finger)
            return .sample(NailSample(target:target,reading:reading,center:marks.center,tilt:tilt,
                                      windowFraction:crop.fraction))
        } catch MeasurementError.range {
            if let cm = grid.centerCentimeters { return .issue(cm < 19 ? .farther : .closer) }
            return .issue(.depth)
        } catch MeasurementError.coverage {
            if let cm = grid.centerCentimeters, cm > 26 { return .issue(.closer) }
            return .issue(.depth)
        } catch {
            return .issue(.depth)
        }
    }
}
