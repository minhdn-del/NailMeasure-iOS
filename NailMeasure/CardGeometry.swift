import Foundation

// All user points are fractions of the upright, uncropped image. The reference
// plane is an ID-1 card in landscape, with fingers pointing toward its long edge.
struct CardPlane {
    static let width = 85.60, height = 53.98
    private let origin, axisX, axisY: Point
    private let g, h: Double

    private static func cross(_ a: Point, _ b: Point) -> Double { a.x*b.y - a.y*b.x }

    // Top left, top right, bottom right, bottom left. Reject severe perspective:
    // we need to extrapolate past the card, where corner error grows quickly.
    init?(_ p: [Point], aspect: Double) {
        guard p.count == 4, p.allSatisfy({ $0.inside }), (0.35...2.5).contains(aspect) else { return nil }
        let edges = (0..<4).map { i -> Point in
            let v = p[(i+1)%4] - p[i]
            return Point(v.x*aspect, v.y)
        }
        let w = (edges[0].length + edges[2].length)/2
        let height = (edges[1].length + edges[3].length)/2
        guard w > 0.28*aspect, height > 0.10, w/height > 1.46, w/height < 1.72,
              edges[0].x > w*0.86, edges[1].y > height*0.86,
              abs(edges[0].length-edges[2].length) < w*0.09,
              abs(edges[1].length-edges[3].length) < height*0.09 else { return nil }
        for i in 0..<4 {
            let u = edges[i], v = edges[(i+1)%4]
            guard Self.cross(u, v) > 0.98*u.length*v.length else { return nil }
        }

        // Forward homography from the unit square. Solve the two projective
        // terms at the far corner. Evaluate its inverse at each nail endpoint.
        let a = p[1]-p[2], b = p[3]-p[2], delta = p[0]-p[1]+p[2]-p[3]
        let det = Self.cross(a,b)
        guard abs(det) > 1e-8 else { return nil }
        g = Self.cross(delta,b)/det
        h = Self.cross(a,delta)/det
        origin = p[0]
        axisX = p[1]*(1+g)-p[0]
        axisY = p[3]*(1+h)-p[0]
    }

    func millimeters(_ p: Point) -> Point? {
        guard p.inside else { return nil }
        let a = axisX - p*g, b = axisY - p*h, q = p-origin
        let det = Self.cross(a,b)
        guard det > 1e-8 else { return nil }
        let x = Self.cross(q,b)/det, y = Self.cross(a,q)/det
        guard (-0.55...1.55).contains(x), (-0.1...3.2).contains(y),
              (0.83...1.18).contains(1 + g*x + h*y) else { return nil }
        return Point(x*Self.width,y*Self.height)
    }

    // This value is already in the card plane. Never apply the screen-eye correction.
    func span(_ edges: [Point]) -> Double? {
        guard edges.count == 2, let l = millimeters(edges[0]), let r = millimeters(edges[1]),
              min(l.y,r.y) > Self.height, r.x > l.x else { return nil }
        let across = r-l
        guard (5...22).contains(across.length), abs(across.y) < across.x*0.85 else { return nil }
        return across.length
    }

    func widths(_ segments: [[Point]]) -> [Double]? {
        guard segments.count == 4 else { return nil }
        let widths = segments.compactMap(span)
        guard widths.count == 4 else { return nil }
        for i in 1..<4 {
            guard let prev = millimeters(segments[i-1][1]), let next = millimeters(segments[i][0]),
                  next.x > prev.x - min(widths[i-1], widths[i])*0.18 else { return nil }
        }
        return widths
    }

    // A partial set without labels cannot tell us which finger is missing.
    // Never shift an otherwise plausible mask into the next finger's slot.
    func suggestions(_ regions: [Proposal], left: Bool) -> [Proposal?] {
        let candidates = regions.filter { p in
            p.finger != 0 && span([p.marks.left, p.marks.right]) != nil
        }.sorted { $0.marks.center.x < $1.marks.center.x }
        let order = Self.order(left: left)
        if candidates.count == 4,
           widths(candidates.map { [$0.marks.left, $0.marks.right] }) != nil,
           zip(candidates,order).allSatisfy({ $0.0.finger == nil || $0.0.finger == $0.1 }) {
            return candidates.map { Optional($0) }
        }
        return order.map { finger in
            let matches = candidates.filter { $0.finger == finger }
            return matches.count == 1 ? matches.first : nil
        }
    }

    static func order(left: Bool) -> [Int] { left ? [4,3,2,1] : [1,2,3,4] }
}

struct CardThumb {
    let opening: Double
    let eye: EyeReading
}

struct CardRecord: Identifiable, Codable {
    struct Row: Codable {
        let finger: Int
        let flat, arc: Double
        let code: String?
        let review: Bool
    }
    let id: UUID
    let date: Date
    let left: Bool
    let arch: Arch
    let chart: String
    let buffer: Double
    let rows: [Row]
    let set: String?
    let shade: String?
    let simulated: Bool

    init?(id: UUID, left: Bool, widths: [Double], thumb: CardThumb?, arch: Arch,
          shade: String?, engine: NailSizingEngine, simulated: Bool) {
        guard widths.count == 4, widths.allSatisfy({ (5...22).contains($0) }),
              let k = engine.curvature[arch.rawValue] else { return nil }
        var flat = Dictionary(uniqueKeysWithValues: zip(CardPlane.order(left: left), widths))
        if let thumb {
            guard thumb.eye.valid, let e = engine.estimate(screen: thumb.opening, finger: 0, arch: arch, eye: thumb.eye)
            else { return nil }
            flat[0] = e.flat
        }
        var arcs = [Int: Double]()
        for (i,w) in flat { arcs[i] = w * engine.fingers[i].factor * k }
        let flags = NailSizingEngine.review(arcs)
        self.rows = flat.keys.sorted().compactMap { i -> Row? in
            guard let arc = arcs[i], let width = flat[i] else { return nil }
            let rule = engine.fingers[i]
            let code = engine.chart.size(arc: arc)
            let near = [-0.1,0.1].contains { engine.chart.size(arc: (width+$0)*rule.factor*k) != code }
            let review = near || flags.contains(i) || !(rule.min...rule.max).contains(arc) || code == nil
            return Row(finger: i, flat: width, arc: arc, code: code, review: review)
        }
        self.id = id
        date = Date()
        self.left = left
        self.arch = arch
        self.shade = shade
        self.simulated = simulated
        chart = engine.chart.name
        buffer = engine.chart.buffer
        set = engine.chart.set(for: rows.map(\.code))
    }

    var valid: Bool {
        let fingers = rows.map(\.finger)
        return (fingers == [1,2,3,4] || fingers == [0,1,2,3,4]) &&
            rows.allSatisfy { (0...22).contains($0.flat) && $0.flat > 0 && $0.arc > 0 && $0.arc.isFinite }
    }
}

// No photo, landmarks, card details or face data in this store.
struct CardStore {
    var file = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("card-sessions.json")

    func load() throws -> [CardRecord] {
        guard FileManager.default.fileExists(atPath: file.path) else { return [] }
        let records = try JSONDecoder().decode([CardRecord].self, from: Data(contentsOf: file))
        guard records.allSatisfy(\.valid) else { throw CocoaError(.fileReadCorruptFile) }
        return records
    }

    func save(_ record: CardRecord) throws {
        guard record.valid else { throw CocoaError(.fileWriteUnknown) }
        var records = try load()
        records.removeAll { $0.id == record.id }
        records.insert(record, at: 0)
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(records).write(to: file, options: [.atomic, .completeFileProtection])
    }
}
