import SwiftUI

// One coordinate system for the displayed pixels, marker handles and loupe.
// Cropping above the fingers changes the viewport only, never the stored points.
struct CardViewport {
    let size: CGSize
    let top: Double
    var height: Double { size.height/(1-top) }
    func pixel(_ p: Point) -> CGPoint { CGPoint(x: p.x*size.width,y:(p.y-top)*height) }
    func point(_ p: CGPoint) -> Point { Point(p.x/size.width,top+p.y/height).clamped }
}

struct CardEditor: View {
    let photo: CardPhoto
    let top: Double
    let others: [[Point]]
    let count: Int
    @Binding var points: [Point]
    @Binding var selection: Int
    @State private var moving: Int?

    private func markerLayer(_ frame: CardViewport) -> some View {
        Canvas { ctx,_ in
            func trace(_ segment: [Point], active: Bool) {
                var path = Path()
                path.addLines(segment.map(frame.pixel))
                if segment.count == 4 { path.closeSubpath() }
                ctx.stroke(path,with:.color(.black.opacity(0.65)),lineWidth:4)
                ctx.stroke(path,with:.color(active ? .nailMint : .white.opacity(0.8)),lineWidth:2)
            }
            for segment in others where segment.count == 2 { trace(segment,active:false) }
            if points.count > 1 { trace(points,active:true) }
            for (i,p) in points.enumerated() {
                let v = frame.pixel(p)
                let color: Color = i == selection ? .yellow : .nailMint
                let circle = Path(ellipseIn: CGRect(x:v.x-7,y:v.y-7,width:14,height:14))
                ctx.stroke(circle,with:.color(.black.opacity(0.7)),lineWidth:4)
                ctx.stroke(circle,with:.color(color),lineWidth:2.5)
                ctx.fill(Path(ellipseIn:CGRect(x:v.x-1.5,y:v.y-1.5,width:3,height:3)),with:.color(color))
            }
        }
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 0)
            .onChanged { g in
                if moving == nil {
                    let start = g.startLocation
                    func distance(_ i: Int) -> Double {
                        let v = frame.pixel(points[i])
                        return hypot(v.x-start.x,v.y-start.y)
                    }
                    if points.count == count, let nearest = points.indices.min(by: { distance($0) < distance($1) }),
                       distance(nearest) < 16 { moving = nearest }
                    else { moving = min(selection,points.count) }
                }
                guard let i = moving, i < count else { return }
                let p = frame.point(g.location)
                if points.indices.contains(i) { points[i] = p }
                else if i == points.count { points.append(p) }
                selection = i
            }.onEnded { _ in
                moving = nil
                if points.count < count { selection = points.count }
            })
    }

    private func magnifier(_ p: Point, frame: CardViewport) -> some View {
        let v = frame.pixel(p)
        let d = min(104,frame.size.width*0.33,frame.size.height*0.55)
        return Image(uiImage: photo.image).resizable()
            .frame(width:frame.size.width,height:frame.height)
            .offset(x:(0.5-p.x)*frame.size.width,y:(0.5-p.y)*frame.height)
            .scaleEffect(3)
            .frame(width:d,height:d).background(.black).clipShape(Circle())
            .overlay { Circle().stroke(.white,lineWidth:2)
                Image(systemName:"plus").foregroundStyle(.yellow).shadow(color:.black,radius:1) }
            .shadow(radius:3)
            .position(x:v.x < frame.size.width/2 ? frame.size.width-d/2-6 : d/2+6,
                      y:v.y < frame.size.height/2 ? frame.size.height-d/2-6 : d/2+6)
            .allowsHitTesting(false).accessibilityHidden(true)
    }

    var body: some View {
        GeometryReader { proxy in
            let frame = CardViewport(size:proxy.size,top:top)
            ZStack {
                Image(uiImage:photo.image).resizable()
                    .frame(width:proxy.size.width,height:frame.height)
                    .position(x:proxy.size.width/2,y:frame.height*(0.5-top))
                markerLayer(frame)
                if let i = moving, points.indices.contains(i) { magnifier(points[i],frame:frame) }
            }
            .frame(width:proxy.size.width,height:proxy.size.height)
            .clipped().contentShape(Rectangle())
        }
        .aspectRatio(photo.aspect/(1-top),contentMode:.fit)
        .clipShape(RoundedRectangle(cornerRadius:12))
        .accessibilityElement(children:.ignore)
        .accessibilityLabel(count == 4 ? "Bốn góc thẻ" : "Hai mép móng")
        .accessibilityIdentifier("cardImage")
    }
}

