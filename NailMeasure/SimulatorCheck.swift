#if targetEnvironment(simulator)
import UIKit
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
        do { _ = try Detection.mask(image.cgImage!) }
        catch { fatalError("Core ML smoke test failed: \(error)") }
        let blank = UIGraphicsImageRenderer(size: CGSize(width:750,height:1000),format:fmt).image { ctx in
            UIColor.black.setFill()
            ctx.fill(CGRect(x:0,y:0,width:750,height:1000))
            UIColor.white.setFill()
            ctx.fill(CGRect(x:118,y:70,width:514,height:324))
        }
        guard let data = blank.pngData(), let normalized = CardPhoto.fromLibrary(data),
              let cg = blank.cgImage,
              let rotated = CardPhoto.fromCamera(UIImage(cgImage:cg,scale:1,orientation:.right)) else {
            fatalError("Image import failed")
        }
        precondition(abs(normalized.aspect-0.75) < 0.001 && abs(rotated.aspect-4.0/3.0) < 0.001)
        precondition(CardPhoto.fromLibrary(Data([0,1,2])) == nil)
        let lens = Calibration(width:900,height:1200,fx:3000,fy:3000,cx:450,cy:600,
                               center:Point(450,600),table:[],rotated:false)
        let grid = DepthGrid(width:300,height:400,meters:Array(repeating:0.25,count:120000),lens:lens,filtered:false)
        let m = Marks(left:Point(0.42,0.5),right:Point(0.58,0.5),tip:Point(0.5,0.43),base:Point(0.5,0.57))
        let reading = try! grid.read(m)
        precondition(abs(reading.width-12)<0.01 && abs(reading.length-14)<0.01)
        try! testHistory(reading)
        let ok = URL.documentsDirectory.appendingPathComponent("simulator-pass.txt")
        try! Data("Core ML, rectangle, save, reload, CSV and write protection OK. Photo import, rotation and bad data OK. Card corners on synthetic target: \(normalized.corners.count)\n".utf8).write(to:ok)
        return Capture(image:image,grid:grid,proposals:[Proposal(marks:m,outline:[
            Point(0.42,0.43),Point(0.58,0.43),Point(0.58,0.57),Point(0.42,0.57)],finger:1)])
    }
}

// This fixture exercises the production scan state machine and dial with
// generated observations. It has no camera or history write path.
struct ScanPreviewTest: View {
    let step: Int
    private var simulation: NailScan {
        var result = NailScan(target:NailTarget.all[1])
        let r = Reading(width:12,length:14,distance:260,spread:1,samples:24,filtered:false)
        var slopes = [Double]()
        if step >= 1 { slopes += [0,0,0,0,-0.28,-0.30,-0.32] }
        if step >= 2 { slopes += [0.27,0.28,0.29] }
        for (i,slope) in slopes.enumerated() {
            let sample = NailSample(target:result.target,reading:r,center:Point(0.5,0.5),
                                    tilt:NailTilt(roll:slope,pitch:0))
            result.ingest(.sample(sample),at:Double(i)*0.16)
        }
        precondition((result.result != nil) == (step == 2))
        return result
    }
    var body: some View {
        let scan = simulation
        ScanScreen(digit:scan.target,position:"2 / 10",hint:scan.hint,coverage:scan.coverage,
                   saved:scan.result != nil,next:NailTarget.all[2],voice:.constant(true),
                   close:{},skip:{},help:{}) {
            GeometryReader { proxy in
                let size = proxy.size.width
                ZStack {
                    Color(white:0.20)
                    ZStack(alignment:.top) {
                        Capsule().fill(Color(red:0.78,green:0.54,blue:0.43))
                            .frame(width:size*0.42,height:size)
                        RoundedRectangle(cornerRadius:size*0.10)
                            .fill(Color(red:0.95,green:0.73,blue:0.68))
                            .frame(width:size*0.3,height:size*0.37)
                            .offset(x:step == 1 ? -size*0.045 : 0,y:size*0.08)
                    }.offset(y:step == 0 ? size*0.37 : size*0.23)
                }.frame(width:size,height:size)
            }
        }
    }
}
#endif
