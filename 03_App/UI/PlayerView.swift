import SwiftUI
import UniformTypeIdentifiers

/// The whole device face: screen on top, click wheel below.
struct PlayerView: View {
    @State private var model = AppModel()
    @Environment(\.scenePhase) private var scenePhase
    var theme: PlayerTheme = .graphite

    var body: some View {
        let theme = self.theme.withHighlight(model.accentColor)
        return GeometryReader { geo in
            let width = geo.size.width
            let wheelDiameter = min(width * 0.82, geo.size.height * 0.44)
            // Wheel stays where it was in 0.5.0 (centered below a 26 pt-inset display);
            // the display itself is a bit larger now, so the gap to the wheel shrinks.
            let oldScreenBottom = 22 + (width - 52) * 0.75 + 10
            let wheelTop = oldScreenBottom + max((geo.size.height - oldScreenBottom - wheelDiameter) / 2, 12)
            // Display in 4:3 like the original, inside a black bezel.
            let screenWidth = width - 2 * 16
            let screenBottom = 22 + screenWidth * 0.75 + 10
            VStack(spacing: 0) {
                ScreenView(model: model, theme: theme)
                    .frame(width: screenWidth, height: screenWidth * 0.75)
                    .clipShape(Rectangle())
                    .padding(5)
                    .background(
                        LinearGradient(colors: [Color(white: 0.02), Color(white: 0.12)],
                                       startPoint: .top, endPoint: .bottom)
                    )
                    .overlay(Rectangle().stroke(Color.black, lineWidth: 1))
                    .shadow(color: .white.opacity(0.25), radius: 0, y: 1)
                    .padding(.top, 22)
                Spacer().frame(height: max(wheelTop - screenBottom, 10))
                ClickWheelView(diameter: wheelDiameter, theme: theme,
                               stepAngle: model.wheelSpeed.stepAngle,
                               hapticIntensity: model.wheelHaptics.intensity) { event in
                    model.handle(event)
                }
                Spacer(minLength: 12)
            }
            .frame(width: width, height: geo.size.height)
        }
        .background(theme.body.ignoresSafeArea())
        .background(VolumeHostView(volume: model.volume).frame(width: 1, height: 1))
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .fileImporter(isPresented: Binding(get: { model.showImporter },
                                           set: { model.showImporter = $0 }),
                      allowedContentTypes: [.folder, .audio],
                      allowsMultipleSelection: true) { result in
            if case .success(let urls) = result {
                Task { await model.library.importItems(urls) }
            }
        }
        .task { await model.library.scan() }
        .onChange(of: scenePhase) { _, phase in
            // Files copied in via the Files app show up when returning to the app.
            if phase == .active { Task { await model.library.scan() } }
        }
    }
}
