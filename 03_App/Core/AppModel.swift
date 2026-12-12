import Foundation
import Observation

/// Ties library, playback, volume and menus together and routes wheel input.
@MainActor
@Observable
final class AppModel {
    enum NowPlayingMode {
        /// Wheel changes the volume (default, like the original).
        case volume
        /// Wheel moves the position marker in the track.
        case scrub
    }

    let library = MusicLibrary()
    let engine = PlaybackEngine()
    let volume = SystemVolume()
    let navigator = MenuNavigator(rootTitle: "ClassicPlayer", items: [])

    var nowPlayingMode: NowPlayingMode = .volume
    var scrubPosition: Double = 0
    var lastVolumeChange: Date = .distantPast
    var showImporter = false
    var shuffleOn = UserDefaults.standard.bool(forKey: "shuffleOn")

    @ObservationIgnored private var remote: RemoteControls?
    @ObservationIgnored private var scrubGeneration = 0

    init() {
        if let raw = UserDefaults.standard.string(forKey: "repeatMode"),
           let mode = PlaybackEngine.RepeatMode(rawValue: raw) {
            engine.repeatMode = mode
        }
        navigator.replaceRoot(items: mainMenu())
        remote = RemoteControls(engine: engine, library: library)
        engine.onChange = { [weak self] in self?.remote?.update() }
    }

    // MARK: Menus (structure follows the original, R07)

    func mainMenu() -> [MenuItem] {
        [
            .submenu("Musik") { [unowned self] in self.musicMenu() },
            .placeholder("Fotos"),
            .placeholder("Videos"),
            .submenu("Extras") { [unowned self] in self.extrasMenu() },
            .submenu("Einstellungen") { [unowned self] in self.settingsMenu() },
            .action("Zufällige Titel") { [unowned self] in self.playAll() },
            .screen("Jetzt läuft", .nowPlaying),
        ]
    }

    func musicMenu() -> [MenuItem] {
        [
            .placeholder("Cover Flow"),
            .submenu("Wiedergabelisten") { [unowned self] in self.playlistMenu() },
            .submenu("Interpreten") { [unowned self] in
                self.library.artists.map { artist in
                    MenuItem.submenu(artist) { [unowned self] in self.artistMenu(artist) }
                }
            },
            .submenu("Alben") { [unowned self] in
                self.library.albums(by: nil).map { self.albumItem($0, artist: nil) }
            },
            .submenu("Titel") { [unowned self] in self.trackItems(self.library.allTracksSorted) },
            .submenu("Genres") { [unowned self] in
                self.library.genres.map { genre in
                    MenuItem.submenu(genre) { [unowned self] in self.trackItems(self.library.tracks(genre: genre)) }
                }
            },
            .submenu("Ordner") { [unowned self] in self.folderMenu("") },
            .placeholder("Suchen"),
        ]
    }

    /// Each top-level folder acts as a playlist (one folder per set on the USB stick).
    func playlistMenu() -> [MenuItem] {
        let folders = library.subfolders(of: "").map { folder in
            MenuItem.submenu(folder.name) { [unowned self] in
                self.trackItems(self.library.tracksRecursively(in: folder.path))
            }
        }
        return folders + [.placeholder("On-The-Go")]
    }

    func artistMenu(_ artist: String) -> [MenuItem] {
        let allSongs = MenuItem.submenu("Alle Titel") { [unowned self] in
            self.trackItems(self.library.tracks(artist: artist))
        }
        return [allSongs] + library.albums(by: artist).map { albumItem($0, artist: artist) }
    }

    func albumItem(_ album: String, artist: String?) -> MenuItem {
        .submenu(album) { [unowned self] in
            self.trackItems(self.library.tracks(album: album, artist: artist))
        }
    }

    func folderMenu(_ path: String) -> [MenuItem] {
        let folders = library.subfolders(of: path).map { folder in
            MenuItem.submenu(folder.name) { [unowned self] in self.folderMenu(folder.path) }
        }
        return folders + trackItems(library.tracks(inFolder: path))
    }

    func trackItems(_ list: [Track]) -> [MenuItem] {
        list.enumerated().map { position, track in
            MenuItem.action(track.title) { [unowned self] in self.play(list, at: position) }
        }
    }

    func extrasMenu() -> [MenuItem] {
        [
            .placeholder("Uhr"),
            .placeholder("Weltuhr"),
            .placeholder("Wecker"),
            .placeholder("Stoppuhr"),
            .placeholder("Kamera"),
            .placeholder("Sprachmemos"),
            .placeholder("Notizen"),
        ]
    }

