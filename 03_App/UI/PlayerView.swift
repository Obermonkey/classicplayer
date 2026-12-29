import SwiftUI
import UniformTypeIdentifiers

/// The whole device face: screen on top, click wheel below.
struct PlayerView: View {
    @State private var model = AppModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        let theme = model.bodyVariant.theme.withHighlight(model.accentColor)
        return GeometryReader { geo in
            let width = geo.size.width
            let wheelDiameter = min(width * 0.82, geo.size.height * 0.44)
            // The wheel is centered in the area below this line. The line lies slightly above
            // the lower edge of the display, so the gap between display and wheel stays small.
            let wheelArea = 22 + (width - 52) * 0.75 + 10
            let wheelTop = wheelArea + max((geo.size.height - wheelArea - wheelDiameter) / 2, 12)
            // Display in 4:3 like the original, set into the front plate (DisplayWindow);
            // glass and bevel add `frameInset` on each side.
            let screenWidth = width - 2 * 16
            let frameInset: CGFloat = 8
            let screenTop: CGFloat = 27 - frameInset
            let screenBottom = screenTop + screenWidth * 0.75 + 2 * frameInset
            VStack(spacing: 0) {
                DisplayWindow(screenSize: CGSize(width: screenWidth, height: screenWidth * 0.75),
                              theme: theme) {
                    ScreenView(model: model, theme: theme)
                }
                .padding(.top, screenTop)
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
        .overlay { BodyEdge(tone: theme.bodyTone).ignoresSafeArea() }
        .background(VolumeHostView(volume: model.volume).frame(width: 1, height: 1))
        .background(RoutePickerHost(output: model.output).frame(width: 1, height: 1))
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .fileImporter(isPresented: Binding(get: { model.showImporter },
                                           set: { model.showImporter = $0 }),
                      allowedContentTypes: [.folder, .audio, .m3uPlaylist],
                      allowsMultipleSelection: true) { result in
            if case .success(let urls) = result {
                Task { await model.library.importItems(urls) }
            }
        }
        .task { await model.library.scan() }
        .onChange(of: scenePhase) { _, phase in
            model.sceneChanged(active: phase == .active)
            // Files copied in via the Files app show up when returning to the app.
            if phase == .active { Task { await model.library.scanIfChanged() } }
        }
    }
}
