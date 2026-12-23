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
let smallGrid = DepthGrid(width:120,height:90,meters:Array(repeating:0.25,count:120*90),lens:lens,filtered:true)
let recoveredCore = try smallGrid.read(marks)
check(recoveredCore.samples == 12 && equal(recoveredCore.width,12) && recoveredCore.filtered,
      "recover a small four-pixel core using valid interior neighbours")
var missingCore = smallGrid.meters
for y in [44,45] { for x in [59,60] { missingCore[y*120+x] = .nan } }
let hollowGrid = DepthGrid(width:120,height:90,meters:missingCore,lens:lens,filtered:true)
check((try? hollowGrid.read(marks)) == nil,"never infer a missing center from surrounding skin")
let broad = Marks(left:Point(0.3,0.5),right:Point(0.7,0.5),tip:Point(0.5,0.3),base:Point(0.5,0.7))
let fold = NailSidewalls.refine(broad,pixels:250) { p in
    let x = abs(p.x-0.5)
    if x > 0.21 { return 234 }
    if x > 0.15 { return 165 }
    return 143
}
check(abs(fold.left.x-0.35)<0.015 && abs(fold.right.x-0.65)<0.015 && fold.tip == broad.tip,
      "prefer the inner bilateral folds over a high-contrast fingertip silhouette")
let oneFold = NailSidewalls.refine(broad,pixels:250) { p in
    if abs(p.x-0.5) > 0.21 { return 234 }
    return p.x < 0.35 ? 165 : 143
}
check(oneFold == broad,"do not narrow the nail on a unilateral highlight")
let noFolds = NailSidewalls.refine(broad,pixels:250) { _ in 179 }
check(noFolds == broad,"never force a smaller width without edge evidence")

// A finger lying on a desk: nail 96 px wide, then a band of skin, then the desk.
// Two box blurs mimic the soft edges of a small video crop.
func finger(nail: Double, skin: Double, desk: Double, bandL: Double = 13, bandR: Double = 13,
            groove: Double = 0) -> EdgeSearch {
    let size = 300
    var row = (0..<size).map { i -> Double in
        let x = Double(i)+0.5
        if x < 102-bandL || x > 198+bandR { return desk }
        let base = x < 102 || x > 198 ? skin : nail
        return abs(x-102) < 1.2 || abs(x-198) < 1.2 ? base-groove : base
    }
    for _ in 0..<2 {
        let old = row
        for i in 1..<(size-1) { row[i] = (old[i-1]+old[i]+old[i+1])/3 }
    }
    return EdgeSearch(width:size,height:size) { p in row[min(size-1,max(0,Int(p.x)))].rounded(.down) }
}
// The segmented nail, `spread` pixels too wide (or narrow) on each side.
func segmented(_ spread: Double) -> Marks {
    Marks(left:Point((102-spread)/300,0.5),right:Point((198+spread)/300,0.5),
          tip:Point(0.5,0.3),base:Point(0.5,0.7))
}
func widthError(_ m: Marks) -> Double { (m.right.x-m.left.x)*300/96-1 }
for (name,desk) in [("bright desk",235.0),("dark desk",45.0)] {
    let pale = finger(nail:180,skin:160,desk:desk)
    let start = segmented(3)
    let dragged = Marks(left:pale.snap(start.left,opposing:start.right),
                        right:pale.snap(start.right,opposing:start.left),tip:start.tip,base:start.base)
    check(widthError(dragged) > 0.15,"strongest edge alone is the finger outline, \(name)")
    check(abs(widthError(NailSidewalls.locate(start,search:pale))) < 0.05,"pale nail keeps its own side edges, \(name)")
    check(abs(widthError(NailSidewalls.locate(segmented(0),search:finger(nail:160,skin:162,desk:desk)))) < 0.05,
          "nail close to skin colour stays on the segmented nail, \(name)")
}
let lopsided = NailSidewalls.locate(segmented(3),search:finger(nail:180,skin:160,desk:235,bandL:12,bandR:40))
check(abs(lopsided.left.x*300-102) < 3 && abs(lopsided.right.x*300-198) < 3,
      "one nearby finger outline cannot drag only its side")
