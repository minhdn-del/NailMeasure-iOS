#if targetEnvironment(simulator)
import UIKit
import CoreImage
import CoreVideo
import SwiftUI

// Synthetic calibration target. Compiled out of the physical iPhone app.
enum SimulatorCheck {
    static func results() -> some View {
        let file = URL.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let log = Logbook(file:file)
        var route = ScanRoute(single:nil)
        for target in route.targets {
            if target.finger == 4 && target.hand == 0 { route.skip(); continue }
            let w = [16.1,12.2,13.1,11.9,9.2][target.finger]
            let reading = Reading(width:w,length:w+1.5,distance:260,spread:1,samples:24,filtered:false)
            precondition(route.save(reading,for:target,in:log))
            route.advance(after:route.saved!)
        }
        precondition(route.current == nil && route.completed.count == 9)
        return ScanResults(log:Logbook(file:file),route:route,close:{},retake:{ _ in })
            .preferredColorScheme(.dark).tint(.nailMint)
    }

    // The picture a scan stops on when it asks for the four marks, with a nail of known size.
    // Built once: the screen is drawn many times, and the shot runs the nail model.
    private static let reviewed = capture()
    static func review() -> some View {
        let shot = reviewed
        let proposal = shot.proposals.first
        let choice = Choice(anchor:proposal?.marks.center ?? Point(0.5,0.5),proposal:proposal,named:1)
        return Editor(shot:shot,choice:choice,hand:0,fixedDigit:true) { _,_ in true }
            .preferredColorScheme(.dark).tint(.nailMint)
    }

