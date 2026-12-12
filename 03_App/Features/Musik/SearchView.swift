import SwiftUI

/// Search like the original: the wheel picks a letter, center adds it,
/// "next" adds a space, "previous" deletes, MENU shows the result list.
struct SearchView: View {
    let model: AppModel
    let theme: PlayerTheme

    var body: some View {
        let letters = AppModel.searchAlphabet
        let result = model.library.search(model.searchQuery)
        let hits = result.artists.count + result.albums.count + result.tracks.count
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 0) {
                Text(model.searchQuery.isEmpty ? " " : model.searchQuery)
                    .playerFont(19, .bold)
                Rectangle().frame(width: 2, height: 20)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 8)
            .frame(height: 32)
            .overlay(Rectangle().stroke(theme.screenText.opacity(0.4), lineWidth: 1))

            // Letter strip centered on the current letter.
            HStack(spacing: 6) {
                ForEach(-4...4, id: \.self) { offset in
                    let index = ((model.searchLetterIndex + offset) % letters.count + letters.count) % letters.count
                    Text(letters[index])
                        .playerFont(offset == 0 ? 22 : 15, .bold)
                        .frame(width: 24, height: 30)
                        .foregroundStyle(offset == 0 ? theme.highlightText : theme.screenText.opacity(0.6))
                        .background {
                            if offset == 0 { Rectangle().fill(theme.highlight) }
                        }
                }
            }
            .frame(maxWidth: .infinity)

            Text(model.searchQuery.isEmpty ? "Buchstaben mit dem Rad wählen" : "\(hits) Treffer – MENU zeigt die Liste")
                .playerFont(13, .medium)
                .foregroundStyle(theme.screenText.opacity(0.65))

            ForEach(Array(result.tracks.prefix(3).enumerated()), id: \.offset) { _, track in
                Text(track.title)
                    .playerFont(14, .regular)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .foregroundStyle(theme.screenText)
    }
}
