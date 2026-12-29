import Foundation
import Observation

/// Holds the stack of open pages and the highlighted row on each list page.
@MainActor
@Observable
final class MenuNavigator {
    enum Content {
        case list([MenuItem])
        case screen(ScreenKind)
        case message(String)
    }

    struct Page: Identifiable {
        let id = UUID()
        let title: String
        var content: Content
        var selection = 0

        var items: [MenuItem] {
            if case .list(let items) = content { return items }
            return []
        }

        var screen: ScreenKind? {
            if case .screen(let kind) = content { return kind }
            return nil
        }
    }

    private(set) var stack: [Page]

    init(rootTitle: String, items: [MenuItem]) {
        stack = [Page(title: rootTitle, content: .list(items))]
    }

    var current: Page { stack[stack.count - 1] }
    var isAtRoot: Bool { stack.count == 1 }

    /// Moves the highlight, stopping at both ends.
    func move(by steps: Int) {
        let page = current
        guard !page.items.isEmpty else { return }
        setSelection(min(max(page.selection + steps, 0), page.items.count - 1))
    }

    /// Puts the highlight on a row.
    func setSelection(_ index: Int) {
        let page = current
        guard index != page.selection, page.items.indices.contains(index) else { return }
        stack[stack.count - 1].selection = index
    }

    var selectedItem: MenuItem? {
        let page = current
        return page.items.indices.contains(page.selection) ? page.items[page.selection] : nil
    }

    /// Opens or runs the highlighted entry.
    func select() {
        guard let item = selectedItem else { return }
        switch item.kind {
        case .submenu(let make):
            push(title: item.title, content: .list(make()))
        case .action(let run):
            run()
        case .screen(let kind):
            push(title: item.title, content: .screen(kind))
        case .placeholder:
            push(title: item.title, content: .message("\(item.title): kommt bald"))
        }
    }

    func push(title: String, content: Content) {
        stack.append(Page(title: title, content: content))
    }

    func back() {
        guard !isAtRoot else { return }
        stack.removeLast()
    }

    func backToRoot() {
        guard !isAtRoot else { return }
        stack.removeLast(stack.count - 1)
    }

    func replaceRoot(items: [MenuItem]) {
        stack = [Page(title: stack[0].title, content: .list(items))]
    }

    /// Rebuilds the current list (e.g. after a setting changed its label), keeping the highlight.
    func replaceCurrentItems(_ items: [MenuItem]) {
        replaceItems(items, onPage: current.id)
    }

    /// Same for a certain page; does nothing if the user has left it in the meantime.
    func replaceItems(_ items: [MenuItem], onPage id: UUID) {
        guard let position = stack.firstIndex(where: { $0.id == id }) else { return }
        stack[position].content = .list(items)
        stack[position].selection = min(stack[position].selection, max(items.count - 1, 0))
    }
}
