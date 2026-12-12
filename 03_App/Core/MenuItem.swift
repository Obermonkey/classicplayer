import Foundation

/// Full-screen views that are not plain lists.
enum ScreenKind {
    case nowPlaying
    case importMusic
    case about
}

/// One row in a menu. Submenus are built lazily, so lists always show the current library.
struct MenuItem: Identifiable {
    enum Kind {
        case submenu(() -> [MenuItem])
        case action(() -> Void)
        case screen(ScreenKind)
        case placeholder
    }

    let id = UUID()
    let title: String
    let kind: Kind

    /// Rows that lead somewhere show an arrow, like the original.
    var showsArrow: Bool {
        if case .action = kind { return false }
        return true
    }

    static func submenu(_ title: String, _ make: @escaping () -> [MenuItem]) -> MenuItem {
        MenuItem(title: title, kind: .submenu(make))
    }

    static func action(_ title: String, _ run: @escaping () -> Void) -> MenuItem {
        MenuItem(title: title, kind: .action(run))
    }

    static func screen(_ title: String, _ screen: ScreenKind) -> MenuItem {
        MenuItem(title: title, kind: .screen(screen))
    }

    static func placeholder(_ title: String) -> MenuItem {
        MenuItem(title: title, kind: .placeholder)
    }
}
