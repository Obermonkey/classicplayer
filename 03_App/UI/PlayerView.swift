import SwiftUI

/// The whole device face: screen on top, click wheel below.
struct PlayerView: View {
    @State private var navigator = MenuNavigator(rootTitle: "ClassicPlayer", items: MenuItem.mainMenu)
    var theme: PlayerTheme = .graphite

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let wheelDiameter = min(width * 0.82, geo.size.height * 0.42)
            VStack(spacing: 0) {
                ScreenView(navigator: navigator, theme: theme)
                    .frame(height: geo.size.height * 0.44)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(Color.black.opacity(0.6), lineWidth: 2)
                    )
                    .padding(.horizontal, 18)
                    .padding(.top, 14)
                Spacer(minLength: 12)
                ClickWheelView(diameter: wheelDiameter, theme: theme, onEvent: handle)
                Spacer(minLength: 12)
            }
            .frame(width: width, height: geo.size.height)
        }
        .background(theme.body.ignoresSafeArea())
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
    }

    private func handle(_ event: WheelEvent) {
        switch event {
        case .rotate(let steps):
            navigator.move(by: steps)
        case .center:
            navigator.select()
        case .menu:
            navigator.back()
        case .playPause, .next, .previous:
            break // Wiedergabe kommt in T04
        }
    }
}
