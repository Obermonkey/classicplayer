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

    /// Moves the highlight. Returns true if it actually moved.
    @discardableResult
    func move(by steps: Int) -> Bool {
        let page = current
        guard !page.items.isEmpty else { return false }
        let target = min(max(page.selection + steps, 0), page.items.count - 1)
        guard target != page.selection else { return false }
        stack[stack.count - 1].selection = target
        return true
    }

    /// Jumps the highlight to a row (fast scroll by letter).
    func setSelection(_ index: Int) {
        let items = current.items
        guard items.indices.contains(index) else { return }
        stack[stack.count - 1].selection = index
    }

    var selectedItem: MenuItem? {
        let page = current
        return page.items.indices.contains(page.selection) ? page.items[page.selection] : nil
    }

    /// Opens or runs the highlighted entry.
    func select() {
        let page = current
        guard page.items.indices.contains(page.selection) else { return }
        let item = page.items[page.selection]
        switch item.kind {
        case .submenu(let make):
            push(title: item.title, content: .list(make()))
        case .action(let run):
            run()
        case .screen(let kind):
            push(title: item.title, content: .screen(kind))
        case .placeholder:
            push(title: item.title, content: .message("\(item.title) kommt bald"))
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
        let last = stack.count - 1
        let selection = stack[last].selection
        stack[last].content = .list(items)
        stack[last].selection = min(selection, max(items.count - 1, 0))
    }
}
