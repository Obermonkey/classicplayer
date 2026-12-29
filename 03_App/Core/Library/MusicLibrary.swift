import AVFoundation
import Foundation
import Observation
import UIKit

/// Index of all audio files in the app folder, with grouping for the menus.
@MainActor
@Observable
final class MusicLibrary {
    struct Folder {
        let name: String
        let path: String
    }

    /// One entry per album, used by Cover Flow.
    struct AlbumEntry {
        let name: String
        let artist: String
        let cover: Track
    }

    private(set) var tracks: [Track] = []
    private(set) var albumEntries: [AlbumEntry] = []
    /// Playlist files (.m3u) in the app folder, matched to tracks.
    private(set) var playlists: [M3UPlaylist] = []
    private(set) var isScanning = false
    private(set) var statusMessage: String?

    @ObservationIgnored private let artworkCache = NSCache<NSString, UIImage>()

    private static var cacheURL: URL { MusicStorage.supportFile("library.json") }

    init() {
        if let data = try? Data(contentsOf: Self.cacheURL),
           let cached = try? JSONDecoder().decode([Track].self, from: data) {
            tracks = cached
        }
        rebuildAlbums()
        rebuildPlaylists()
    }

    private func rebuildPlaylists() {
        let index = M3UPlaylist.TrackIndex(tracks)
        playlists = M3UPlaylist.findFiles()
            .compactMap { M3UPlaylist.load($0, index: index) }
            .sorted { Self.ordered($0.name, $1.name) }
    }

    private func rebuildAlbums() {
        var firstTrack: [String: Track] = [:]
        for track in tracks {
            if let existing = firstTrack[track.album], Self.albumOrder(existing, track) { continue }
            firstTrack[track.album] = track
        }
        albumEntries = firstTrack.keys.sorted(by: Self.ordered).compactMap { name in
            firstTrack[name].map { AlbumEntry(name: name, artist: $0.artist, cover: $0) }
        }
    }

