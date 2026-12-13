import Foundation

/// A playlist file (.m3u / .m3u8) found in the app folder, e.g. exported from
/// iTunes, rekordbox, Serato or VLC and copied over with the music (R08).
struct M3UPlaylist: Identifiable {
    var id: String { path }
    /// File name without extension, shown in "Wiedergabelisten".
    let name: String
    /// Path relative to `MusicStorage.root`.
    let path: String
    /// Matched tracks in file order; entries without a match are left out.
    let trackIDs: [String]
    /// Entries in the file that could not be matched to a track.
    let missing: Int

    /// All playlist files in the app folder (voice memos excluded).
    static func findFiles() -> [URL] {
        let root = MusicStorage.root
        guard let enumerator = FileManager.default.enumerator(
            at: root, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]) else { return [] }
        var result: [URL] = []
        for case let url as URL in enumerator
        where MusicStorage.playlistExtensions.contains(url.pathExtension.lowercased()) {
            result.append(url)
        }
        return result
    }

    /// Reads a playlist and matches its entries to library tracks. Entries usually hold
    /// paths from another computer (e.g. "C:\Musik\House\Titel.mp3"), so matching tries:
    /// 1. the path relative to the playlist file, 2. the last folder + file name,
    /// 3. the file name alone, 4. "Interpret - Titel" from the #EXTINF line.
    static func load(_ url: URL, tracks: [Track]) -> M3UPlaylist? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        let text = String(data: data, encoding: .utf8)
            ?? String(data: data, encoding: .windowsCP1252)
            ?? String(decoding: data, as: UTF8.self)

        let rootPath = MusicStorage.root.resolvingSymlinksInPath().path + "/"
        let ownPath = url.resolvingSymlinksInPath().path
        let relativePath = ownPath.hasPrefix(rootPath) ? String(ownPath.dropFirst(rootPath.count)) : url.lastPathComponent
        let folder = (relativePath as NSString).deletingLastPathComponent

        var byID: [String: Track] = [:]
        var byLastTwo: [String: Track] = [:]
        var byFile: [String: Track] = [:]
        var byArtistTitle: [String: Track] = [:]
        for t in tracks {
            byID[t.id.lowercased()] = t
            let parts = t.id.split(separator: "/")
            if parts.count >= 2 { byLastTwo[parts.suffix(2).joined(separator: "/").lowercased()] = t }
            if let last = parts.last { byFile[String(last).lowercased()] = t }
            byArtistTitle[key(t.artist, t.title)] = t
        }

        var ids: [String] = []
        var missing = 0
        var hint: String?
        for rawLine in text.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
                .trimmingCharacters(in: CharacterSet(charactersIn: "\u{FEFF}"))
            if line.isEmpty { continue }
            if line.hasPrefix("#") {
                if line.uppercased().hasPrefix("#EXTINF:"), let comma = line.firstIndex(of: ",") {
                    hint = String(line[line.index(after: comma)...])
                }
                continue
            }
            var entry = line.replacingOccurrences(of: "\\", with: "/")
            if entry.lowercased().hasPrefix("file://") {
                entry = URL(string: entry)?.path ?? String(entry.dropFirst(7))
            }
            entry = entry.removingPercentEncoding ?? entry
            let parts = entry.split(separator: "/").map(String.init)

            var match: Track?
            let relative = ((folder as NSString).appendingPathComponent(entry) as NSString).standardizingPath
            match = byID[relative.lowercased()] ?? byID[entry.lowercased()]
            if match == nil, parts.count >= 2 {
                match = byLastTwo[parts.suffix(2).joined(separator: "/").lowercased()]
            }
            if match == nil, let last = parts.last { match = byFile[last.lowercased()] }
            if match == nil, let hint {
                let pieces = hint.components(separatedBy: " - ")
                if pieces.count >= 2 {
                    match = byArtistTitle[key(pieces[0], pieces.dropFirst().joined(separator: " - "))]
                }
            }
            hint = nil
            if let match { ids.append(match.id) } else { missing += 1 }
        }
        guard !ids.isEmpty else { return nil }
        return M3UPlaylist(name: url.deletingPathExtension().lastPathComponent,
                           path: relativePath, trackIDs: ids, missing: missing)
    }

    private static func key(_ artist: String, _ title: String) -> String {
        (artist + "\u{1F}" + title).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .trimmingCharacters(in: .whitespaces)
    }
}
