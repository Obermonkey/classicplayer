import Foundation

/// Full-screen views that are not plain lists.
enum ScreenKind {
    case nowPlaying
    case importMusic
    case about
    case coverFlow
    case search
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
    /// Optional small symbol in front of the title (search results).
    var icon: String? = nil
    /// The track behind a song row, used for "add to On-The-Go".
    var track: Track? = nil

    /// Rows that lead somewhere show an arrow, like the original.
    var showsArrow: Bool {
        if case .action = kind { return false }
        return true
    }

    func with(icon: String) -> MenuItem {
        var copy = self
        copy.icon = icon
        return copy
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