let polished = NailSidewalls.locate(segmented(-8),search:finger(nail:70,skin:165,desk:235))
check(abs(widthError(polished)) < 0.05,"a narrow mask still reaches a clear nail edge with skin outside it")
let grooved = NailSidewalls.locate(segmented(3),search:finger(nail:143,skin:165,desk:235,groove:8))
check(abs(widthError(grooved)) < 0.05,"bilateral folds still win over the outline")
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

// Replays use synthetic signals. No timer or simulated photo is used by the app.
let index = NailTarget(hand: 0, finger: 1)
let middle = NailTarget(hand: 0, finger: 2)
check(NailTarget.all.count == 10 && Set(NailTarget.all).count == 10, "one slot per hand and digit")
check(NailTarget.all[1] == index && NailTarget.all[5].hand == 1, "thumb first on each hand")
let window = NailWindow(aspect: 0.75, fraction: 0.24)
check(window.global(Point(0.5,0.5)) == Point(0.5,0.5), "square crop centered")
check(equal(window.global(Point(1,0)).y,0.41), "portrait crop converted with sensor aspect")
check((window.local(window.global(marks.tip))-marks.tip).length < 1e-8, "crop round trip")
func scanWindow(_ cm: Int?, _ finger: Int = 1) -> NailWindow {
    NailWindow.square(width:1440,height:1920,lens:lens,cm:cm,finger:finger)
}
for distance in [19,25,32,38] {
    let w = scanWindow(distance)
    check(abs(w.fraction*Double(distance*10)-36) <= 0.3, "calibrated crop at \(distance) cm")
    let localMarks = Marks(left:w.local(marks.left),right:w.local(marks.right),
                           tip:w.local(marks.tip),base:w.local(marks.base))
    let recovered = try grid.read(w.global(localMarks))
    check(equal(reading.width,recovered.width) && equal(reading.length,recovered.length),
          "display magnification leaves metric results intact at \(distance) cm")
}
check(scanWindow(25,4).fraction < scanWindow(25).fraction &&
      scanWindow(25).fraction < scanWindow(25,0).fraction, "context fits little finger and thumb")
check(equal(scanWindow(nil).fraction,0.2) && equal(scanWindow(156).fraction,0.2),
      "missing guidance cannot suggest an extreme crop")
let upright = Calibration(width:3000,height:4000,fx:3000,fy:3000,cx:1500,cy:2000,
                          center:Point(1500,2000),table:[],rotated:false)
let unrotated = NailWindow.square(width:1440,height:1920,lens:upright,cm:25,finger:1)
check(equal(unrotated.fraction,scanWindow(25).fraction),"crop follows the sensor orientation")
func aimAxis(_ x: Double, _ y: Double, _ finger: Int = 1, upright: Bool = true) -> FingerAxis {
    let axis = upright ? Point(0,0.45) : Point(0.45,0)
    let p = Point(x,y)
    return FingerAxis(finger:finger,tip:window.global(p-axis*0.3),joint:window.global(p+axis*0.7))
}
func aim(_ axes: [FingerAxis], hand: Int = 0) -> ScanHint? {
    index.alignment(hand:hand,axes:axes,window:window)
}
check(aim([aimAxis(0.5,0.5)]) == nil, "centered digit reaches nail model")
check(aim([aimAxis(0.5,0.5)],hand:1) == .wrongHand,"wrong hand rejected before segmentation")
check(aim([aimAxis(0.5,0.5,2)]) == .wrongFinger,"another digit alone cannot qualify")
check(aim([aimAxis(0.5,0.5,2),aimAxis(0.99,0.5)]) == .wrongFinger, "other nail already centered")
check(aim([]) == .showHand && aim([aimAxis(0.5,0.5,upright:false)]) == .upright,
      "restore missing hand and orientation")
check(aim([aimAxis(-0.5,0.5)]) == .moveLeft && aim([aimAxis(1.5,0.5)]) == .moveRight,
      "move phone towards off-screen digit on unmirrored camera")
check(aim([aimAxis(0.5,-0.6)]) == .moveUp && aim([aimAxis(0.5,1.7)]) == .moveDown,
      "vertical camera alignment from full hand context")

