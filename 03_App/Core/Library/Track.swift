import Foundation

/// Where the user's music lives: the app's Documents folder, visible in the Files app.
enum MusicStorage {
    static let root: URL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    static let audioExtensions: Set<String> = ["mp3", "m4a", "aac", "alac", "wav", "aif", "aiff", "flac", "caf"]
    static let imageExtensions: Set<String> = ["jpg", "jpeg", "png"]
    static let playlistExtensions: Set<String> = ["m3u", "m3u8"]
    /// Folder of the voice memos; not part of the music library.
    static let memoFolderName = "Sprachmemos"

    /// File for the app's own data (caches, saved queue), not visible to the user.
    static func supportFile(_ name: String) -> URL {
        let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appendingPathComponent(name)
    }
}

/// One audio file with the tags we need for the menus.
struct Track: Identifiable, Hashable, Codable {
    /// Path relative to `MusicStorage.root`, also the stable id.
    let id: String
    var title: String
    var artist: String
    var album: String
    var genre: String
    var trackNumber: Int
    var duration: Double
    var fileSize: Int64
    var modified: Date

    var url: URL { MusicStorage.root.appendingPathComponent(id) }

    /// Relative folder path, "" for files directly in the root.
    var folder: String { (id as NSString).deletingLastPathComponent }
}
