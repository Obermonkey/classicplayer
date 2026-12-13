import SwiftUI

/// The front plate curves away at its outer edge (like the reference photo of 13.12.2026):
/// a wide, gently rounded edge rather than a tight radius, low contrast and smooth in the
/// corners (feedback 13.12.2026, reference photo of a grey front). The surface
/// darkens slowly towards the edge, a broad soft sheen runs just inside (stronger where the
/// light comes from, top left at rest; follows tilting via `LightSource`), and only the very
/// last millimetres fall into shadow.
/// Follows the rounded corners of the iPhone screen so the phone itself looks like the player.
struct BodyEdge: View {
    let tone: Double
    let light: LightSource

    /// Corner radius of the iPhone 13 mini display (close enough for other models).
    static let cornerRadius: CGFloat = 44

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Self.cornerRadius, style: .continuous)
        // Dark bodies need less darkening and more sheen to show the curve.
        let shade = tone > 0.5 ? 0.14 : 0.24

        ZStack {
            // Wide, slow fall-off: the plate turns away over a broad band. Never redraws.
            shape
                .strokeBorder(Color.black.opacity(shade), lineWidth: 110)
                .blur(radius: 60)

            // Only this layer follows the light.
            EdgeSheen(tone: tone, light: light)

            // Last bit of the edge in soft shadow.
            shape
                .strokeBorder(Color.black.opacity(shade * 0.6), lineWidth: 8)
                .blur(radius: 7)
        }
        .compositingGroup()
        .allowsHitTesting(false)
    }
}

/// Broad soft sheen on the rounded part of the edge: bright towards the light, faint again opposite.
private struct EdgeSheen: View {
    let tone: Double
    let light: LightSource

    var body: some View {
        let sheen = (tone > 0.5 ? 0.13 : 0.07) * light.intensity
        let points = light.gradientPoints(base: CGVector(dx: -1, dy: -1))
        RoundedRectangle(cornerRadius: BodyEdge.cornerRadius, style: .continuous)
            .inset(by: 18)
            .strokeBorder(
                LinearGradient(
                    stops: [
                        .init(color: .white.opacity(sheen), location: 0.0),
                        .init(color: .white.opacity(sheen * 0.4), location: 0.35),
                        .init(color: .white.opacity(0.0), location: 0.6),
                        .init(color: .white.opacity(sheen * 0.5), location: 1.0),
                    ],
                    startPoint: points.start, endPoint: points.end),
                lineWidth: 28)
            .blur(radius: 20)
            .drawingGroup()
    }
}
