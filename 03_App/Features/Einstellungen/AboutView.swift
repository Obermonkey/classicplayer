import SwiftUI

/// Settings › Über: library counts and version, like the original's info screen.
struct AboutView: View {
    let model: AppModel
    let theme: PlayerTheme

    var body: some View {
        let library = model.library
        VStack(alignment: .leading, spacing: 6) {
            Text("ClassicPlayer")
                .font(.system(size: 19, weight: .bold))
            info("Titel", "\(library.tracks.count)")
            info("Alben", "\(library.albums(by: nil).count)")
            info("Interpreten", "\(library.artists.count)")
            info("Version", Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "–")
            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .foregroundStyle(theme.screenText)
    }

    private func info(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
            Spacer()
            Text(value).fontWeight(.semibold)
        }
        .font(.system(size: 16))
    }
}