    func settingsMenu() -> [MenuItem] {
        [
            .screen("Musik importieren", .importMusic),
            .action("Zufall: \(shuffleOn ? "Titel" : "Aus")") { [unowned self] in
                self.shuffleOn.toggle()
                UserDefaults.standard.set(self.shuffleOn, forKey: "shuffleOn")
                self.navigator.replaceCurrentItems(self.settingsMenu())
            },
            .action("Wiederholen: \(repeatLabel)") { [unowned self] in
                self.cycleRepeat()
                self.navigator.replaceCurrentItems(self.settingsMenu())
            },
            .action("Sperrbildschirm: \(remote?.style.label ?? "–")") { [unowned self] in
                guard let remote = self.remote else { return }
                let all = RemoteControls.Style.allCases
                remote.style = all[(all.firstIndex(of: remote.style)! + 1) % all.count]
                self.navigator.replaceCurrentItems(self.settingsMenu())
            },
            .action("Bibliothek neu einlesen") { [unowned self] in
                Task { await self.library.scan() }
            },
            .screen("Über", .about),
        ]
    }

    private var repeatLabel: String {
        switch engine.repeatMode {
        case .off: return "Aus"
        case .one: return "Ein"
        case .all: return "Alle"
        }
    }

    private func cycleRepeat() {
        let all = PlaybackEngine.RepeatMode.allCases
        let next = all[(all.firstIndex(of: engine.repeatMode)! + 1) % all.count]
        engine.repeatMode = next
        UserDefaults.standard.set(next.rawValue, forKey: "repeatMode")
    }

    // MARK: Playback

    func play(_ list: [Track], at position: Int) {
        engine.play(queue: list, startAt: position, shuffled: shuffleOn)
        showNowPlaying()
    }

    func playAll() {
        let all = library.allTracksSorted
        guard !all.isEmpty else {
            navigator.push(title: "Zufällige Titel",
                           content: .message("Keine Musik. Einstellungen › Musik importieren"))
            return
        }
        engine.play(queue: all, startAt: Int.random(in: all.indices), shuffled: true)
        showNowPlaying()
    }

    func showNowPlaying() {
        nowPlayingMode = .volume
        if navigator.current.screen == .nowPlaying { return }
        navigator.push(title: "Jetzt läuft", content: .screen(.nowPlaying))
    }

    // MARK: Wheel input

    func handle(_ event: WheelEvent) {
        switch navigator.current.screen {
        case .nowPlaying?:
            handleNowPlaying(event)
            return
        case .importMusic? where event == .press(.center):
            showImporter = true
            return
        default:
            break
        }
        switch event {
        case .rotate(let steps):
            navigator.move(by: steps)
        case .press(.center):
            navigator.select()
        case .press(.menu):
            navigator.back()
        case .hold(.menu):
            navigator.backToRoot()
        default:
            handleTransport(event)
        }
    }

    private func handleNowPlaying(_ event: WheelEvent) {
        switch event {
        case .rotate(let steps):
            if nowPlayingMode == .volume {
                volume.change(by: Float(steps) * 0.03)
                lastVolumeChange = Date()
            } else {
                scrubPosition = min(max(scrubPosition + Double(steps) * 2, 0), engine.duration)
                scheduleScrubSeek()
            }
        case .press(.center):
            if nowPlayingMode == .volume {
                scrubPosition = engine.currentTime
                nowPlayingMode = .scrub
            } else {
                nowPlayingMode = .volume
            }
        case .press(.menu):
            nowPlayingMode = .volume
            navigator.back()
        case .hold(.menu):
            nowPlayingMode = .volume
            navigator.backToRoot()
        default:
            handleTransport(event)
        }
    }

    /// Play/pause and skip buttons work the same on every screen.
    private func handleTransport(_ event: WheelEvent) {
        switch event {
        case .press(.playPause): engine.togglePlayPause()
        case .press(.next): engine.next()
        case .press(.previous): engine.previous()
        case .hold(.next): engine.seek(by: 5)
        case .hold(.previous): engine.seek(by: -5)
        case .hold(.playPause): engine.pause()
        default: break
        }
    }

    /// Seeks once the wheel rests for a moment, instead of on every tick.
    private func scheduleScrubSeek() {
        scrubGeneration += 1
        let generation = scrubGeneration
        Task {
            try? await Task.sleep(for: .milliseconds(300))
            guard generation == self.scrubGeneration else { return }
            self.engine.seek(to: self.scrubPosition)
        }
    }
}
