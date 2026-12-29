import Foundation
import SwiftUI

/// Notes like the original: plain text files in Documents/Notizen, read-only on the device.
/// New notes are copied in from the PC (file sharing) or the Files app.
enum NotesStore {
    static let folderName = "Notizen"
    static var folder: URL { MusicStorage.root.appendingPathComponent(folderName, isDirectory: true) }

    /// Creates the folder with a short welcome note on first use, so it shows up on the PC.
    static func ensureFolder() {
        let fm = FileManager.default
        guard !fm.fileExists(atPath: folder.path) else { return }
        try? fm.createDirectory(at: folder, withIntermediateDirectories: true)
        let welcome = """
        Willkommen bei MyPod

        Lege Textdateien (.txt) in den Ordner „Notizen“, z. B. am PC über die Dateifreigabe in iTunes oder auf dem iPhone über die Dateien-App.

        Sie erscheinen dann unter Extras › Notizen. Mit dem Rad scrollst du, MENU geht zurück.
        """
        try? welcome.write(to: folder.appendingPathComponent("Willkommen.txt"), atomically: true, encoding: .utf8)
    }

    static func files() -> [URL] {
        ensureFolder()
        let urls = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil,
                                                                   options: [.skipsHiddenFiles])) ?? []
        return urls
            .filter { ["txt", "text", "md"].contains($0.pathExtension.lowercased()) }
            .sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }
    }

    static func text(of name: String) -> String {
        let url = folder.appendingPathComponent(name)
        if let s = try? String(contentsOf: url, encoding: .utf8) { return s }
        if let s = try? String(contentsOf: url, encoding: .isoLatin1) { return s }
        return "Datei kann nicht gelesen werden."
    }
}

/// Shows one note; the wheel scrolls (offset kept in the app model).
struct NoteView: View {
    let name: String
    let offset: CGFloat
    let onMaxOffset: (CGFloat) -> Void

    /// Read once, not on every wheel step.
    @State private var text = ""

    var body: some View {
        GeometryReader { geo in
            Text(text)
                .playerFont(14, .medium)
                .foregroundStyle(Color.black)
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: geo.size.width - 20, alignment: .leading)
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height in
                    onMaxOffset(max(height - geo.size.height, 0))
                }
                .offset(y: -offset)
        }
        .clipped()
        .task(id: name) { text = NotesStore.text(of: name) }
    }
}
