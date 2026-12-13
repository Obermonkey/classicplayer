import SwiftUI

/// The front plate curves away at its outer edge (like the reference photo of 13.12.2026):
/// the surface darkens towards the edge, a soft rim just inside catches the light
/// (stronger top left, light comes from above), and the outermost line falls into shadow.
/// Follows the rounded corners of the iPhone screen so the phone itself looks like the player.
struct BodyEdge: View {
    let tone: Double

    /// Corner radius of the iPhone 13 mini display (close enough for other models).
    private let cornerRadius: CGFloat = 44

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        // Dark bodies need less darkening and more sheen to show the curve.
        let shade = tone > 0.5 ? 0.30 : 0.45
        let sheen = tone > 0.5 ? 0.30 : 0.16

        ZStack {
            // Surface turning away from the viewer: darker towards the edge.
            shape
                .strokeBorder(Color.black.opacity(shade), lineWidth: 26)
                .blur(radius: 16)

            // Rounded rim catching the light: bright top left, fading, faint again bottom right.
            shape
                .inset(by: 5)
                .strokeBorder(
                    LinearGradient(
                        stops: [
                            .init(color: .white.opacity(sheen), location: 0.0),
                            .init(color: .white.opacity(sheen * 0.35), location: 0.35),
                            .init(color: .white.opacity(0.0), location: 0.6),
                            .init(color: .white.opacity(sheen * 0.45), location: 1.0),
                        ],
                        startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 4)
                .blur(radius: 3)

            // Outermost edge in shadow.
            shape
                .strokeBorder(Color.black.opacity(shade + 0.15), lineWidth: 2)
                .blur(radius: 1)
        }
        .compositingGroup()
        .allowsHitTesting(false)
    }
}
