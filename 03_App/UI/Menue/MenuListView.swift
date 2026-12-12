import SwiftUI

/// Root of the menu navigation: a stack of menu lists.
struct MenuListView: View {
    let title: String
    let items: [MenuItem]

    var body: some View {
        NavigationStack {
            MenuPage(title: title, items: items)
                .navigationDestination(for: MenuItem.self) { item in
                    if item.children.isEmpty {
                        PlaceholderPage(title: item.title)
                    } else {
                        MenuPage(title: item.title, items: item.children)
                    }
                }
        }
        .tint(.white)
    }
}

/// One menu screen in the player style: header bar and highlighted rows.
struct MenuPage: View {
    let title: String
    let items: [MenuItem]

    var body: some View {
        List(items) { item in
            NavigationLink(value: item) {
                Text(item.title)
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                    .padding(.vertical, 4)
            }
            .listRowBackground(Color(white: 0.12))
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color.black)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color(white: 0.2), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }
}

/// Shown for menu entries whose feature is not built yet.
struct PlaceholderPage: View {
    let title: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "hammer")
                .font(.system(size: 40))
            Text("\(title) kommt bald")
                .font(.system(.title3, design: .rounded))
        }
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