// Increasing optical depth on the upright right edge corresponds to rolling right.
// A translated planar patch still has zero slope.
func tilted(_ rise: Double, pitch: Double = 0, offset: Double = 0) -> DepthGrid {
    var values = grid.meters
    for y in 0..<grid.height {
        for x in 0..<grid.width {
            let u = (149.5-Double(y)) * 250 / 300
            let v = (Double(x)-199.5) * 250 / 300
            values[y*grid.width+x] = Float((250 + u*rise + v*pitch + offset)/1000)
        }
    }
    return DepthGrid(width:grid.width,height:grid.height,meters:values,lens:lens,filtered:false)
}
let flat = grid.tilt(at: marks, reading: reading)
check(abs(flat?.roll ?? 1) < 0.001, "front facing depth")
for sign in [-1.0,1.0] {
    let fit = tilted(0.32*sign, pitch:0.08).tilt(at:marks,reading:reading)
    check(abs((fit?.roll ?? 0)-0.32*sign) < 0.002, "signed transverse gradient \(sign)")
    check(abs((fit?.pitch ?? 0)-0.08) < 0.002, "longitudinal gradient \(sign)")
}
let shifted = Marks(left:marks.left+Point(0.02,0),right:marks.right+Point(0.02,0),
                    tip:marks.tip+Point(0.02,0),base:marks.base+Point(0.02,0))
check(abs(grid.tilt(at:shifted,reading:reading)?.roll ?? 1) < 0.001, "translation alone cannot fill side arcs")
var speckles = grid.meters
for j in speckles.indices where j % 3 == 1 { speckles[j] += 0.006 }
let noisy = DepthGrid(width:grid.width,height:grid.height,meters:speckles,lens:lens,filtered:false)
check(noisy.tilt(at:marks,reading:reading) == nil, "noisy patch cannot certify roll")
let empty = DepthGrid(width:grid.width,height:grid.height,meters:[],lens:lens,filtered:false)
check(empty.tilt(at:marks,reading:reading) == nil && (try? empty.read(marks)) == nil, "reject incomplete buffers")
check(grid.tilt(at:crossed,reading:reading) == nil, "reject singular axes")
let outlier = DepthGrid(width:5,height:5,meters:(0..<25).map { $0 == 12 ? 1.56 : 0.27 },lens:lens,filtered:false)
check(outlier.centerCentimeters == 27, "one bad center pixel cannot report 156 cm")
let emptySpace = DepthGrid(width:5,height:5,meters:Array(repeating:1.56,count:25),lens:lens,filtered:false)
check(emptySpace.centerCentimeters == nil, "reject background instead of guiding toward it")

func signal(_ roll: Double, width: Double = 12, length: Double = 14,
            target: NailTarget = index, pitch: Double = 0, distance: Double = 250,
            x: Double = 0.5) -> ScanSignal {
    let r = Reading(width:width,length:length,distance:distance,spread:2,samples:24,filtered:false)
    return .sample(NailSample(target:target,reading:r,center:Point(x,0.5),
                              tilt:NailTilt(roll:roll,pitch:pitch)))
}
var scan = NailScan(target:index)
var time = 0.0
func feed(_ s: ScanSignal, _ n: Int = 1) {
    for _ in 0..<n {
        time += 0.16
        scan.ingest(s,at:time)
    }
}
feed(.issue(.seek), 20)
check(scan.count == 0 && scan.result == nil, "elapsed time is never a reading")
feed(signal(0.35), 5)
check(scan.count == 0, "need frontal baseline")
feed(signal(0,pitch:0.45), 6)
check(scan.count == 0, "reject pitched nail")
feed(signal(0,distance:1350), 5)
check(scan.hint == .closer && scan.count == 0, "reject out of range")
feed(signal(0,width:.nan))
check(scan.result == nil && scan.count == 0, "nonfinite reading")
feed(signal(0), 3)
check(scan.count == 3 && scan.result == nil, "three samples cannot save")
for _ in 0..<10 { scan.ingest(signal(0),at:time) }
scan.ingest(signal(0),at:.nan)
scan.ingest(signal(0),at:time-1)
check(scan.count == 3 && scan.result == nil, "reject replayed, invalid and older timestamps")
feed(signal(0))
check(scan.result?.width == 12 && scan.result?.length == 14 && scan.count == 4 && !scan.needsConfirmation,
      "stationary verified finger finishes without rolling")
