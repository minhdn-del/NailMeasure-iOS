import Foundation

func cardChecks() throws {
    let engine = try NailSizingEngine.load(Data(contentsOf: URL(fileURLWithPath: "NailMeasure/nail_size_charts.json")))
    let template = [Point(0,0),Point(85.6,0),Point(85.6,53.98),Point(0,53.98)]
    for tilt in [-0.02, 0, 0.02] {
        func project(_ p: Point) -> Point {
            let k = 1 + tilt*(p.x/85.6 + p.y/53.98)
            return Point((p.x+16)/120/k, (p.y+8)/160/k)
        }
        let quad = template.map(project)
        guard let plane = CardPlane(quad, aspect: 0.75) else { fatalError("valid ID-1") }
        for (i,p) in quad.enumerated() {
            check((plane.millimeters(p)!-template[i]).length < 1e-6, "four calibrated corners")
        }
        let widths = [9.0,10,12,11]
        let segments = widths.enumerated().map { i,w -> [Point] in
            let x = 20.0*Double(i) + 7
            return [project(Point(x,80)),project(Point(x+w,80))]
        }
        let spans = plane.widths(segments)!
        check(zip(spans,widths).allSatisfy { equal($0,$1) }, "projective lengths beyond the card")
        check(equal(plane.span([project(Point(10,82)),project(Point(22,87))])!,13), "oblique nail span")
        check(plane.span([project(Point(0,10)),project(Point(10,10))]) == nil, "card surface not a finger")
        check(plane.span([project(Point(5,70)),project(Point(5,85))]) == nil, "reject length axis")
        check(plane.span([project(Point(6,70)),project(Point(34,70))]) == nil, "reject scale error")
        check(plane.span([Point(.nan,0),Point(0,1)]) == nil, "reject invalid point")
        check(plane.widths(Array(segments.dropLast())) == nil, "missing nail does not produce report")
        check(plane.widths(Array(segments.reversed())) == nil, "no swapped labels")
        check(plane.widths(Array(repeating:segments[0],count:4)) == nil, "do not count a finger twice")
        check(CardPlane([],aspect: 0.75) == nil && CardPlane(Array(quad.reversed()),aspect: 0.75) == nil, "order matters")
        check(CardPlane([quad[0],quad[0],quad[1],quad[2]],aspect: 0.75) == nil, "degenerate card")
        check(CardPlane(quad,aspect: 1.25) == nil, "wrong proportions")
        check(CardPlane(quad.map { $0*0.2 },aspect: 0.75) == nil, "tiny reference")
        var regions = segments.map { s in
            Proposal(marks: Marks(left: s[0],right: s[1],tip: s[0],base: s[1]), outline: [], finger: nil)
        }
        check(plane.suggestions(regions,left: true).compactMap { $0 }.count == 4, "four unlabelled regions")
        regions.removeLast()
        check(plane.suggestions(regions,left: true).allSatisfy { $0 == nil }, "no guessed labels for partial set")
        regions[0].finger = 4
        check(plane.suggestions(regions,left: true)[0]?.finger == 4, "left hand order")
        check(plane.suggestions(regions,left: false)[3]?.finger == 4, "right hand order")
        regions[1].finger = 4
        check(plane.suggestions(regions,left: true).allSatisfy { $0 == nil }, "duplicate masks")
    }
    let id = UUID()
    func make(_ left: Bool, thumb: CardThumb? = nil) -> CardRecord {
        CardRecord(id: id,left: left,widths: [9,10,12,11],thumb: thumb,arch: .normal,shade: nil,engine: engine,simulated: true)!
    }
    let a = make(true), b = make(false)
    check(a.rows.first?.flat == 11 && b.rows.first?.flat == 9, "map four fingers in anatomical order")
    check(a.rows.count == 4 && a.set == nil, "no invented thumb or set")
    check(equal(a.rows[0].arc,11*1.14), "no double parallax")
    let full = make(true,thumb: CardThumb(opening: 14, eye: EyeReading(mm: 300, origin: .camera)))
    check(full.rows.count == 5 && equal(full.rows[0].flat,14*287/300), "correct screen thumb only")
    check(Array(full.rows.dropFirst()).map(\.arc) == a.rows.map(\.arc), "thumb does not affect card plane")
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: file) }
    let store = CardStore(file: file)
    try store.save(a)
    try store.save(full)
    let saved = try store.load()
    check(saved.count == 1 && saved[0].rows.count == 5, "idempotent card save")
    let raw = try String(contentsOf: file, encoding: .utf8)
    check(!raw.contains("image") && !raw.contains("points") && !raw.contains("eye"), "save only results")
    try Data("bad".utf8).write(to: file)
    do { try store.save(a); fatalError("overwrote invalid file") } catch {}
    let unchanged = try String(contentsOf: file, encoding: .utf8)
    check(unchanged == "bad", "protect prior history")
}
