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
