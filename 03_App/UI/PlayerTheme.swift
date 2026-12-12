import SwiftUI

/// Colors of the player body, screen and wheel. Own palette, no third-party assets.
struct PlayerTheme {
    let name: String
    let body: LinearGradient
    let wheel: Color
    let wheelEdge: Color
    let wheelLabel: Color
    let center: LinearGradient
    let centerPressed: LinearGradient
    let screenBackground: Color
    let screenText: Color
    let header: LinearGradient
    let headerText: Color
    let highlight: LinearGradient
    let highlightText: Color

    private static let metal = LinearGradient(
        stops: [
            .init(color: Color(white: 0.66), location: 0.0),
            .init(color: Color(white: 0.52), location: 0.35),
            .init(color: Color(white: 0.60), location: 0.6),
            .init(color: Color(white: 0.44), location: 1.0),
        ],
        startPoint: .topLeading, endPoint: .bottomTrailing)

    private static let metalPressed = LinearGradient(
        colors: [Color(white: 0.42), Color(white: 0.34)],
        startPoint: .top, endPoint: .bottom)

    private static let blueHighlight = LinearGradient(
        colors: [Color(red: 0.36, green: 0.62, blue: 0.95), Color(red: 0.16, green: 0.42, blue: 0.82)],
        startPoint: .top, endPoint: .bottom)

    private static let headerGradient = LinearGradient(
        colors: [Color(white: 0.93), Color(white: 0.78)],
        startPoint: .top, endPoint: .bottom)

    /// Default (user feedback 12.12.2026): grey metallic body, dark wheel, metallic center button.
    static let graphite = PlayerTheme(
        name: "Graphit",
        body: metal,
        wheel: Color(white: 0.09),
        wheelEdge: Color(white: 0.20),
        wheelLabel: Color(white: 0.82),
        center: metal,
        centerPressed: metalPressed,
        screenBackground: Color(red: 0.96, green: 0.97, blue: 0.98),
        screenText: Color(white: 0.08),
        header: headerGradient,
        headerText: Color(white: 0.10),
        highlight: blueHighlight,
        highlightText: .white
    )

    /// Light variant.
    static let silver = PlayerTheme(
        name: "Silber",
        body: LinearGradient(colors: [Color(white: 0.92), Color(white: 0.78)],
                             startPoint: .top, endPoint: .bottom),
        wheel: Color(white: 0.97),
        wheelEdge: Color(white: 0.80),
        wheelLabel: Color(white: 0.55),
        center: LinearGradient(colors: [Color(white: 0.88), Color(white: 0.80)],
                               startPoint: .top, endPoint: .bottom),
        centerPressed: LinearGradient(colors: [Color(white: 0.72), Color(white: 0.66)],
                                      startPoint: .top, endPoint: .bottom),
        screenBackground: Color(red: 0.96, green: 0.97, blue: 0.98),
        screenText: Color(white: 0.08),
        header: headerGradient,
        headerText: Color(white: 0.10),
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
