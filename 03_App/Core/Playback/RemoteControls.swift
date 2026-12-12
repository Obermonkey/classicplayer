import MediaPlayer
import UIKit

/// Connects the engine to the system "Now Playing" controls:
/// lock screen, Control Center, headphone buttons, Bluetooth remotes.
@MainActor
final class RemoteControls {
    /// How much the lock screen shows (setting, T12).
    enum Style: String, CaseIterable {
        /// System player without cover: title, artist, back/play/next.
        case compact
        /// System player with large cover.
        case cover
        /// Nothing: only the wallpaper. Headphone/Bluetooth buttons then do nothing either.
        case off

        var label: String {
            switch self {
            case .compact: return "Kompakt"
            case .cover: return "Cover"
            case .off: return "Aus"
            }
        }
    }

    var style: Style {
        didSet {
            UserDefaults.standard.set(style.rawValue, forKey: "lockScreenStyle")
            setCommandsEnabled(style != .off)
            update()
        }
    }

    private let engine: PlaybackEngine
    private let library: MusicLibrary
    private var artworkTrackID: String?
    private var artwork: MPMediaItemArtwork?

    init(engine: PlaybackEngine, library: MusicLibrary) {
        self.engine = engine
        self.library = library
        self.style = Style(rawValue: UserDefaults.standard.string(forKey: "lockScreenStyle") ?? "") ?? .compact
        registerCommands()
        setCommandsEnabled(style != .off)
    }

    private func setCommandsEnabled(_ enabled: Bool) {
        let center = MPRemoteCommandCenter.shared()
        for command in [center.playCommand, center.pauseCommand, center.togglePlayPauseCommand,
                        center.nextTrackCommand, center.previousTrackCommand,
                        center.changePlaybackPositionCommand] {
            command.isEnabled = enabled
        }
    }

    private func registerCommands() {
        let center = MPRemoteCommandCenter.shared()
        center.playCommand.addTarget { [weak self] _ in
            MainActor.assumeIsolated { self?.engine.resume() }
            return .success
        }
        center.pauseCommand.addTarget { [weak self] _ in
            MainActor.assumeIsolated { self?.engine.pause() }
            return .success
        }
        center.togglePlayPauseCommand.addTarget { [weak self] _ in
            MainActor.assumeIsolated { self?.engine.togglePlayPause() }
            return .success
        }
        center.nextTrackCommand.addTarget { [weak self] _ in
            MainActor.assumeIsolated { self?.engine.next() }
            return .success
        }
        center.previousTrackCommand.addTarget { [weak self] _ in
            MainActor.assumeIsolated { self?.engine.previous() }
            return .success
        }
        center.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let event = event as? MPChangePlaybackPositionCommandEvent else { return .commandFailed }
            let position = event.positionTime
            MainActor.assumeIsolated { self?.engine.seek(to: position) }
            return .success
        }
    }

    /// Pushes the current track and state to the lock screen.
    func update() {
        let infoCenter = MPNowPlayingInfoCenter.default()
        guard style != .off, let track = engine.current else {
            infoCenter.nowPlayingInfo = nil
            infoCenter.playbackState = .stopped
            return
        }
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: track.title,
            MPMediaItemPropertyArtist: track.artist,
            MPMediaItemPropertyAlbumTitle: track.album,
            MPMediaItemPropertyPlaybackDuration: engine.duration,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: engine.currentTime,
            MPNowPlayingInfoPropertyPlaybackRate: engine.isPlaying ? 1.0 : 0.0,
            MPNowPlayingInfoPropertyPlaybackQueueIndex: engine.index,
            MPNowPlayingInfoPropertyPlaybackQueueCount: engine.queue.count,
        ]
        if style == .cover, artworkTrackID == track.id, let artwork {
            info[MPMediaItemPropertyArtwork] = artwork
        }
        infoCenter.nowPlayingInfo = info
        infoCenter.playbackState = engine.isPlaying ? .playing : .paused

        if style == .cover, artworkTrackID != track.id {
            artworkTrackID = track.id
            artwork = nil
            Task { [weak self] in
                guard let self, let image = await self.library.artwork(for: track),
                      self.engine.current?.id == track.id else { return }
                self.artwork = MPMediaItemArtwork(boundsSize: image.size) { _ in image }
                self.update()
            }
        }
    }
}