enum Polish: String, CaseIterable {
    case natural = "Mộc", ruby = "Đỏ rượu", rose = "Hồng đào", cocoa = "Ca cao", lilac = "Tím khói", lake = "Xanh ngọc"
    var color: Color {
        let rgb: (Double,Double,Double)
        switch self {
        case .natural: rgb = (0.22,0.22,0.24)
        case .ruby: rgb = (0.68,0.022,0.12)
        case .rose: rgb = (1,0.48,0.55)
        case .cocoa: rgb = (0.44,0.22,0.15)
        case .lilac: rgb = (0.56,0.46,0.84)
        case .lake: rgb = (0.04,0.49,0.48)
        }
        return Color(red:rgb.0,green:rgb.1,blue:rgb.2)
    }
}

struct PolishPreview: View {
    let photo: CardPhoto
    let top: Double
    let segments: [[Point]]
    let suggestions: [Proposal?]
    let shade: Polish
    let strength: Double
    let stretch: Double

    var body: some View {
        GeometryReader { proxy in
            let v = CardViewport(size:proxy.size,top:top)
            ZStack {
                Image(uiImage:photo.image).resizable()
                    .frame(width:proxy.size.width,height:v.height)
                    .position(x:proxy.size.width/2,y:v.height*(0.5-top))
                if shade != .natural {
                    Canvas { ctx,_ in
                        for i in segments.indices where segments[i].count == 2 {
                            let l = v.pixel(segments[i][0]), r = v.pixel(segments[i][1])
                            let w = hypot(r.x-l.x,r.y-l.y)
                            guard w > 0 else { continue }
                            var layer = ctx
                            layer.translateBy(x:(l.x+r.x)/2,y:(l.y+r.y)/2)
                            layer.rotate(by:.radians(atan2(r.y-l.y,r.x-l.x)))
                            layer.scaleBy(x:1,y:stretch)
                            let path = shape(suggestions[i],width:w,viewport:v)
                            layer.clip(to:path)
                            layer.opacity = strength
                            layer.fill(path,with:.color(shade.color))
                            let sheen = Gradient(stops: [.init(color:.black.opacity(0.26),location:0),
                                .init(color:.white.opacity(0.32),location:0.22),
                                .init(color:.clear,location:0.42),.init(color:.black.opacity(0.17),location:1)])
                            layer.fill(path,with:.linearGradient(sheen,startPoint:CGPoint(x:-w/2,y:0),endPoint:CGPoint(x:w/2,y:0)))
                        }
                    }
                }
            }
            .frame(width:proxy.size.width,height:proxy.size.height).clipped()
        }
        .aspectRatio(photo.aspect/(1-top),contentMode:.fit)
        .clipShape(RoundedRectangle(cornerRadius:16))
        .accessibilityElement(children:.ignore).accessibilityLabel("Màu thử \(shade.rawValue)")
    }

    // Transfer the segmented contour to the edited endpoints using a similarity
    // transform. Manual-only marks get a visibly labelled rounded approximation.
    private func shape(_ proposal: Proposal?, width: Double, viewport v: CardViewport) -> Path {
        let fallback = Path(roundedRect:CGRect(x:-width/2,y:-width*0.63,width:width,height:1.26*width),
                            cornerRadius:width*0.38)
        guard let p = proposal, p.outline.count > 5 else { return fallback }
        let a = v.pixel(p.marks.left), b = v.pixel(p.marks.right)
        let dx = b.x-a.x, dy = b.y-a.y
        let norm = dx*dx+dy*dy
        guard norm > 0 else { return fallback }
        var path = Path()
        path.addLines(p.outline.map { point in
            let pixel = v.pixel(point)
            let x = pixel.x-(a.x+b.x)/2, y = pixel.y-(a.y+b.y)/2
            return CGPoint(x: (x*dx+y*dy)*width/norm,y:(y*dx-x*dy)*width/norm)
        })
        path.closeSubpath()
        return path
    }
}
