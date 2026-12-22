#if targetEnvironment(simulator)
import UIKit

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
#endif
