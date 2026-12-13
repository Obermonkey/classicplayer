import SwiftUI

/// The display set into the front plate: a rounded bevel that curves from the plate
/// down into the recess, a black glass border, the LCD with slightly rounded corners,
/// a soft inner shadow (the LCD sits deeper than the glass) and a faint glass sheen.
/// Light comes from the top, so surfaces facing down are darker and facing up lighter.
struct DisplayWindow<Content: View>: View {
    let screenSize: CGSize
    let theme: PlayerTheme
    let light: LightSource
    @ViewBuilder let content: Content

    /// Black glass border around the LCD.
    static var glass: CGFloat { 4 }
    /// Width of the bevel between front plate and glass.
    static var bevel: CGFloat { 4 }
    /// Total extra size on each side.
    static var inset: CGFloat { glass + bevel }

    private let screenRadius: CGFloat = 3

    var body: some View {
        let glassRadius = screenRadius + Self.glass
        let outerRadius = glassRadius + Self.bevel
        let tone = theme.bodyTone

        ZStack {
            // Bevel: the plate rolls into the recess. Top edge faces away from the light.
            RoundedRectangle(cornerRadius: outerRadius, style: .continuous)
                .fill(LinearGradient(
                    stops: [
                        .init(color: Color(white: tone * 0.45), location: 0.0),
                        .init(color: Color(white: tone * 0.75), location: 0.12),
                        .init(color: Color(white: tone * 0.95), location: 0.5),
                        .init(color: Color(white: min(tone + 0.18, 0.97)), location: 0.9),
                        .init(color: Color(white: min(tone + 0.28, 1.0)), location: 1.0),
                    ],
                    startPoint: .top, endPoint: .bottom))
                // Soft transition from the flat plate into the curve.
                .overlay(
                    RoundedRectangle(cornerRadius: outerRadius, style: .continuous)
                        .stroke(theme.body, lineWidth: 1.5)
                        .blur(radius: 0.8)
                )
                // Side walls: slightly darker left, slightly lighter right.
                .overlay(
                    RoundedRectangle(cornerRadius: outerRadius, style: .continuous)
                        .fill(LinearGradient(colors: [.black.opacity(0.10), .clear, .white.opacity(0.06)],
                                             startPoint: .leading, endPoint: .trailing))
                )

            // Black glass border.
            RoundedRectangle(cornerRadius: glassRadius, style: .continuous)
                .fill(LinearGradient(colors: [Color(white: 0.02), Color(white: 0.09)],
                                     startPoint: .top, endPoint: .bottom))
                .overlay(
                    // Contact shadow where bevel meets glass.
                    RoundedRectangle(cornerRadius: glassRadius, style: .continuous)
                        .stroke(Color.black.opacity(0.8), lineWidth: 1)
                )
                .padding(Self.bevel)

            // LCD.
            content
                .frame(width: screenSize.width, height: screenSize.height)
                .clipShape(RoundedRectangle(cornerRadius: screenRadius, style: .continuous))
                .overlay(innerShadow)
                .padding(Self.inset)

            // Glass sheen over border and LCD (follows the light when tilting).
            GlassSheen(cornerRadius: glassRadius, light: light)
                .padding(Self.bevel)
                .allowsHitTesting(false)
        }
        .frame(width: screenSize.width + 2 * Self.inset, height: screenSize.height + 2 * Self.inset)
        // The plate below the window catches a little light.
        .shadow(color: .white.opacity(tone > 0.5 ? 0.25 : 0.10), radius: 0.5, y: 1)
    }

    /// The LCD sits a bit deeper than the glass: shadow along the top and left edge.
    private var innerShadow: some View {
        let shape = RoundedRectangle(cornerRadius: screenRadius, style: .continuous)
        return shape
            .stroke(Color.black.opacity(0.55), lineWidth: 4)
            .blur(radius: 2.5)
            .offset(x: 0.5, y: 1.5)
            .clipShape(shape)
            .allowsHitTesting(false)
    }
}

/// Faint reflection on the display glass with a soft edge halfway across.
/// Its own view so that only this layer redraws when the light moves.
private struct GlassSheen: View {
    let cornerRadius: CGFloat
    let light: LightSource

    var body: some View {
        let strength = light.intensity
        let points = light.gradientPoints(base: CGVector(dx: -1, dy: -1), amount: 0.25)
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(LinearGradient(
                stops: [
                    .init(color: .white.opacity(0.10 * strength), location: 0.0),
                    .init(color: .white.opacity(0.04 * strength), location: 0.42),
                    .init(color: .white.opacity(0.0), location: 0.43),
                    .init(color: .white.opacity(0.0), location: 1.0),
                ],
                startPoint: points.start, endPoint: points.end))
    }
}
