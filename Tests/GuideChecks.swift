import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

func cardGuideChecks() {
    let normal = CardLayout.framingZoom(fieldOfView:70,aspect:0.75,minimumFocusMM:70)
    let nearLimit = CardLayout.framingZoom(fieldOfView:70,aspect:0.75,minimumFocusMM:200)
    let distance = 125*nearLimit/(2*0.75*tan(70*Double.pi/360))
    check(abs(distance-230) < 0.01 && normal < nearLimit,"fit card beyond the lens focus limit")
    check(CardLayout.framingZoom(fieldOfView:70,aspect:0.75,minimumFocusMM:-1) == normal,"unknown focus distance fallback")
    check(CardLayout.framingZoom(fieldOfView:0,aspect:0.75,minimumFocusMM:150) == 1,"no magnification with unknown optics")
    check(CardLayout.framingZoom(fieldOfView:70,aspect:0.75,minimumFocusMM:500) == 2.25,"cap digital magnification")
    check(CardLayout.framingZoom(fieldOfView:30,aspect:0.75,minimumFocusMM:80) == 1,"avoid invalid sub-unit zoom")
    for left in [false,true] {
        let layout = CardLayout(left:left)
        let card = layout.corners
        let order = CardPlane.order(left:left)
        let nails = (0..<4).map(layout.center)
        let offset = nails.map { $0 + Point(-0.095,0) }
        let outside = CardObservation.inspect(layout,rectangles:[card],axes:[],masks:offset,at:0)
        check(outside.cue == .hand && outside.positions.isEmpty,"nails outside the visible guides cannot trigger capture")
        let tip = Point(nails[0].x,layout.fingerTop(0)+0.005)
        check(layout.contains(tip,at:0) && !layout.contains(tip+Point(0.06,0),at:0),"respect round tips of finger guides")
        check(!layout.contains(nails[1]+Point(0.08,0),at:1),"reject a center between adjacent guides")
        let axes = (0..<4).map { i in
            FingerAxis(finger:order[i],tip:nails[i]-Point(0,0.03),joint:nails[i]+Point(0,0.07))
        }
        func inspect(_ points: [Point], _ at: Double = 0, with hand: [FingerAxis]? = nil) -> CardObservation {
            CardObservation.inspect(layout,rectangles:[points],axes:hand ?? axes,at:at)
        }
        func shifted(_ x: Double, _ y: Double) -> [Point] { card.map { $0 + Point(x,y) } }
        func scaled(_ k: Double) -> [Point] { card.map { ($0-Point(0.5,0.22))*k+Point(0.5,0.22) } }
        check(inspect(card).ready && inspect(card).positions.count == 4,"centered hand and card")
        check(inspect([]).cue == .search && inspect(Array(card.prefix(3))).cue == .search,"no card and partial card")
        check(inspect(shifted(-0.09,0)).cue == .left && inspect(shifted(0.09,0)).cue == .right,"move phone horizontally")
        check(inspect(shifted(0,-0.06)).cue == .up && inspect(shifted(0,0.08)).cue == .down,"move phone vertically")
        check(inspect(scaled(0.75)).cue == .closer && inspect(scaled(1.2)).cue == .farther,"move phone nearer or farther")
        var tilted = card
        tilted[2].x -= 0.1
        check(inspect(tilted).cue == .level,"perspective gate")
        tilted[1].y += 0.09
        check(inspect(tilted).cue == .rotate,"rotation feedback")
        check(inspect(card,with:Array(axes.dropLast())).cue == .hand,"require four targets")
        let reversed = axes.map { FingerAxis(finger:5-$0.finger,tip:$0.tip,joint:$0.joint) }
        check(inspect(card,with:reversed).cue == .side,"hand mismatch")
        check(CardObservation.inspect(layout,rectangles:[card],axes:axes,multiple:true,at:0).cue == .multiple,"reject second hand")
        check(CardObservation.inspect(layout,rectangles:[card],axes:[],masks:nails,at:1).ready,"live mask recovery")
        check(!CardObservation.inspect(layout,rectangles:[card],axes:[],masks:Array(nails.dropFirst()),at:1).ready,"partial masks do not unlock")
        check(CardObservation.inspect(layout,rectangles:[shifted(0.09,0),card],axes:axes,at:0).corners == card,"prefer guide over distractor")
        for issue in [CardCue.light,.glare,.focus] {
            check(!CardObservation.inspect(layout,rectangles:[card],axes:axes,quality:issue,at:0).ready,"quality guard")
        }
        var hold = CardHold()
        for i in 0...7 {
            let t = Double(i)*0.2
            let fire = hold.update(inspect(card,t),now:t+0.05,automatic:true)
            check(fire == (i == 5),"one auto capture per stable sequence")
        }
        hold = CardHold()
        for i in 0...8 {
            let t = Double(i)*0.2
            check(!hold.update(inspect(card,t),now:t,automatic:false),"manual cannot auto fire")
        }
        _ = hold.update(inspect(card,2),now:2,automatic:true)
        _ = hold.update(inspect(card,2.4),now:2.4,automatic:true)
        check(hold.progress > 0,"hold ring moves")
        _ = hold.update(inspect(shifted(0.03,0),2.6),now:2.6,automatic:true)
        check(hold.progress == 0,"card motion clears hold")
        _ = hold.update(inspect(card,3.5),now:3.5,automatic:true)
        check(hold.progress == 0,"lost frames clear hold")
        _ = hold.update(inspect(card,3.7),now:4.5,automatic:true)
        check(hold.progress == 0,"stale samples blocked")
        _ = hold.update(inspect(card,5),now:5,automatic:true)
        var moving = axes
        moving[0].tip.x += 0.07
        _ = hold.update(inspect(card,5.2,with:moving),now:5.2,automatic:true)
        check(hold.progress == 0,"finger motion resets hold even on a fixed desk")
        for i in 0..<4 {
            let axis = axes[i]
            let crop = NailCrop(axis:axis,image:CGSize(width:1200,height:1600),span:360)!
            check((crop.global(crop.local(axis.tip))-axis.tip).length < 1e-8,"invert a close-up")
            let center = nails[i]
            func nail(_ scale: Double) -> Proposal {
                let d = Point(0.043*scale,0)
                let m = Marks(left:center-d,right:center+d,tip:axis.tip,base:axis.joint)
                return Proposal(marks:m,outline:[m.left,m.right],finger:axis.finger)
            }
            var items = [nail(1)]
            check(CardRefinement.merge(nail(1.04),into:&items,aspect:0.75) && items.count == 1,"refine agreeing mask")
            check(!CardRefinement.merge(nail(1.45),into:&items,aspect:0.75) && items.count == 1,"hold original on disagreement")
            items = []
            check(!CardRefinement.merge(nail(1),into:&items,aspect:0.75) && items.count == 1,"recover but review missing mask")
            let closeUp = NailCrop(center:center,image:CGSize(width:1200,height:1600),span:432)!
            let m = items[0].marks
            let patch = Proposal(marks:Marks(left:closeUp.local(m.left),right:closeUp.local(m.right),
                                  tip:closeUp.local(m.tip),base:closeUp.local(m.base)),outline:[],finger:nil)
            let restored = closeUp.restore(patch)
            items[0].finger = nil
            check(restored.finger == nil && CardRefinement.matches(items[0],restored,aspect:0.75), "unlabelled crop keeps identity unknown")
            check(!CardRefinement.merge(nail(1),into:&items,aspect:0.75) && items.count == 1,"avoid duplicate recovered nail")
        }
    }
}
