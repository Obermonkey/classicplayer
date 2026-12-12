import SwiftUI

@main
struct ClassicPlayerApp: App {
    var body: some Scene {
        WindowGroup {
            MenuListView(title: "ClassicPlayer", items: MenuItem.mainMenu)
                .preferredColorScheme(.dark)
        }
    }
}
