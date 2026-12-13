import SwiftUI

/// The front plate curves away at its outer edge (like the reference photo of 13.12.2026):
/// a wide, gently rounded edge rather than a tight radius (feedback 13.12.2026). The surface
/// darkens slowly towards the edge, a broad soft sheen runs just inside (stronger top left,
/// light comes from above), and only the very last millimetres fall into shadow.
/// Follows the rounded corners of the iPhone screen so the phone itself looks like the player.
struct BodyEdge: View {
    let tone: Double

    /// Corner radius of the iPhone 13 mini display (close enough for other models).
    private let cornerRadius: CGFloat = 44

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        // Dark bodies need less darkening and more sheen to show the curve.
        let shade = tone > 0.5 ? 0.22 : 0.35
        let sheen = tone > 0.5 ? 0.22 : 0.12

        ZStack {
            // Wide, slow fall-off: the plate turns away over a broad band.
            shape
                .strokeBorder(Color.black.opacity(shade), lineWidth: 70)
                .blur(radius: 38)

            // Broad soft sheen on the rounded part: bright top left, faint again bottom right.
            shape
                .inset(by: 12)
                .strokeBorder(
                    LinearGradient(
                        stops: [
                            .init(color: .white.opacity(sheen), location: 0.0),
                            .init(color: .white.opacity(sheen * 0.4), location: 0.35),
                            .init(color: .white.opacity(0.0), location: 0.6),
                            .init(color: .white.opacity(sheen * 0.5), location: 1.0),
                        ],
                        startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 16)
                .blur(radius: 12)

            // Last bit of the edge in soft shadow.
            shape
                .strokeBorder(Color.black.opacity(shade + 0.1), lineWidth: 6)
                .blur(radius: 4)
        }
        .compositingGroup()
        .allowsHitTesting(false)
    }
}
