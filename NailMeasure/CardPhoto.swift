import SwiftUI
import Vision
import ImageIO

struct CardPhoto {
    let image: UIImage
    let corners: [Point]
    let proposals: [Proposal]
    let simulated: Bool
    var verified = Set<Int>()
    var warnings = [Int:ScanHint]()
    var multiple = false
    var aspect: Double { image.size.width/image.size.height }

    static func fromLibrary(_ data: Data) -> CardPhoto? {
        let options: [CFString:Any] = [kCGImageSourceThumbnailMaxPixelSize: 2048,
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true]
        guard let source = CGImageSourceCreateWithData(data as CFData,nil),
              let cg = CGImageSourceCreateThumbnailAtIndex(source,0,options as CFDictionary) else { return nil }
        return analyze(cg)
    }

    static func fromCamera(_ input: UIImage) -> CardPhoto? {
        let length = max(input.size.width,input.size.height)
        guard length > 0 else { return nil }
        let ratio = min(1,2048/length)
        let size = CGSize(width: input.size.width*ratio, height: input.size.height*ratio)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        // UIImage.draw bakes rotation and mirroring into one upright pixel grid.
        let image = UIGraphicsImageRenderer(size: size,format: format).image { _ in
            input.draw(in: CGRect(origin: .zero,size: size))
        }
        guard let cg = image.cgImage else { return nil }
        return analyze(cg)
    }

    static func analyze(_ cg: CGImage) -> CardPhoto? {
        let aspect = Double(cg.width)/Double(cg.height)
        guard (0.35...2.5).contains(aspect), min(cg.width,cg.height) >= 480 else { return nil }
        return CardVision.still(cg,aspect:aspect)
    }
}

// The layout diagram and the synthetic UI test use the same geometry.
struct CardDiagram: View {
    let left: Bool
    static let corners = CardLayout(left:true).corners

    static func plate(_ i: Int, left: Bool) -> CGRect { CardLayout(left:left).plate(i) }

    var body: some View {
        Canvas { c,size in
            let w = size.width, h = size.height
            let a = Self.corners[0], b = Self.corners[2]
            let card = CGRect(x: w*a.x,y: h*a.y,width: w*(b.x-a.x),height: h*(b.y-a.y))
            let fill = Gradient(colors: [Color(red: 0.80,green: 1,blue: 0.92),Color(red: 0.39,green: 0.78,blue: 0.71)])
            c.fill(Path(roundedRect: card,cornerRadius: w*0.024), with: .linearGradient(fill,
                startPoint: card.origin, endPoint: CGPoint(x:card.maxX,y:card.maxY)))
            c.draw(Text("85,60 × 53,98 mm").font(.system(size: w*0.052,weight: .semibold,design: .rounded))
                .foregroundColor(.nailInk), at: CGPoint(x:card.midX,y:card.midY))
            for i in 0..<4 {
                let r = Self.plate(i,left: left)
                let nail = CGRect(x: r.minX*w,y: r.minY*h,width: r.width*w,height: r.height*h)
                let width = nail.width + w*0.075
                let finger = CGRect(x: nail.midX-width/2,y: nail.minY-w*0.028,width: width,height: h*0.63)
                let skin = Gradient(colors: [Color(red: 0.95,green: 0.72,blue: 0.62),
                                             Color(red: 0.59,green: 0.32,blue: 0.29)])
                c.fill(Path(roundedRect: finger,cornerRadius: width*0.49),
                    with: .linearGradient(skin,startPoint: finger.origin,endPoint: CGPoint(x:finger.midX,y:h)))
                let path = Path(roundedRect: nail,cornerRadius: nail.width*0.38)
                c.fill(path,with:.color(Color(red: 0.98,green: 0.79,blue: 0.76)))
                c.stroke(path,with:.color(.white.opacity(0.48)),lineWidth: w*0.003)
                let light = CGRect(x:nail.minX+w*0.014,y:nail.minY+h*0.017,width:w*0.008,height:nail.height*0.4)
                c.fill(Path(roundedRect:light,cornerRadius:w*0.004),with:.color(.white.opacity(0.65)))
            }
        }
        .background(Color(red:0.10,green:0.13,blue:0.15))
        .aspectRatio(0.75,contentMode:.fit).clipped().accessibilityHidden(true)
    }

    #if targetEnvironment(simulator)
    @MainActor static func fixture(left: Bool, matched: Bool = false) -> CardPhoto? {
        let render = ImageRenderer(content: CardDiagram(left: left).frame(width: 750,height: 1000))
        guard let image = render.uiImage else { return nil }
        let regions = (0..<4).map { i -> Proposal in
            let r = plate(i,left: left)
            let m = Marks(left: Point(r.minX,r.midY),right: Point(r.maxX,r.midY),
                          tip: Point(r.midX,r.minY),base: Point(r.midX,r.maxY))
            let shape = (0..<64).map { j -> Point in
                let angle = Double(j)*Double.pi/32
                let x = cos(angle), y = sin(angle)
                return Point(r.midX+r.width*0.5*x/pow(max(abs(x),0.001),0.28),
                             r.midY+r.height*0.5*y/pow(max(abs(y),0.001),0.28))
            }
            return Proposal(marks:m,outline:shape,finger:CardPlane.order(left:left)[i])
        }
        return CardPhoto(image:image,corners:corners,proposals:regions,simulated:true,verified:matched ? Set(1...4) : [])
    }
    #endif
}
