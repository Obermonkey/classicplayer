import SwiftUI

/// Colors of the player body, screen and wheel. Own palette, no third-party assets.
/// The three body colors follow the classic finishes of the original generations
/// (anodized silver with a light wheel, graphite, black); names and drawings are our own.
struct PlayerTheme {
    enum Variant: String, CaseIterable {
        case graphite, silver, black

        var label: String {
            switch self {
            case .graphite: return "Graphit"
            case .silver: return "Silber"
            case .black: return "Schwarz"
            }
        }

        var theme: PlayerTheme {
            switch self {
            case .graphite: return .graphite
            case .silver: return .silver
            case .black: return .black
            }
        }
    }

    /// Front plate (anodized metal).
    let body: LinearGradient
    /// Base tone of the front plate, used for bevels and the gap around the wheel.
    let bodyTone: Double
    let wheel: Color
    let wheelLabel: Color
    let center: LinearGradient
    let centerPressed: LinearGradient
    let screenText: Color
    var highlight: LinearGradient
    var highlightText: Color

    /// Brushed, anodized metal: soft diagonal bands around a base tone.
    private static func metal(_ base: Double, spread: Double = 0.08) -> LinearGradient {
        LinearGradient(
            stops: [
                .init(color: Color(white: base + spread), location: 0.0),
                .init(color: Color(white: base - spread * 0.6), location: 0.35),
                .init(color: Color(white: base + spread * 0.3), location: 0.6),
                .init(color: Color(white: base - spread), location: 1.0),
            ],
            startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    private static func pressed(_ base: Double) -> LinearGradient {
        LinearGradient(colors: [Color(white: base - 0.10), Color(white: base - 0.16)],
                       startPoint: .top, endPoint: .bottom)
    }

    static let blueHighlight = LinearGradient(
        colors: [Color(red: 0.36, green: 0.62, blue: 0.95), Color(red: 0.16, green: 0.42, blue: 0.82)],
        startPoint: .top, endPoint: .bottom)

    /// Default (user feedback 12.12.2026): grey metallic body, dark wheel, metallic center button.
    static let graphite = PlayerTheme(
        body: metal(0.55),
        bodyTone: 0.55,
        wheel: Color(white: 0.09),
        wheelLabel: Color(white: 0.82),
        center: metal(0.55),
        centerPressed: pressed(0.55),
        screenText: Color(white: 0.08),
        highlight: blueHighlight,
        highlightText: .white
    )

    /// Light anodized silver with a white wheel and grey labels.
    static let silver = PlayerTheme(
        body: metal(0.80, spread: 0.07),
        bodyTone: 0.80,
        wheel: Color(white: 0.96),
        wheelLabel: Color(white: 0.62),
        center: metal(0.84, spread: 0.05),
        centerPressed: pressed(0.84),
        screenText: Color(white: 0.08),
        highlight: blueHighlight,
        highlightText: .white
    )

    /// Deep black anodized front, black wheel, light grey labels.
    static let black = PlayerTheme(
        body: metal(0.17, spread: 0.05),
        bodyTone: 0.17,
        wheel: Color(white: 0.05),
        wheelLabel: Color(white: 0.72),
        center: metal(0.16, spread: 0.05),
        centerPressed: pressed(0.22),
        screenText: Color(white: 0.08),
        highlight: blueHighlight,
        highlightText: .white
    )
}

/// Typeface of the whole display: angular grotesque, slightly wider letter spacing.
enum PlayerFontWeight {
    case regular, medium, bold

    var fontName: String {
        switch self {
        case .regular: return "HelveticaNeue"
        case .medium: return "HelveticaNeue-Medium"
        case .bold: return "HelveticaNeue-Bold"
        }
    }
}

extension View {
    func playerFont(_ size: CGFloat, _ weight: PlayerFontWeight = .bold) -> some View {
        font(.custom(weight.fontName, fixedSize: size))
            .tracking(size * 0.03)
    }
}