    /// Case- and accent-insensitive search over titles, artists and albums.
    func search(_ query: String) -> (artists: [String], albums: [String], tracks: [Track]) {
        let q = query.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return ([], [], []) }
        func matches(_ s: String) -> Bool {
            s.range(of: q, options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
        return (artists.filter(matches),
                albums(by: nil).filter(matches),
                allTracksSorted.filter { matches($0.title) })
    }

    // MARK: Scanning

    /// Called whenever the app comes to the front (every unlock). Battery: skips the full
    /// walk through all files if neither the music folder nor its direct subfolders changed
    /// (copying files in changes them) and the last scan is less than 30 minutes old.
    func scanIfChanged() async {
        let fingerprint = await Task.detached(priority: .utility) { Self.folderFingerprint() }.value
        guard !isScanning else { return }
        if fingerprint == lastFingerprint, Date().timeIntervalSince(lastScan) < 30 * 60 { return }
        await scan()
    }

    @ObservationIgnored private var lastFingerprint = ""
    @ObservationIgnored private var lastScan = Date.distantPast
    @ObservationIgnored private var scanRequested = false

    nonisolated static func folderFingerprint() -> String {
        let fm = FileManager.default
        let root = MusicStorage.root
        let keys: [URLResourceKey] = [.contentModificationDateKey, .isDirectoryKey]
        var parts: [String] = []
        if let d = try? root.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate {
            parts.append("\(d.timeIntervalSince1970)")
        }
        let children = (try? fm.contentsOfDirectory(at: root, includingPropertiesForKeys: keys,
                                                     options: [.skipsHiddenFiles])) ?? []
        for child in children.sorted(by: { $0.path < $1.path }) {
            let values = try? child.resourceValues(forKeys: Set(keys))
            parts.append(child.lastPathComponent + "\(values?.contentModificationDate?.timeIntervalSince1970 ?? 0)")
        }
        return parts.joined(separator: "|")
    }

    /// Re-reads the folder. Unchanged files are taken from the cache, so this is fast.
    /// A request during a running scan (e.g. after an import) starts another pass afterwards.
    func scan() async {
        scanRequested = true
        guard !isScanning else { return }
        isScanning = true
        while scanRequested {
            scanRequested = false
            await readFolder()
        }
        isScanning = false
    }

    private func readFolder() async {
        lastFingerprint = await Task.detached(priority: .utility) { Self.folderFingerprint() }.value
        lastScan = Date()
        let previous = Dictionary(tracks.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        let files = await Task.detached { Self.listAudioFiles() }.value
        var result: [Track] = []
        result.reserveCapacity(files.count)
        for file in files {
            if let old = previous[file.id], old.modified == file.modified, old.fileSize == file.size {
                result.append(old)
            } else {
                artworkCache.removeObject(forKey: file.id as NSString)
                result.append(await Self.readTrack(file: file))
            }
        }
        tracks = result
        rebuildAlbums()
        rebuildPlaylists()
        if let data = try? JSONEncoder().encode(result) {
            try? data.write(to: Self.cacheURL, options: .atomic)
        }
    }

    struct FileInfo: Sendable {
        let url: URL
        let id: String
        let size: Int64
        let modified: Date
    }

    nonisolated static func listAudioFiles() -> [FileInfo] {
        let root = MusicStorage.root.resolvingSymlinksInPath()
        let rootPath = root.path.hasSuffix("/") ? root.path : root.path + "/"
        let keys: [URLResourceKey] = [.isRegularFileKey, .fileSizeKey, .contentModificationDateKey]
        guard let enumerator = FileManager.default.enumerator(
            at: root, includingPropertiesForKeys: keys, options: [.skipsHiddenFiles]) else { return [] }
        var files: [FileInfo] = []
        for case let url as URL in enumerator {
            // Voice memos live in their own folder and do not belong to the music library.
            if url.pathComponents.contains(MusicStorage.memoFolderName) { continue }
            guard MusicStorage.audioExtensions.contains(url.pathExtension.lowercased()),
                  let values = try? url.resourceValues(forKeys: Set(keys)),
                  values.isRegularFile == true else { continue }
            let path = url.resolvingSymlinksInPath().path
            guard path.hasPrefix(rootPath) else { continue }
            files.append(FileInfo(url: url,
                                  id: String(path.dropFirst(rootPath.count)),
                                  size: Int64(values.fileSize ?? 0),
                                  modified: values.contentModificationDate ?? .distantPast))
        }
        return files
    }

    nonisolated static func readTrack(file: FileInfo) async -> Track {
        let asset = AVURLAsset(url: file.url)
        var title = "", artist = "", album = "", genre = ""
        var number = 0
        var duration = 0.0

        if let d = try? await asset.load(.duration), d.seconds.isFinite {
            duration = d.seconds
        }
        if let items = try? await asset.load(.metadata) {
            for item in items {
                guard let value = try? await item.load(.stringValue), !value.isEmpty else { continue }
                if item.commonKey == .commonKeyTitle, title.isEmpty { title = value }
                if item.commonKey == .commonKeyArtist, artist.isEmpty { artist = value }
                if item.commonKey == .commonKeyAlbumName, album.isEmpty { album = value }
                if let identifier = item.identifier {
                    if identifier == .id3MetadataContentType || identifier == .iTunesMetadataUserGenre
                        || identifier == .quickTimeMetadataGenre, genre.isEmpty {
                        genre = value
                    }
                    if identifier == .id3MetadataTrackNumber,
                       let n = Int(value.split(separator: "/").first ?? "") {
                        number = n
                    }
                }
            }
        }

        // Fallback for untagged files named like "01 - Artist - Title.mp3".
        let base = file.url.deletingPathExtension().lastPathComponent
        var parts = base.components(separatedBy: " - ")
        if parts.count > 1, let n = Int(parts[0].trimmingCharacters(in: .whitespaces)) {
            if number == 0 { number = n }
            parts.removeFirst()
        }
        if title.isEmpty {
            if parts.count >= 2 {
                if artist.isEmpty { artist = parts[0] }
                title = parts.dropFirst().joined(separator: " - ")
            } else {
                title = parts.joined(separator: " - ")
            }
        }
        if title.isEmpty { title = base }
        if album.isEmpty {
            let folderName = ((file.id as NSString).deletingLastPathComponent as NSString).lastPathComponent
            album = folderName.isEmpty ? "Unbekanntes Album" : folderName
        }
        if artist.isEmpty { artist = "Unbekannter Interpret" }
        if genre.isEmpty { genre = "Unbekannt" }

        return Track(id: file.id, title: title, artist: artist, album: album, genre: genre,
                     trackNumber: number, duration: duration, fileSize: file.size, modified: file.modified)
    }

    // MARK: Artwork

    func artwork(for track: Track) async -> UIImage? {
        if let cached = artworkCache.object(forKey: track.id as NSString) { return cached }
        let image = await Self.loadArtwork(url: track.url)
        if let image { artworkCache.setObject(image, forKey: track.id as NSString) }
        return image
    }

    nonisolated static func loadArtwork(url: URL) async -> UIImage? {
        let asset = AVURLAsset(url: url)
        if let items = try? await asset.load(.commonMetadata) {
            for item in items where item.commonKey == .commonKeyArtwork {
                if let data = try? await item.load(.dataValue), let image = UIImage(data: data) {
                    return image
                }
            }
        }
        let folder = url.deletingLastPathComponent()
        for name in ["cover.jpg", "folder.jpg", "cover.png", "folder.png", "Cover.jpg", "Folder.jpg"] {
            if let image = UIImage(contentsOfFile: folder.appendingPathComponent(name).path) {
                return image
            }
        }
        return nil
    }

    // MARK: Import

    /// Copies picked files or folders (e.g. from a USB stick) into the app folder.
    func importItems(_ urls: [URL]) async {
        statusMessage = "Importiere …"
        let count = await Task.detached { Self.copyIntoLibrary(urls) }.value
        statusMessage = count == 1 ? "1 Titel importiert" : "\(count) Titel importiert"
        await scan()
    }

    nonisolated static func copyIntoLibrary(_ urls: [URL]) -> Int {
        var copied = 0
        for source in urls {
            let access = source.startAccessingSecurityScopedResource()
            defer { if access { source.stopAccessingSecurityScopedResource() } }
            copied += copyRecursively(source, to: MusicStorage.root.appendingPathComponent(source.lastPathComponent))
        }
        return copied
    }

    nonisolated private static func copyRecursively(_ source: URL, to destination: URL) -> Int {
        let fm = FileManager.default
        var isDirectory: ObjCBool = false
        guard fm.fileExists(atPath: source.path, isDirectory: &isDirectory) else { return 0 }
        if isDirectory.boolValue {
            try? fm.createDirectory(at: destination, withIntermediateDirectories: true)
            let children = (try? fm.contentsOfDirectory(at: source, includingPropertiesForKeys: nil,
                                                         options: [.skipsHiddenFiles])) ?? []
            return children.reduce(0) { sum, child in
                sum + copyRecursively(child, to: destination.appendingPathComponent(child.lastPathComponent))
            }
        }
        let ext = source.pathExtension.lowercased()
        let isAudio = MusicStorage.audioExtensions.contains(ext)
        guard isAudio || MusicStorage.imageExtensions.contains(ext) || MusicStorage.playlistExtensions.contains(ext),
              !fm.fileExists(atPath: destination.path) else { return 0 }
        do {
            try fm.copyItem(at: source, to: destination)
            return isAudio ? 1 : 0
        } catch {
            return 0
        }
    }

    // MARK: Grouping for the menus

    private static func ordered(_ a: String, _ b: String) -> Bool {
        a.localizedStandardCompare(b) == .orderedAscending
    }

    private static func albumOrder(_ a: Track, _ b: Track) -> Bool {
        if a.trackNumber != b.trackNumber { return a.trackNumber < b.trackNumber }
        return ordered(a.id, b.id)
    }

    /// The tracks for saved ids in the same order; files deleted in the meantime are left out.
    func tracks(ids: [String]) -> [Track] {
        let byID = Dictionary(tracks.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        return ids.compactMap { byID[$0] }
    }

    var allTracksSorted: [Track] { tracks.sorted { Self.ordered($0.title, $1.title) } }

    var artists: [String] { Set(tracks.map(\.artist)).sorted(by: Self.ordered) }

    var genres: [String] { Set(tracks.map(\.genre)).sorted(by: Self.ordered) }

    func albums(by artist: String?) -> [String] {
        let source = artist.map { a in tracks.filter { $0.artist == a } } ?? tracks
        return Set(source.map(\.album)).sorted(by: Self.ordered)
    }

    func tracks(artist: String) -> [Track] {
        tracks.filter { $0.artist == artist }.sorted { a, b in
            a.album == b.album ? Self.albumOrder(a, b) : Self.ordered(a.album, b.album)
        }
    }

    func tracks(album: String, artist: String?) -> [Track] {
        tracks.filter { $0.album == album && (artist == nil || $0.artist == artist) }
            .sorted(by: Self.albumOrder)
    }

    func tracks(genre: String) -> [Track] {
        tracks.filter { $0.genre == genre }.sorted { Self.ordered($0.title, $1.title) }
    }

    /// Direct subfolders of a relative folder path ("" = root) that contain music.
    func subfolders(of path: String) -> [Folder] {
        let prefix = path.isEmpty ? "" : path + "/"
        var names = Set<String>()
        for track in tracks where track.folder.hasPrefix(prefix) && track.folder != path {
            let rest = track.folder.dropFirst(prefix.count)
            if let first = rest.split(separator: "/").first { names.insert(String(first)) }
        }
        return names.sorted(by: Self.ordered).map { Folder(name: $0, path: prefix + $0) }
    }

    func tracks(inFolder path: String) -> [Track] {
        tracks.filter { $0.folder == path }.sorted { Self.ordered($0.id, $1.id) }
    }
}
