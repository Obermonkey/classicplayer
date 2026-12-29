import Foundation

/// A playlist file (.m3u / .m3u8) found in the app folder, e.g. exported from
/// iTunes, rekordbox, Serato or VLC and copied over with the music (R08).
struct M3UPlaylist {
    /// File name without extension, shown in "Wiedergabelisten".
    let name: String
    /// Matched tracks in file order; entries without a match are left out.
    let trackIDs: [String]

    /// Lookup tables for matching entries, built once for all playlists.
    struct TrackIndex {
        let byID: [String: Track]
        let byLastTwo: [String: Track]
        let byFile: [String: Track]
        let byArtistTitle: [String: Track]

        init(_ tracks: [Track]) {
            var byID: [String: Track] = [:]
            var byLastTwo: [String: Track] = [:]
            var byFile: [String: Track] = [:]
            var byArtistTitle: [String: Track] = [:]
            for track in tracks {
                byID[track.id.lowercased()] = track
                let parts = track.id.split(separator: "/")
                if parts.count >= 2 { byLastTwo[parts.suffix(2).joined(separator: "/").lowercased()] = track }
                if let last = parts.last { byFile[last.lowercased()] = track }
                byArtistTitle[M3UPlaylist.key(track.artist, track.title)] = track
            }
            self.byID = byID
            self.byLastTwo = byLastTwo
            self.byFile = byFile
            self.byArtistTitle = byArtistTitle
        }
    }

    /// All playlist files in the app folder.
    static func findFiles() -> [URL] {
        guard let enumerator = FileManager.default.enumerator(
            at: MusicStorage.root, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]) else { return [] }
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
    static func load(_ url: URL, index: TrackIndex) -> M3UPlaylist? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        let text = String(data: data, encoding: .utf8)
            ?? String(data: data, encoding: .windowsCP1252)
            ?? String(decoding: data, as: UTF8.self)

        // Folder of the playlist, relative to the app folder ("" = root).
        let rootPath = MusicStorage.root.resolvingSymlinksInPath().path + "/"
        let ownPath = url.resolvingSymlinksInPath().path
        let folder = ownPath.hasPrefix(rootPath)
            ? (String(ownPath.dropFirst(rootPath.count)) as NSString).deletingLastPathComponent : ""

        var ids: [String] = []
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
            if let track = match(line, hint: hint, folder: folder, index: index) { ids.append(track.id) }
            hint = nil
        }
        guard !ids.isEmpty else { return nil }
        return M3UPlaylist(name: url.deletingPathExtension().lastPathComponent, trackIDs: ids)
    }

    private static func match(_ line: String, hint: String?, folder: String, index: TrackIndex) -> Track? {
        var entry = line.replacingOccurrences(of: "\\", with: "/")
        if entry.lowercased().hasPrefix("file://") {
            entry = URL(string: entry)?.path ?? String(entry.dropFirst(7))
        }
        // The name as written first; only then decoded ("%20"), so a real "%" in a name is safe.
        for candidate in [entry, entry.removingPercentEncoding ?? entry] {
            let relative = ((folder as NSString).appendingPathComponent(candidate) as NSString).standardizingPath
            if let track = index.byID[relative.lowercased()] ?? index.byID[candidate.lowercased()] { return track }
            let parts = candidate.split(separator: "/")
            if parts.count >= 2,
               let track = index.byLastTwo[parts.suffix(2).joined(separator: "/").lowercased()] { return track }
            if let last = parts.last, let track = index.byFile[last.lowercased()] { return track }
        }
        guard let pieces = hint?.components(separatedBy: " - "), pieces.count >= 2 else { return nil }
        return index.byArtistTitle[key(pieces[0], pieces.dropFirst().joined(separator: " - "))]
    }

    private static func key(_ artist: String, _ title: String) -> String {
        (artist + "\u{1F}" + title).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .trimmingCharacters(in: .whitespaces)
    }
}
