import SwiftUI

// Normalized portrait coordinates match ShotStep.targets. The guide stays fixed as
// the phone moves. The white dots, not the outline, follow the live finger joints.
private struct HandOutline: Shape {
    let step: ShotStep
    func path(in rect: CGRect) -> Path {
        func p(_ x: Double,_ y: Double) -> CGPoint {
            CGPoint(x: rect.minX + (step.hand == 0 ? x : 1-x)*rect.width, y: rect.minY + y*rect.height)
        }
        var path = Path()
        func curve(_ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x: Double, _ y: Double) {
            path.addCurve(to:p(x,y), control1:p(x1,y1), control2:p(x2,y2))
        }
        if step.thumb {
            path.move(to:p(0.12,1.04))
            curve(0.15,0.87, 0.29,0.83, 0.325,0.665)
            curve(0.35,0.555, 0.325,0.443, 0.34,0.364)
            curve(0.354,0.275, 0.413,0.224, 0.50,0.224)
            curve(0.60,0.224, 0.662,0.289, 0.665,0.371)
            curve(0.671,0.496, 0.633,0.535, 0.674,0.658)
            curve(0.714,0.782, 0.84,0.858, 0.87,1.04)
        } else {
            path.move(to:p(0.308,1.04))
            curve(0.311,0.902, 0.237,0.831, 0.222,0.723)
            curve(0.205,0.605, 0.137,0.512, 0.111,0.397)
            curve(0.09,0.297, 0.212,0.268, 0.247,0.366)
            curve(0.28,0.45, 0.302,0.526, 0.324,0.54)
            curve(0.323,0.478, 0.298,0.355, 0.299,0.263)
            curve(0.298,0.15, 0.437,0.145, 0.45,0.255)
            curve(0.461,0.349, 0.466,0.49, 0.482,0.495)
            curve(0.49,0.438, 0.484,0.315, 0.49,0.219)
            curve(0.495,0.101, 0.657,0.11, 0.652,0.228)
            curve(0.647,0.329, 0.627,0.455, 0.642,0.5)
            curve(0.659,0.485, 0.687,0.334, 0.721,0.259)
            curve(0.762,0.164, 0.908,0.19, 0.869,0.303)
            curve(0.844,0.394, 0.798,0.532, 0.804,0.593)
            curve(0.813,0.682, 0.914,0.746, 1.04,0.72)
        }
        return path
    }
}

struct GuideOverlay: View {
    let step: ShotStep
    let result: GuideResult
    let cm: Int?
    let auto: Bool
    let progress: Double
    var aligned: Bool { result.prompt == .hold }
    let good = Color(red:0.22,green:1,blue:0.72)
    let waiting = Color(red:1,green:0.34,blue:0.30)
    var instruction: String {
        if aligned && !auto { return "Đã khớp · Bấm chụp" }
        if auto && progress > 0 { return "Giữ yên để tự chụp" }
        return result.prompt.text(step)
    }
    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let w = size.width, h = size.height
            ZStack {
                HandOutline(step:step)
                    .stroke(aligned ? good : waiting,style:StrokeStyle(lineWidth:2.6,lineCap:.round,lineJoin:.round))
                    .shadow(color:.black.opacity(0.9),radius:2)
                ForEach(step.targets,id:\.finger) { slot in
                    let matched = result.matched.contains(slot.finger)
                    let x = w*slot.center.x, y = h*slot.center.y
                    let boxWidth = w*slot.width, boxHeight = h*slot.height
                    RoundedRectangle(cornerRadius:boxWidth*0.37)
                        .stroke(matched ? good : .white,style:StrokeStyle(lineWidth:2.5,lineCap:.round, dash:matched ? [] : [6,4]))
                        .shadow(color:.black.opacity(0.95),radius:2)
                        .frame(width:boxWidth,height:boxHeight)
                        .rotationEffect(.degrees(angle(slot.finger)))
                        .position(x:x,y:y)
                    if matched {
                        Image(systemName:"checkmark.circle.fill").symbolRenderingMode(.palette)
                            .foregroundStyle(.black,good).font(.system(size:17,weight:.bold))
                            .shadow(radius:1).position(x:x,y:y-boxHeight/2-11)
                    } else if let location = result.locations[slot.finger], location.inside {
                        Circle().fill(.white).stroke(.black.opacity(0.75),lineWidth:1.5)
                            .frame(width:9,height:9)
                            .position(x:w*location.x,y:h*location.y)
                    }
                }
                VStack(spacing:0) {
                    HStack {
                        Label(cm.map { "\($0) cm" } ?? "– cm", systemImage:"ruler")
                            .monospacedDigit()
                        Spacer()
                        Text("\(result.matched.count)/\(step.fingers.count) khớp").monospacedDigit()
                    }
                    .font(.footnote.bold()).foregroundStyle(.white)
                    .padding(.horizontal,14).padding(.vertical,9)
                    .background(.black.opacity(0.65), in:Capsule())
                    Spacer()
                    if auto {
                        CaptureMeter(value:progress).padding(.horizontal,12).padding(.vertical,6)
                            .background(.black.opacity(0.65),in:Capsule()).padding(.bottom,8)
                    }
                    HStack(spacing:8) {
                        Image(systemName:result.prompt.symbol)
                            .font(.title3.bold()).foregroundStyle(aligned ? good : .white)
                        Text(instruction).font(.subheadline.bold()).multilineTextAlignment(.center)
                            .minimumScaleFactor(0.82).lineLimit(2)
                    }
                    .padding(.horizontal,13).padding(.vertical,11)
                    .foregroundStyle(.white).background(.black.opacity(0.8),in:Capsule())
                    .accessibilityElement(children:.combine)
                }.padding(12)
            }.frame(width:w,height:h)
        }.allowsHitTesting(false)
    }
    private func angle(_ finger: Int) -> Double {
        let left = [0.0,14,2,-3,-13]
        return left[finger] * (step.hand == 0 ? 1 : -1)
    }
}
