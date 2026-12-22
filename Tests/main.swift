import Foundation

func check(_ condition: Bool, _ name: String) {
    if !condition { fatalError(name) }
    print("PASS",name)
}
func equal(_ a: Double, _ b: Double) -> Bool { abs(a-b) < 0.001 }
let lens = Calibration(width: 4000, height: 3000, fx: 3000, fy: 3000,
                       cx: 2000, cy: 1500, center: Point(2000,1500), table: [], rotated: true)
let grid = DepthGrid(width: 400, height: 300, meters: [Float](repeating: 0.25, count: 120000),
                     lens: lens, filtered: false)
let marks = Marks(left: Point(0.476, 0.5), right: Point(0.524, 0.5), tip: Point(0.5,0.479), base: Point(0.5,0.521))
let reading = try grid.read(marks)
check(equal(reading.width, 12) && equal(reading.length, 14), "portrait width and length in mm")
check(lens.native(Point(0.25,0.75)) == Point(0.75,0.75), "native sensor axes")
var radial = lens
radial.table = [0.01,0.01]
check(equal((radial.ray(marks.left)-radial.ray(marks.right)).length*250,12.12), "radial correction")
func refusal(_ m: Marks, _ depths: [Float]) -> MeasurementError? {
    let g = DepthGrid(width: 400, height: 300, meters: depths, lens: lens, filtered: false)
    do { _ = try g.read(m); return nil } catch { return error as? MeasurementError }
}
check(refusal(marks, Array(repeating: Float.nan,count: 120000)) == .coverage, "missing depth")
check(refusal(marks, Array(repeating: 1,count: 120000)) == .range, "distance gate")
check(refusal(marks, (0..<120000).map { $0%2 == 0 ? 0.24 : 0.26 }) == .uneven, "depth spread")
var crossed = marks
crossed.left = marks.right
check(refusal(crossed, grid.meters) == .marks, "degenerate marks")
var mask = [Float](repeating: 0, count: 256*256)
for i in [40,90,145,200] {
    for x in i..<(i+15) { for y in 90...108 { mask[y*256+x] = 1 } }
}
mask[37] = 1
let regions = Regions.find(mask: mask, side: 256, aspect: 0.75, axes: [])
check(regions.count == 4, "four isolated proposals, one speck removed")
check(equal(regions[0].marks.right.x-regions[0].marks.left.x, 15.0/256), "mask edge distance")
check(Regions.find(mask: [],side: 256,aspect: 1,axes: []).isEmpty, "missing mask")

func handAxes(_ step: ShotStep, x: Double = 0, y: Double = 0, scale: Double = 1) -> [FingerAxis] {
    step.targets.map { slot in
        let base = step.source(Point(0.5+(slot.center.x-0.5)*scale+x,slot.center.y+y))
        return FingerAxis(finger:slot.finger, tip:base-Point(0,0.015), joint:base+Point(0,0.035))
    }
}
func advice(_ step: ShotStep, _ axes: [FingerAxis], _ cm: Int? = 30, level: Bool = true) -> GuideResult {
    GuideResult.assess(step,axes:axes,cm:cm,level:level)
}
let left = ShotStep.leftFour
let aligned = handAxes(left)
check(ShotStep.allCases.map { $0.fingers.count } == [4,1,4,1] && ShotStep.rightThumb.next == nil, "four steps, ten nails")
for step in ShotStep.allCases {
    let r = advice(step,handAxes(step))
    check(r.prompt == .hold && r.matched == Set(step.fingers), "target match step \(step.id)")
}
check(advice(left,handAxes(.rightFour)).prompt == .wrongHand,"mirror the guide for the other hand")
check(advice(left,handAxes(left,x:-0.12)).prompt == .left,"move phone toward left subject")
check(advice(left,handAxes(left,x:0.12)).prompt == .right,"move phone toward right subject")
check(advice(left,handAxes(left,y:-0.10)).prompt == .up,"move toward fingertips")
check(advice(left,handAxes(left,y:0.1)).prompt == .down,"move toward wrist")
check(advice(left,handAxes(left,scale:0.7)).prompt == .spread,"open fingers")
check(advice(left,handAxes(left,scale:1.25)).prompt == .close,"close fingers")
check(advice(left,aligned,24).prompt == .near && advice(left,aligned,36).prompt == .far,"distance bounds")
check(advice(left,aligned,nil).prompt == .depth && advice(left,aligned,level:false).prompt == .level,"missing depth and tilt")
check(advice(left,[]).prompt == .missing && advice(left,Array(aligned.dropLast())).prompt == .partial,"missing finger")
check(advice(.leftThumb,aligned).prompt != .hold, "thumb cannot match index")
var hold = HoldStill()
let match = advice(left,aligned)
for i in 0...5 {
    check(hold.update(match,step:left,cm:30,time:0.2*Double(i)) < 1,"no early auto shutter \(i)")
}
check(hold.update(match,step:left,cm:30,time:1.21) == 1,"stable hold")
check(hold.update(match,step:left,cm:30,time:2) == 0,"long gap resets")
let moved = advice(left, handAxes(left,x:0.04))
check(moved.prompt == .hold && hold.update(moved,step:left,cm:30,time:2.2) == 0,"motion within slots resets")
check(hold.update(moved,step:left,cm:33,time:2.4) == 0,"depth jump resets")
check(hold.update(advice(left,[]),step:left,cm:30,time:2.5) == 0,"lost hand resets")
check(hold.update(match,step:left,cm:30,time:2.6) == 0,"reacquisition must restart")
check(hold.update(advice(.rightFour,handAxes(.rightFour)),step:.rightFour,cm:30,time:2.8) == 0,"new step resets")
