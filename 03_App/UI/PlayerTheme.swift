import SwiftUI

/// Colors of the player body, screen and wheel. Own palette, no third-party assets.
struct PlayerTheme {
    let name: String
    let body: LinearGradient
    let wheel: Color
    let wheelEdge: Color
    let wheelLabel: Color
    let center: Color
    let centerPressed: Color
    let screenBackground: Color
    let screenText: Color
    let header: LinearGradient
    let headerText: Color
    let highlight: LinearGradient
    let highlightText: Color

    /// Dark body, light screen with a blue highlight.
    static let graphite = PlayerTheme(
        name: "Graphit",
        body: LinearGradient(colors: [Color(white: 0.16), Color(white: 0.07)],
                             startPoint: .top, endPoint: .bottom),
        wheel: Color(white: 0.22),
        wheelEdge: Color(white: 0.32),
        wheelLabel: Color(white: 0.75),
        center: Color(white: 0.12),
        centerPressed: Color(white: 0.30),
        screenBackground: Color(red: 0.96, green: 0.97, blue: 0.98),
        screenText: Color(white: 0.08),
        header: LinearGradient(colors: [Color(white: 0.93), Color(white: 0.80)],
                               startPoint: .top, endPoint: .bottom),
        headerText: Color(white: 0.10),
        highlight: LinearGradient(colors: [Color(red: 0.36, green: 0.62, blue: 0.95),
                                           Color(red: 0.16, green: 0.42, blue: 0.82)],
                                  startPoint: .top, endPoint: .bottom),
        highlightText: .white
    )

    /// Light body variant.
    static let silver = PlayerTheme(
        name: "Silber",
        body: LinearGradient(colors: [Color(white: 0.92), Color(white: 0.78)],
                             startPoint: .top, endPoint: .bottom),
        wheel: Color(white: 0.97),
        wheelEdge: Color(white: 0.80),
        wheelLabel: Color(white: 0.55),
        center: Color(white: 0.86),
        centerPressed: Color(white: 0.72),
        screenBackground: Color(red: 0.96, green: 0.97, blue: 0.98),
        screenText: Color(white: 0.08),
        header: LinearGradient(colors: [Color(white: 0.93), Color(white: 0.80)],
                               startPoint: .top, endPoint: .bottom),
        headerText: Color(white: 0.10),
        highlight: LinearGradient(colors: [Color(red: 0.36, green: 0.62, blue: 0.95),
                                           Color(red: 0.16, green: 0.42, blue: 0.82)],
                                  startPoint: .top, endPoint: .bottom),
        highlightText: .white
    )
}
