#if targetEnvironment(simulator)
import UIKit
import SwiftUI

// Synthetic calibration target. Compiled out of the physical iPhone app.
enum SimulatorCheck {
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
        let lens = Calibration(width:900,height:1200,fx:3000,fy:3000,cx:450,cy:600,
                               center:Point(450,600),table:[],rotated:false)
        let grid = DepthGrid(width:300,height:400,meters:Array(repeating:0.25,count:120000),lens:lens,filtered:false)
        let m = Marks(left:Point(0.42,0.5),right:Point(0.58,0.5),tip:Point(0.5,0.43),base:Point(0.5,0.57))
        let reading = try! grid.read(m)
        precondition(abs(reading.width-12)<0.01 && abs(reading.length-14)<0.01)
        let ok = URL.documentsDirectory.appendingPathComponent("simulator-pass.txt")
        try! Data("Core ML inference and calibrated rectangle OK".utf8).write(to:ok)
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
