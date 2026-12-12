import SwiftUI
import UniformTypeIdentifiers

/// The whole device face: screen on top, click wheel below.
struct PlayerView: View {
    @State private var model = AppModel()
    @Environment(\.scenePhase) private var scenePhase
    var theme: PlayerTheme = .graphite

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let wheelDiameter = min(width * 0.82, geo.size.height * 0.42)
            VStack(spacing: 0) {
                ScreenView(model: model, theme: theme)
                    .frame(height: geo.size.height * 0.44)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(Color.black.opacity(0.6), lineWidth: 2)
                    )
                    .padding(.horizontal, 18)
                    .padding(.top, 14)
                Spacer(minLength: 12)
                ClickWheelView(diameter: wheelDiameter, theme: theme) { event in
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
