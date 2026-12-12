import SwiftUI

/// Explains how music gets into the app and opens the file picker (center button).
struct ImportView: View {
    let model: AppModel
    let theme: PlayerTheme

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Mitteltaste drücken, dann Ordner oder Titel auswählen, z. B. vom USB-Stick.")
                .font(.system(size: 15, weight: .semibold))
            Text("Oder in der Dateien-App nach „Auf meinem iPhone › ClassicPlayer“ kopieren.")
                .font(.system(size: 14))
                .foregroundStyle(theme.screenText.opacity(0.7))
            Spacer(minLength: 0)
            HStack {
                if model.library.isScanning {
                    ProgressView()
                    Text("Wird eingelesen …")
                } else {
                    Text(model.library.statusMessage ?? "\(model.library.tracks.count) Titel in der Bibliothek")
                }
            }
            .font(.system(size: 14, weight: .medium))
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .foregroundStyle(theme.screenText)
    }
}