    static func testHistory(_ reading: Reading) throws {
        // Use a fresh temporary file. Never touch the user's application support data.
        let file = URL.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at:file) }
        let log = Logbook(file:file)
        var route = ScanRoute(single:nil)
        let first = NailTarget.all[0], second = NailTarget.all[1]
        precondition(!route.save(reading,for:second,in:log))
        precondition(route.save(reading,for:first,in:log))
        precondition(!route.save(reading,for:first,in:log))
        precondition(log.entries.count == 1 && log.entries.first?.id == route.saved)
        route.advance(after:route.saved!)
        precondition(route.current == second)
        var rows = log.entries
        rows[0].refWidth = reference("12,5")
        precondition(log.save(rows))
        let reopened = Logbook(file:file)
        precondition(reopened.entries.count == 1 && reopened.entries[0].refWidth == 12.5)
        precondition(route.save(reading,for:second,in:reopened))
        let csv = try String(contentsOf:reopened.export(),encoding:.utf8)
        precondition(csv.contains("Quét video") && csv.contains("12.500,,0.500,"))
        precondition(csv.components(separatedBy:"\r\n").count == 3)

        // Damaged history must prevent advancing or silently overwriting prior data.
        let damaged = Data("invalid-history".utf8)
        try damaged.write(to:file)
        let unreadable = Logbook(file:file)
        var retry = ScanRoute(single:first)
        precondition(!retry.save(reading,for:first,in:unreadable))
        let after = try Data(contentsOf:file)
        precondition(after == damaged && retry.saved == nil && retry.completed.isEmpty)
        precondition(retry.current == first && unreadable.message != nil)
    }

    static func guide(_ step: ShotStep) -> GuideResult {
        let axes = step.targets.map { slot -> FingerAxis in
            let offset = step == .rightFour ? Point(-0.115,0.02) : Point(0,0)
            let pos = step.source(slot.center+offset)
            return FingerAxis(finger:slot.finger,tip:pos-Point(0,0.015),joint:pos+Point(0,0.035))
        }
        return GuideResult.assess(step,axes: step == .leftFour ? [] : axes,cm:29,level:true)
    }

    // Exercise the real image pipeline, including Vision and Core ML. This
    // illustration has neither a physical scale nor known ground truth. No screen
    // shows the picture any more. It stays in the bundle for this probe alone.
    private static func imageProbe() -> String {
        guard let art = UIImage(named:"Studio")?.cgImage else { return "Studio unavailable" }
        let width = 1080, height = 1440
        let lens = Calibration(width:1080,height:1440,fx:2500,fy:2500,cx:540,cy:720,
                               center:Point(540,720),table:[],rotated:false)
        let grid = DepthGrid(width:192,height:256,meters:Array(repeating:0.25,count:192*256),lens:lens,filtered:false)
        let context = CIContext()
        let fmt = UIGraphicsImageRendererFormat()
        fmt.scale = 1
        fmt.opaque = true
        let target = NailTarget.all[1]
        let renderer = UIGraphicsImageRenderer(size:CGSize(width:width,height:height),format:fmt)
        let image = renderer.image { c in
            UIColor.darkGray.setFill()
            c.fill(CGRect(x:0,y:0,width:width,height:height))
            c.cgContext.translateBy(x:540,y:720)
            c.cgContext.rotate(by:CGFloat.pi*0.78)
            UIImage(cgImage:art).draw(at:CGPoint(x:-426,y:-521))
        }
        var buffer: CVPixelBuffer?
        let attributes: [String:Any] = [kCVPixelBufferIOSurfacePropertiesKey as String: [String:Any]()]
        let code = CVPixelBufferCreate(nil,width,height,kCVPixelFormatType_32BGRA,attributes as CFDictionary,&buffer)
        guard code == kCVReturnSuccess, let buffer, let cg = image.cgImage else { return "Buffer unavailable" }
        context.render(CIImage(cgImage:cg),to:buffer)
        let full = CIImage(cvPixelBuffer:buffer)
        let shot = Detection.snapshot(full,grid:grid,context:context,requested:target)
        let proposals = shot?.proposals.count ?? 0
        let signal = Detection.inspect(buffer,full:full,grid:grid,context:context,requested:target)
        let outcome: String
        switch signal {
        case .sample(let sample): outcome = sample.verified ? "identified" : "requires confirmation"
        case .issue(let hint): outcome = String(describing:hint)
        }
        return "Studio illustration + synthetic depth, model proposals \(proposals), scan \(outcome)"
    }

    static func capture() -> Capture {
        let fmt = UIGraphicsImageRendererFormat()
        fmt.scale = 1
        let image = UIGraphicsImageRenderer(size: CGSize(width:900,height:1200),format:fmt).image { ctx in
            UIColor(white:0.15,alpha:1).setFill()
            ctx.fill(CGRect(x:0,y:0,width:900,height:1200))
            ("MẪU KIỂM TRA  •  12 × 14 mm" as NSString).draw(at:CGPoint(x:85,y:180),
                withAttributes:[.font:UIFont.boldSystemFont(ofSize:48),.foregroundColor:UIColor.white])
            UIColor.systemPink.setFill()
            ctx.fill(CGRect(x:378,y:516,width:144,height:168))
        }
        guard let balanced = Edges(image.cgImage!)?.balanced(image.cgImage!),
              balanced.width == 900, balanced.height == 1200 else { fatalError("Tone blend changed geometry") }
        do { _ = try Detection.mask(image.cgImage!) }
        catch { fatalError("Core ML smoke test failed: \(error)") }
        let lens = Calibration(width:900,height:1200,fx:3000,fy:3000,cx:450,cy:600,
                               center:Point(450,600),table:[],rotated:false)
        let grid = DepthGrid(width:300,height:400,meters:Array(repeating:0.25,count:120000),lens:lens,filtered:false)
        let m = Marks(left:Point(0.42,0.5),right:Point(0.58,0.5),tip:Point(0.5,0.43),base:Point(0.5,0.57))
        let reading = try! grid.read(m)
        precondition(abs(reading.width-12)<0.01 && abs(reading.length-14)<0.01)
        let index = NailTarget.all[1]
        let still = Detection.snapshot(CIImage(cgImage:image.cgImage!),grid:grid,context:CIContext(),requested:index)
        precondition(still?.image.size == image.size && (try? still?.grid.read(m)) == reading)
        precondition(still?.hasReviewDepth == true)
        var stable = NailScan(target:index)
        for i in 0..<4 {
            let signal = Detection.measure(m,grid:grid,requested:index,verified:true)
            stable.ingest(signal,at:Double(i)*0.15)
        }
        precondition(stable.result == reading && !stable.needsConfirmation)
        var empty = grid.meters
        for i in empty.indices { empty[i] = .nan }
        let missing = DepthGrid(width:grid.width,height:grid.height,meters:empty,lens:lens,filtered:false)
        let invalidPhoto = Capture(image:image,grid:missing,proposals:[Proposal(marks:m,outline:[],finger:1)])
        precondition(!invalidPhoto.hasReviewDepth)
        guard case .issue(.sparse) = Detection.measure(m,grid:missing,requested:index,verified:true)
        else { fatalError("Missing LiDAR must not yield dimensions") }
        try! testHistory(reading)
        let ok = URL.documentsDirectory.appendingPathComponent("simulator-pass.txt")
        let probe = imageProbe()
        try! Data("\(probe)\nCore ML, rectangle, shutter pair, four frontal samples, missing LiDAR, save, reload, CSV and write protection OK.\n".utf8).write(to:ok)
        return Capture(image:image,grid:grid,proposals:[Proposal(marks:m,outline:[
            Point(0.42,0.43),Point(0.58,0.43),Point(0.58,0.57),Point(0.42,0.57)],finger:1)])
    }
}

