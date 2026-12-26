import SwiftUI

// What the measuring and camera screens have in common, so that one finger, one frame and one
// progress strip look and behave the same wherever they appear.

struct CaptureMeter: View {
    let value: Double
    @Environment(\.accessibilityReduceMotion) private var reduced
    var body: some View {
        HStack(spacing:10) {
            GeometryReader { proxy in
                Capsule().fill(Color.white.opacity(0.24)).overlay(alignment:.leading) {
                    Capsule().fill(Color.nailMint).frame(width:proxy.size.width*min(1,max(0,value)))
                }
            }.frame(height:7)
            Text("\(Int(value*100))%").monospacedDigit().font(.footnote.bold()).foregroundStyle(.white)
                .lineLimit(1).fixedSize()
        }.animation(reduced ? nil : .easeOut(duration:0.14),value:value)
            .accessibilityElement(children:.combine).accessibilityLabel("Tự chụp").accessibilityValue("\(Int(value*100))%")
    }
}

/// The finger in hand, drawn and named the same way on every capture screen.
struct FingerBanner: View {
    let target: Int
    let note: String
    var body: some View {
        HStack(spacing:10) {
            Manicure(hand:target/5,fingers:[target%5]).frame(width:56,height:66).accessibilityHidden(true)
            VStack(alignment:.leading,spacing:4) {
                Text(NailTarget.all[target].title).font(.system(.title3,weight:.semibold))
                    .fixedSize(horizontal:false,vertical:true)
                if !note.isEmpty {
                    Text(note).font(.subheadline.weight(.medium)).foregroundStyle(.secondary).monospacedDigit()
                }
            }.multilineTextAlignment(.leading)
        }.accessibilityElement(children:.combine).accessibilityAddTraits(.isHeader)
    }
}

/// A round glass control in the top corners.
struct RoundGlyph: View {
    let name: String
    var body: some View {
        Image(systemName:name).font(.system(size:18,weight:.medium)).foregroundStyle(.white)
            .contentTransition(.symbolEffect(.replace))
            .frame(width:46,height:46).studioGlass(in:Circle(),interactive:true)
    }
}

/// A reading at a glance: the marker sits on the bright band while the phone is where it should be.
struct GaugeChip: View {
    let text: String
    // Lets the digits roll from the old value to the new one.
    let value: Double
    // Marker and bright band along the track, from 0 to 1. No track while the value is unknown.
    let place: Double?
    let band: ClosedRange<Double>
    let good: Bool
    @Environment(\.accessibilityReduceMotion) private var reduced
    var body: some View {
        let track = 54.0
        HStack(spacing:9) {
            Text(text).font(.subheadline.weight(.medium)).monospacedDigit()
                .contentTransition(.numericText(value:value))
            if let place {
                Capsule().fill(.white.opacity(0.22)).frame(width:track,height:5)
                    .overlay(alignment:.leading) {
                        Capsule().fill(.white.opacity(0.6))
                            .frame(width:track*(band.upperBound-band.lowerBound),height:5)
                            .offset(x:track*band.lowerBound)
                    }
                    .overlay(alignment:.leading) {
                        Circle().fill(good ? Color.white : Color.orange)
                            .frame(width:10,height:10).offset(x:track*min(1,max(0,place))-5)
                    }
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal,12).padding(.vertical,7)
        .animation(reduced ? nil : .snappy(duration:0.25),value:value)
    }
}

extension View {
    /// The frame around a camera picture. Its border turns to the signal colour once the app has what it needs.
    func viewfinderFrame(_ side: CGFloat, lit: Bool) -> some View {
        frame(width:side,height:side)
            .clipShape(RoundedRectangle(cornerRadius:26,style:.continuous))
            .overlay {
                RoundedRectangle(cornerRadius:26,style:.continuous)
                    .strokeBorder(lit ? Color.nailMint : .white.opacity(0.28),lineWidth:lit ? 3 : 1)
                    .allowsHitTesting(false)
            }
    }
}