let sealed = scan.result
feed(signal(0,width:15), 6)
check(scan.result == sealed, "one immutable result per target")
scan = NailScan(target:index)
feed(signal(0), 3)
feed(signal(0,target:middle))
check(scan.count == 0 && scan.result == nil, "reset on wrong finger")
feed(signal(0), 3)
feed(signal(0,target:NailTarget(hand:1,finger:1)))
check(scan.count == 0 && scan.result == nil, "reset on wrong hand")
feed(signal(0), 3)
time += 3
feed(signal(0))
check(scan.result == nil && scan.count == 1, "long gap expires identity")
scan = NailScan(target:index)
for i in 0..<10 { feed(signal(0,width:i.isMultiple(of:2) ? 11 : 13)) }
check(scan.count == 1 && scan.hint == .unstable && scan.result == nil, "width jitter restarts with visible reason")
scan = NailScan(target:index)
feed(signal(0,width:12.12))
feed(signal(0,width:12.02))
feed(signal(0,width:11.95))
feed(signal(0,width:12.3))
check(abs((scan.result?.width ?? 0)-12.07) < 0.001, "even median resists outer readings")
scan = NailScan(target:index)
feed(signal(0),3)
feed(.issue(.wrongHand))
check(scan.count == 0, "wrong-hand prompt discards old evidence")

let wrist = Point(0.5,0.8)
check(NailTarget.handSide(index:Point(0.6,0.5),little:Point(0.3,0.5),wrist:wrist) == 0,"left dorsal hand")
check(NailTarget.handSide(index:Point(0.3,0.5),little:Point(0.6,0.5),wrist:wrist) == 1,"right dorsal hand")
check(NailTarget.handSide(index:Point(0.3,0.5),little:Point(0.6,0.5),wrist:Point(0.1,0.5)) == nil,
      "ambiguous wrist rejected")
var route = ScanRoute(single:nil)
route.skip()
check(route.current == index && route.completed.isEmpty,"skip creates no record")
let id = UUID()
route.confirm(id,for:middle)
check(route.saved == nil,"wrong target cannot be committed")
route.confirm(id,for:index)
route.skip()
route.advance(after:UUID())
check(route.current == index && route.saved == id,"cannot double advance or skip a committed result")
route.advance(after:id)
route.advance(after:id)
check(route.current == middle && route.completed.count == 1,"next target exactly once")
for _ in 0..<8 { route.skip() }
check(route.current == nil && route.completed.count == 1,"summary keeps gaps")
route.revisit(index)
route.skip()
check(route.completed[index] == id && route.current == nil,"cancelling retake retains prior result")
var single = ScanRoute(single:index)
check(single.next == nil && single.targets == [index],"single measurement mode")
single.confirm(id,for:index)
single.advance(after:id)
check(single.current == nil && single.completed[index] == id,"single target shows result directly")
var large = [Float](repeating:0,count:128*128)
for x in 38..<90 { for y in 38..<90 { large[y*128+x] = 0.97 } }
check(Regions.find(mask:large,side:128,aspect:1,axes:[],closeUp:true).count == 1,"close crop allows large nail")
var hollow = [Float](repeating:0,count:128*128)
for x in 48..<80 { for y in 48..<80 { hollow[y*128+x] = 0.97 } }
for x in 56..<72 { for y in 56..<72 { hollow[y*128+x] = 0 } }
check(Regions.find(mask:hollow,side:128,aspect:1,axes:[],closeUp:true).isEmpty,
      "a hollow mask cannot support the central depth reading")
check(Regions.find(mask:hollow,side:128,aspect:1,axes:[],closeUp:false).count == 1,
      "photo mode can still offer a manual correction for the same outline")
var highlight = large
for x in 61..<67 { for y in 61..<67 { highlight[y*128+x] = 0 } }
check(Regions.find(mask:highlight,side:128,aspect:1,axes:[],closeUp:true).count == 1,
      "a small missing spot still leaves a supported center")
let weak = large.map { $0 > 0 ? Float(0.60) : 0 }
check(Regions.find(mask:weak,side:128,aspect:1,axes:[],closeUp:true).isEmpty,
      "weak mask cannot be auto-measured")