// No sensor access or log writes. Synthetic marks use the real crop and reducer.
struct ScanPreviewTest: View {
    let step: Int
    private var simulation: NailScan {
        var scan = NailScan(target:NailTarget.all[1])
        let r = Reading(width:12,length:14,distance:250,spread:1,samples:24,filtered:false)
        let marks = Marks(left:Point(0.476,0.5),right:Point(0.524,0.5),tip:Point(0.5,0.479),base:Point(0.5,0.521))
        if step == 4 {
            scan.ingest(.issue(.sparse),at:1)
            return scan
        }
        for i in 0..<(step == 1 ? 2 : (step == 2 || step == 3 ? 4 : 0)) {
            let sample = NailSample(target:scan.target,reading:r,center:marks.center,
                                    tilt:NailTilt(roll:0,pitch:0),verified:step != 3,marks:marks)
            scan.ingest(.sample(sample),at:Double(i)*0.16)
        }
        precondition((scan.result != nil) == (step == 2 || step == 3))
        precondition(scan.needsConfirmation == (step == 3))
        return scan
    }
    // One card for each step: the search with its arrow, the hold, trouble on the hold, the distance.
    private var coach: ScanCoach {
        switch step {
        case 0: return ScanCoach(step:.aim,cue:.left)
        case 4: return ScanCoach(step:.hold,cue:.noDepth)
        case 5: return ScanCoach(step:.distance,cue:.farther)
        default: return ScanCoach(step:.hold,cue:.steady)
        }
    }
    var body: some View {
        let scan = simulation
        ScanScreen(scan:scan,position:"2 / 10",coach:coach,cm:step == 4 ? nil : (step == 5 ? 15 : 25),
                   manual:step == 4,fraction:scan.result == nil ? coach.step.field : NailScan.previewFraction,
                   saved:step == 2,next:NailTarget.all[2],voice:.constant(true),
                   close:{},skip:{},help:{},capture:{},confirm:{},retry:{}) {
            GeometryReader { proxy in
                let size = proxy.size.width
                ZStack {
                    LinearGradient(colors:[Color(white:0.20),Color(white:0.34)],startPoint:.top,endPoint:.bottomTrailing)
                    ZStack(alignment:.top) {
                        Capsule().fill(.linearGradient(colors:[Color(red:0.61,green:0.34,blue:0.26),
                            .peach,Color(red:0.74,green:0.45,blue:0.36)],startPoint:.leading,endPoint:.trailing))
                            .frame(width:size*0.29,height:size)
                        RoundedRectangle(cornerRadius:size*0.076,style:.continuous)
                            .fill(.linearGradient(colors:[.peach,.petal,Color(red:0.86,green:0.46,blue:0.49)],
                                                  startPoint:.topLeading,endPoint:.bottomTrailing))
                            .frame(width:size*0.20,height:size*0.233)
                            .overlay(alignment:.topLeading) {
                                Capsule().fill(.white.opacity(0.64)).frame(width:size*0.012,height:size*0.083)
                                    .offset(x:size*0.026,y:size*0.05)
                            }
                            .shadow(color:.black.opacity(0.28),radius:3)
                            .offset(y:size*0.04)
                    }.offset(x:step == 0 ? -size*0.16 : 0, y:size*(step == 0 ? 0.48 : 0.3435))
                }.frame(width:size,height:size)
            }
        }
    }
}
#endif
