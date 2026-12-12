import Foundation

/// A node in the menu tree. Items with children open a submenu,
/// items without children show a placeholder until the feature exists.
struct MenuItem: Identifiable, Hashable {
    let id = UUID()
    let title: String
    var children: [MenuItem] = []

    static let mainMenu: [MenuItem] = [
        MenuItem(title: "Musik"),
        MenuItem(title: "Fotos"),
        MenuItem(title: "Videos"),
        MenuItem(title: "Kamera"),
        MenuItem(title: "Extras", children: [
            MenuItem(title: "Uhr"),
            MenuItem(title: "Wecker"),
            MenuItem(title: "Stoppuhr"),
        ]),
        MenuItem(title: "Einstellungen"),
        MenuItem(title: "Jetzt läuft"),
    ]
}
