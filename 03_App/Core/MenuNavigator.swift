import Foundation
import Observation

/// Holds the stack of open menu pages and the highlighted row on each page.
/// All input (click wheel today, maybe buttons later) goes through this type.
@Observable
final class MenuNavigator {
    struct Page: Identifiable {
        let id = UUID()
        let title: String
        let items: [MenuItem]
        var selection = 0

        /// A page without items stands for a feature that is not built yet.
        var isPlaceholder: Bool { items.isEmpty }
    }

    private(set) var stack: [Page]

    init(rootTitle: String, items: [MenuItem]) {
        stack = [Page(title: rootTitle, items: items)]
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

    /// Opens the highlighted entry.
    func select() {
        let page = current
        guard page.items.indices.contains(page.selection) else { return }
        let item = page.items[page.selection]
        stack.append(Page(title: item.title, items: item.children))
    }

    /// Goes one level up. Does nothing on the main menu.
    func back() {
        guard !isAtRoot else { return }
        stack.removeLast()
    }
}
