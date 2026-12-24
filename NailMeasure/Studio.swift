import SwiftUI

// The look of the app in one place: one dark surface, one light button, one signal colour.
// Nothing here glows or fades between colours. A screen earns attention with its numbers.

extension Color {
    /// The surface every screen sits on.
    static let nailInk = Color(red: 0.067, green: 0.063, blue: 0.071)
    /// The signal colour: the two lines, a reading that is ready, a control that is on.
    static let nailMint = Color(red: 0.39, green: 0.95, blue: 0.75)
    /// Nail pinks, for drawings of a nail and never for controls.
    static let petal = Color(red: 1, green: 0.76, blue: 0.81)
    static let peach = Color(red: 1, green: 0.85, blue: 0.74)
}

struct StudioBackground: View {
    var body: some View { Color.nailInk.ignoresSafeArea() }
}

/// The one button that moves a screen on.
struct StudioButton: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduced
    @Environment(\.isEnabled) private var enabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.headline)
            .foregroundStyle(Color.nailInk)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Paper.page, in: Capsule())
            .opacity(enabled ? (configuration.isPressed ? 0.8 : 1) : 0.38)
            .scaleEffect(reduced || !configuration.isPressed ? 1 : 0.975)
            .animation(reduced ? nil : .easeOut(duration: 0.14), value: configuration.isPressed)
    }
}

/// A second choice beside it or under it.
struct QuietButton: ButtonStyle {
    @Environment(\.isEnabled) private var enabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(Color.white.opacity(configuration.isPressed ? 0.17 : 0.09), in: Capsule())
            .opacity(enabled ? 1 : 0.4)
    }
}