for x in 0..<38 { large[60*128+x] = 0.97 }
check(Regions.find(mask:large,side:128,aspect:1,axes:[],closeUp:true).isEmpty,"reject clipped component")

for fault in [ScanHint.focus, .depth, .glare, .light, .slow, .model, .centerNail, .calibration,
              .uneven, .sparse, .outline, .showHand, .wrongFinger] {
    scan = NailScan(target:index)
    feed(signal(0),3)
    feed(.issue(fault))
    check(scan.result == nil && scan.hint == fault && scan.count == 0, "clear on \(fault)")
    feed(signal(0))
    check(scan.result == nil && scan.count == 1, "recover from \(fault) without completing partial hold")
}
for movement in [signal(0,distance:280),signal(0,x:0.521),signal(0,length:15)] {
    scan = NailScan(target:index)
    feed(signal(0),3)
    feed(movement)
    check(scan.result == nil && scan.hint == .unstable, "movement on final sample")
}
scan = NailScan(target:index)
feed(signal(0),3)
feed(signal(-0.3),30)
check(scan.result == nil && scan.count == 0,"a tilted nail cannot count as a stable frontal view")
feed(signal(0,pitch:0.37),5)
check(scan.result == nil && scan.hint == .flat,"pitch cannot qualify")
for uncertain in 0...4 {
    scan = NailScan(target:index)
    for i in 0..<4 {
        let sample = NailSample(target:index,reading:reading,center:marks.center,tilt:NailTilt(roll:0,pitch:0),
                                verified:i != uncertain,marks:marks)
        feed(.sample(sample))
        check(scan.marks == marks && scan.count == i+1, "actual frame endpoints and count \(i)")
    }
    check(scan.result != nil && scan.needsConfirmation == (uncertain < 4), "uncertain identity at \(uncertain) blocks automatic saving")
}
var endToEnd = NailScan(target:index)
for (i,rise) in [0.0,0.02,-0.01,0.01].enumerated() {
    let surface = tilted(rise)
    let measured = try surface.read(marks)
    guard let orientation = surface.tilt(at:marks,reading:measured) else { fatalError("synthetic patch") }
    let sample = NailSample(target:index,reading:measured,center:marks.center,tilt:orientation)
    endToEnd.ingest(.sample(sample),at:Double(i)*0.15)
    check((endToEnd.result != nil) == (i == 3), "calibrated frontal frame \(i)")
}
check(abs((endToEnd.result?.width ?? 0)-12) < 0.01 &&
      abs((endToEnd.result?.length ?? 0)-14) < 0.01, "end-to-end synthetic straight measurements")

var autoHold = CaptureHold()
for i in 0...5 {
    check(autoHold.update(center:Point(0.5,0.5),width:0.23,at:Double(i)*0.16) < 1, "no early shutter \(i)")
}
check(autoHold.update(center:Point(0.5,0.5),width:0.23,at:0.91) == 1,"auto shutter on stable silhouette")
check(autoHold.update(center:Point(0.5,0.5),width:0.23,at:0.91) == 0,"duplicate cannot trigger capture")
check(autoHold.update(center:Point(0.5,0.5),width:0.23,at:2) == 0,"stale contour resets auto shutter")
check(autoHold.update(center:Point(0.65,0.5),width:0.23,at:2.1) == 0,"translation cancels automatic capture")
check(autoHold.update(center:Point(0.65,0.5),width:0.35,at:2.2) == 0,"distance cancels automatic capture")
check(autoHold.update(center:nil,width:0.35,at:2.3) == 0,"loss of nail clears auto shutter")
let matchingArch = ArchContour.find(w:100,h:100) { x,y in
    let dx = x-50
    return y >= 43+dx*dx/43 ? 180 : 45
}
check(matchingArch != nil,"arched silhouette in the target")
check(ArchContour.find(w:100,h:100) { _,y in y > 45 ? 175 : 80 } == nil,"straight line cannot trigger arch")
check(ArchContour.find(w:100,h:100) { _,_ in 30 } == nil,"empty scene cannot trigger arch")
check(ArchContour.find(w:100,h:100) { x,y in y >= 16+(x-50)*(x-50)/43 ? 180 : 45 } == nil,
      "off-center silhouette cannot trigger arch")
try screenChecks()
try opticsChecks()
