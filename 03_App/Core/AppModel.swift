import Foundation
import Observation
import SwiftUI

/// Ties library, playback, volume and menus together and routes wheel input.
@MainActor
@Observable
final class AppModel {
    enum NowPlayingMode {
        /// Wheel changes the volume (default, like the original).
        case volume
        /// Wheel moves the position marker in the track.
        case scrub
        /// Wheel sets 0–5 stars.
        case rating
    }

    /// "␣" is the space (user wish 14.12.2026: space directly on the wheel).
    static let searchAlphabet: [String] = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789␣".map { String($0) }

    let library = MusicLibrary()
    let engine = PlaybackEngine()
    let volume = SystemVolume()
    let output = AudioOutput()
    let navigator = MenuNavigator(rootTitle: "MyPod", items: [])

    var nowPlayingMode: NowPlayingMode = .volume
    var scrubPosition: Double = 0
    var lastVolumeChange: Date = .distantPast
    var showImporter = false
    var shuffleOn = UserDefaults.standard.bool(forKey: "shuffleOn")

    /// Short message in the middle of the screen ("Zu On-The-Go hinzugefügt").
    var toast: String?
    /// Big letter shown while fast-scrolling a long list.
    var jumpLetter: String?

    var coverFlowIndex = 0
    var searchQuery = ""
    var searchLetterIndex = 0

    private(set) var onTheGo: [String] = UserDefaults.standard.stringArray(forKey: "onTheGo") ?? []
    private(set) var ratings: [String: Int] = (UserDefaults.standard.dictionary(forKey: "ratings") as? [String: Int]) ?? [:]

    var wheelSpeed = WheelSpeed(rawValue: UserDefaults.standard.integer(forKey: "wheelSpeed")) ?? .normal
    var wheelHaptics = WheelHaptics(rawValue: UserDefaults.standard.integer(forKey: "wheelHaptics")) ?? .normal
    @ObservationIgnored let click = ClickSound(level: ClickSound.Level(rawValue: UserDefaults.standard.integer(forKey: "clickSound")) ?? .off)
    /// "Farben passend zum Cover": highlight color taken from the current cover.
    var coverColorsOn = UserDefaults.standard.bool(forKey: "coverColors")
    var accentColor: Color?
    /// Color of front plate and wheel (setting "Gehäuse").
    var bodyVariant = PlayerTheme.Variant(rawValue: UserDefaults.standard.string(forKey: "bodyVariant") ?? "") ?? .graphite

    let worldClocks = WorldClockStore()
    let stopwatch = Stopwatch()
    let alarm = AlarmController()
    let recorder = VoiceMemoRecorder()
    var alarmEditingMinutes = false
    var noteOffset: CGFloat = 0
    var noteMaxOffset: CGFloat = 0

    static let crossfadeOptions: [Double] = [0, 2, 4, 6, 8, 12]

    @ObservationIgnored private var remote: RemoteControls?
    @ObservationIgnored private var scrubGeneration = 0
    @ObservationIgnored private var scrubTrackID: String?
    @ObservationIgnored private var modeGeneration = 0
    @ObservationIgnored private var toastGeneration = 0
    @ObservationIgnored private var jumpGeneration = 0
    @ObservationIgnored private var recentSteps: [Date] = []
    @ObservationIgnored private var holdStreak = 0
    @ObservationIgnored private var lastHold: Date = .distantPast
    @ObservationIgnored private var accentTrackID: String?

    init() {
        let defaults = UserDefaults.standard
        // Folder for notes shows up on the PC right away (file sharing).
        NotesStore.ensureFolder()
        if let raw = defaults.string(forKey: "repeatMode"),
           let mode = PlaybackEngine.RepeatMode(rawValue: raw) {
            engine.setRepeatMode(mode)
        }
        if let raw = defaults.string(forKey: "eqPreset"), let preset = EQPreset(rawValue: raw) {
            engine.setEQ(preset)
        }
        engine.setCrossfade(defaults.double(forKey: "crossfade"))
        engine.setNormalizeLoudness(defaults.bool(forKey: "normalizeLoudness"))
        navigator.replaceRoot(items: mainMenu())
        remote = RemoteControls(engine: engine, library: library)
        engine.onChange = { [weak self] in
            self?.remote?.update()
            self?.updateAccent()
            self?.leaveScrubIfTrackChanged()
            self?.savePlayback()
        }
        restorePlayback()
        // Position is saved every few seconds while playing, so it survives a force quit.
        saveTimer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self, self.engine.isPlaying else { return }
                self.savePlayback()
            }
        }
    }

    // MARK: Resume where we left off

    @ObservationIgnored private var saveTimer: Timer?
    /// False while the screen is off or the app is in the background (no animations then).
    @ObservationIgnored private(set) var sceneActive = true
    @ObservationIgnored private var savedQueueVersion = -1

    private static var queueURL: URL { MusicStorage.supportFile("queue.json") }

    /// Called by the view when the app comes to the front or goes away.
    func sceneChanged(active: Bool) {
        sceneActive = active
        engine.setBackground(!active)
        if active {
            engine.appBecameActive()
        } else {
            savePlayback()
        }
    }

    /// Saves queue (only when it changed), current track and position.
    func savePlayback() {
        guard let track = engine.current else { return }
        engine.updateBookmark()
        if engine.queueVersion != savedQueueVersion,
           let data = try? JSONEncoder().encode(engine.queue.map(\.id)) {
            try? data.write(to: Self.queueURL, options: .atomic)
            savedQueueVersion = engine.queueVersion
        }
        let defaults = UserDefaults.standard
        defaults.set(track.id, forKey: "lastTrackID")
        defaults.set(engine.currentTime, forKey: "lastTime")
    }

    /// After a launch: same queue, same track, same position, paused.
    private func restorePlayback() {
        let defaults = UserDefaults.standard
        guard let lastID = defaults.string(forKey: "lastTrackID"),
              let data = try? Data(contentsOf: Self.queueURL),
              let ids = try? JSONDecoder().decode([String].self, from: data) else { return }
        let queue = library.tracks(ids: ids)
        guard let index = queue.firstIndex(where: { $0.id == lastID }) else { return }
        engine.restore(queue: queue, index: index, time: defaults.double(forKey: "lastTime"))
        savedQueueVersion = engine.queueVersion
    }

    // MARK: Cover colors

    private func updateAccent() {
        guard coverColorsOn, let track = engine.current else {
            accentColor = nil
            accentTrackID = nil
            return
        }
        guard track.id != accentTrackID else { return }
        accentTrackID = track.id
        Task {
            let image = await library.artwork(for: track)
            guard self.engine.current?.id == track.id else { return }
            self.accentColor = image.flatMap { CoverColor.accent(from: $0) }
        }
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
            .screen("Cover Flow", .coverFlow),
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
            .screen("Suchen", .search),
        ]
    }

    /// On-The-Go and the playlist files (.m3u/.m3u8), ADR-0007.
    func playlistMenu() -> [MenuItem] {
        let onTheGoItem = MenuItem.submenu("On-The-Go") { [unowned self] in self.onTheGoMenu() }
        let files = library.playlists.map { playlist in
            MenuItem.submenu(playlist.name) { [unowned self] in
                self.trackItems(self.library.tracks(ids: playlist.trackIDs))
            }
        }
        return [onTheGoItem] + files
    }

    func onTheGoMenu() -> [MenuItem] {
        let list = library.tracks(ids: onTheGo)
        guard !list.isEmpty else { return [] }
        let clear = MenuItem.action("Wiedergabeliste löschen") { [unowned self] in
            self.onTheGo = []
            UserDefaults.standard.set(self.onTheGo, forKey: "onTheGo")
            self.navigator.back()
            self.showToast("On-The-Go gelöscht")
        }
        return trackItems(list) + [clear]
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
            var item = MenuItem.action(track.title) { [unowned self] in self.play(list, at: position) }
            item.track = track
            return item
        }
    }

    func searchResultItems() -> [MenuItem] {
        let result = library.search(searchQuery)
        let artists = result.artists.map { artist in
            MenuItem.submenu(artist) { [unowned self] in self.artistMenu(artist) }.with(icon: "person.fill")
        }
        let albums = result.albums.map { albumItem($0, artist: nil).with(icon: "square.stack.fill") }
        let songs = trackItems(result.tracks).map { $0.with(icon: "music.note") }
        return artists + albums + songs
    }

    func extrasMenu() -> [MenuItem] {
        [
            .submenu("Wecker") { [unowned self] in self.alarmMenu() },
            .submenu("Uhren") { [unowned self] in self.clocksMenu() },
            .screen("Stoppuhr", .stopwatch),
            .submenu("Sprachmemos") { [unowned self] in self.voiceMemoMenu() },
            .submenu("Notizen") { [unowned self] in self.notesMenu() },
            .placeholder("Kamera"),
        ]
    }

    // MARK: Extras

    func clocksMenu() -> [MenuItem] {
        let now = Date()
        let clocks = worldClocks.zones.map { zone in
            var item = MenuItem.screen("\(CityCatalog.name(for: zone))  \(WorldClockStore.timeString(now, zone: zone))",
                                       .clock(zone))
            if zone != TimeZone.current.identifier {
                item.onHold = { [unowned self] in
                    self.worldClocks.remove(zone)
                    self.navigator.replaceCurrentItems(self.clocksMenu())
                    self.showToast("Uhr entfernt")
                }
            }
            return item
        }
        let add = MenuItem.submenu("Uhr hinzufügen") { [unowned self] in
            CityCatalog.regions.map { region in
                MenuItem.submenu(region.name) { [unowned self] in
                    region.cities.map { city in
                        MenuItem.action(city.name) { [unowned self] in
                            self.worldClocks.add(city.zone)
                            self.navigator.back()
                            self.navigator.back()
                            self.navigator.replaceCurrentItems(self.clocksMenu())
                            self.showToast("\(city.name) hinzugefügt")
                        }
                    }
                }
            }
        }
        return clocks + [add]
    }

    func alarmMenu() -> [MenuItem] {
        alarm.checkExpired()
        return [
            .action("Wecker: \(alarm.isOn ? "Ein" : "Aus")") { [unowned self] in
                self.changeAlarm { await $0.toggle() }
            },
            .screen("Zeit: \(alarm.timeLabel)", .alarmTime),
            .action("Wiederholen: \(alarm.repeatMode.label)") { [unowned self] in
                self.changeAlarm { await $0.cycleRepeat() }
            },
            .submenu("Schlaf-Timer: \(alarm.sleepLabel)") { [unowned self] in self.sleepMenu() },
        ]
    }

    func sleepMenu() -> [MenuItem] {
        AlarmController.sleepOptions.map { minutes in
            MenuItem.action(minutes == 0 ? "Aus" : "\(minutes) Minuten") { [unowned self] in
                self.alarm.setSleepTimer(minutes: minutes) { [unowned self] in
                    self.engine.pause()
                }
                self.navigator.back()
                self.navigator.replaceCurrentItems(self.alarmMenu())
                self.showToast(minutes == 0 ? "Schlaf-Timer aus" : "Musik stoppt in \(minutes) Min.")
            }
        }
    }

    /// Changes the alarm and updates the alarm menu. Scheduling takes a moment, so the
    /// page is remembered: the user may have moved on by then.
    private func changeAlarm(_ change: @escaping (AlarmController) async -> Void) {
        let page = navigator.current.id
        Task {
            await change(self.alarm)
            self.reportAlarm()
            self.navigator.replaceItems(self.alarmMenu(), onPage: page)
        }
    }

    private func reportAlarm() {
        if let message = alarm.errorMessage {
            alarm.errorMessage = nil
            showToast(message)
        } else if alarm.isOn {
            showToast("Wecker \(alarm.timeLabel) gestellt")
        }
    }

    func voiceMemoMenu() -> [MenuItem] {
        let record = MenuItem.screen("Aufnahme starten", .voiceRecorder)
        let memos = VoiceMemoRecorder.memos()
        let items = memos.enumerated().map { position, memo in
            MenuItem.action(memo.title) { [unowned self] in self.play(memos, at: position) }
        }
        return [record] + items
    }

    func notesMenu() -> [MenuItem] {
        NotesStore.files().map { url in
            MenuItem.screen(url.deletingPathExtension().lastPathComponent, .note(url.lastPathComponent))
        }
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
            .submenu("Equalizer") { [unowned self] in self.eqMenu() },
            .action("Überblenden: \(crossfadeLabel)") { [unowned self] in
                let all = Self.crossfadeOptions
                let next = all[((all.firstIndex(of: self.engine.crossfadeSeconds) ?? 0) + 1) % all.count]
                self.engine.setCrossfade(next)
                UserDefaults.standard.set(next, forKey: "crossfade")
                self.navigator.replaceCurrentItems(self.settingsMenu())
            },
            .action("Lautstärkeausgleich: \(engine.normalizeLoudness ? "Ein" : "Aus")") { [unowned self] in
                let on = !self.engine.normalizeLoudness
                self.engine.setNormalizeLoudness(on)
                UserDefaults.standard.set(on, forKey: "normalizeLoudness")
                self.navigator.replaceCurrentItems(self.settingsMenu())
            },
            .action("Farben vom Cover: \(coverColorsOn ? "Ein" : "Aus")") { [unowned self] in
                self.coverColorsOn.toggle()
                UserDefaults.standard.set(self.coverColorsOn, forKey: "coverColors")
                self.accentTrackID = nil
                self.updateAccent()
                self.navigator.replaceCurrentItems(self.settingsMenu())
            },
            .action("Ausgabe: \(output.name)") { [unowned self] in
                self.output.showPicker()
            },
            .action("Position merken: \(engine.bookmarksOn ? "Lange Titel" : "Aus")") { [unowned self] in
                self.engine.bookmarksOn.toggle()
                UserDefaults.standard.set(self.engine.bookmarksOn, forKey: "bookmarksOn")
                self.navigator.replaceCurrentItems(self.settingsMenu())
            },
            .action("Gehäuse: \(bodyVariant.label)") { [unowned self] in
                let all = PlayerTheme.Variant.allCases
                self.bodyVariant = all[((all.firstIndex(of: self.bodyVariant) ?? 0) + 1) % all.count]
                UserDefaults.standard.set(self.bodyVariant.rawValue, forKey: "bodyVariant")
                self.navigator.replaceCurrentItems(self.settingsMenu())
            },
            .action("Rad-Tempo: \(wheelSpeed.label)") { [unowned self] in
                let all = WheelSpeed.allCases
                self.wheelSpeed = all[(self.wheelSpeed.rawValue + 1) % all.count]
                UserDefaults.standard.set(self.wheelSpeed.rawValue, forKey: "wheelSpeed")
                self.navigator.replaceCurrentItems(self.settingsMenu())
            },
            .action("Haptik: \(wheelHaptics.label)") { [unowned self] in
                let all = WheelHaptics.allCases
                self.wheelHaptics = all[(self.wheelHaptics.rawValue + 1) % all.count]
                UserDefaults.standard.set(self.wheelHaptics.rawValue, forKey: "wheelHaptics")
                self.navigator.replaceCurrentItems(self.settingsMenu())
            },
            .action("Klickton: \(click.level.label)") { [unowned self] in
                let all = ClickSound.Level.allCases
                self.click.level = all[(self.click.level.rawValue + 1) % all.count]
                UserDefaults.standard.set(self.click.level.rawValue, forKey: "clickSound")
                self.click.play()
                self.navigator.replaceCurrentItems(self.settingsMenu())
            },
            .action("Sperrbildschirm: \(remote?.style.label ?? "–")") { [unowned self] in
                guard let remote = self.remote else { return }
                let all = RemoteControls.Style.allCases
                remote.style = all[((all.firstIndex(of: remote.style) ?? 0) + 1) % all.count]
                self.navigator.replaceCurrentItems(self.settingsMenu())
            },
            .action("Bibliothek neu einlesen") { [unowned self] in
                Task { await self.library.scan() }
            },
            .screen("Über", .about),
        ]
    }

    func eqMenu() -> [MenuItem] {
        EQPreset.allCases.map { preset in
            var item = MenuItem.action(preset.label) { [unowned self] in
                self.engine.setEQ(preset)
                UserDefaults.standard.set(preset.rawValue, forKey: "eqPreset")
                self.navigator.replaceCurrentItems(self.eqMenu())
            }
            if preset == engine.eqPreset { item = item.with(icon: "checkmark") }
            return item
        }
    }

    private var crossfadeLabel: String {
        engine.crossfadeSeconds == 0 ? "Aus (lückenlos)" : "\(Int(engine.crossfadeSeconds)) s"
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
        let next = all[((all.firstIndex(of: engine.repeatMode) ?? 0) + 1) % all.count]
        engine.setRepeatMode(next)
        UserDefaults.standard.set(next.rawValue, forKey: "repeatMode")
    }

    // MARK: Playback, On-The-Go, ratings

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

    /// Holding the center on a title opens a short choice (like the later original firmware).
    func showTrackOptions(_ track: Track) {
        navigator.push(title: track.title, content: .list([
            .action("Als Nächstes abspielen") { [unowned self] in
                self.engine.playNext(track)
                self.navigator.back()
                self.showToast("Wird als Nächstes gespielt")
            },
            .action("Zu On-The-Go hinzufügen") { [unowned self] in
                self.navigator.back()
                self.addToOnTheGo(track)
            },
            .action("Abbrechen") { [unowned self] in
                self.navigator.back()
            },
        ]))
    }

    func addToOnTheGo(_ track: Track) {
        onTheGo.append(track.id)
        UserDefaults.standard.set(onTheGo, forKey: "onTheGo")
        showToast("Zu On-The-Go hinzugefügt")
    }

    func rating(of track: Track) -> Int { ratings[track.id] ?? 0 }

    private func changeRating(by steps: Int) {
        guard let track = engine.current else { return }
        ratings[track.id] = min(max(rating(of: track) + steps, 0), 5)
        UserDefaults.standard.set(ratings, forKey: "ratings")
    }

    func showToast(_ text: String) {
        toast = text
        toastGeneration += 1
        let generation = toastGeneration
        Task {
            try? await Task.sleep(for: .milliseconds(1500))
            if generation == self.toastGeneration { self.toast = nil }
        }
    }

    // MARK: Wheel input

    func handle(_ event: WheelEvent) {
        switch event {
        case .rotate, .press: click.play()
        case .hold: break
        }
        if event == .hold(.menu) {
            leaveScreen()
            jumpLetter = nil
            navigator.backToRoot()
            return
        }
        switch navigator.current.screen {
        case .nowPlaying?:
            handleNowPlaying(event)
        case .coverFlow?:
            handleCoverFlow(event)
        case .search?:
            handleSearch(event)
        case .stopwatch?:
            handleStopwatch(event)
        case .alarmTime?:
            handleAlarmTime(event)
        case .voiceRecorder?:
            handleRecorder(event)
        case .note?:
            handleNote(event)
        case .importMusic? where event == .press(.center):
            showImporter = true
        default:
            handleList(event)
        }
    }

    /// Leaving a page with MENU (pressed or held): keeps what was entered or recorded there.
    private func leaveScreen() {
        switch navigator.current.screen {
        case .nowPlaying?:
            nowPlayingMode = .volume
            navigator.back()
        case .alarmTime?:
            alarmEditingMinutes = false
            navigator.back()
            changeAlarm { await $0.apply() }
        case .voiceRecorder?:
            let saved = recorder.stopAndSave()
            navigator.back()
            navigator.replaceCurrentItems(voiceMemoMenu())
            if saved { showToast("Sprachmemo gesichert") }
        case .note?:
            noteOffset = 0
            navigator.back()
        default:
            navigator.back()
        }
    }

    private func handleStopwatch(_ event: WheelEvent) {
        switch event {
        case .press(.playPause): stopwatch.toggle()
        case .press(.center): stopwatch.lapOrReset()
        case .press(.menu): navigator.back()
        default: break
        }
    }

    private func handleAlarmTime(_ event: WheelEvent) {
        switch event {
        case .rotate(let steps):
            if alarmEditingMinutes {
                alarm.minute = ((alarm.minute + steps) % 60 + 60) % 60
            } else {
                alarm.hour = ((alarm.hour + steps) % 24 + 24) % 24
            }
        case .press(.center):
            alarmEditingMinutes.toggle()
        case .press(.menu):
            leaveScreen()
        default:
            handleTransport(event)
        }
    }

    private func handleRecorder(_ event: WheelEvent) {
        switch event {
        case .press(.playPause), .press(.center):
            if recorder.state == .idle { engine.pause() }
            Task {
                await self.recorder.toggle()
                if let message = self.recorder.errorMessage {
                    self.recorder.errorMessage = nil
                    self.showToast(message)
                }
            }
        case .press(.menu):
            leaveScreen()
        default:
            break
        }
    }

    private func handleNote(_ event: WheelEvent) {
        switch event {
        case .rotate(let steps):
            noteOffset = min(max(noteOffset + CGFloat(steps) * 18, 0), noteMaxOffset)
        case .press(.menu):
            leaveScreen()
        default:
            handleTransport(event)
        }
    }

    private func handleList(_ event: WheelEvent) {
        switch event {
        case .rotate(let steps):
            rotateList(by: steps)
        case .press(.center):
            jumpLetter = nil
            navigator.select()
        case .press(.menu):
            jumpLetter = nil
            navigator.back()
        case .hold(.center):
            if let track = navigator.selectedItem?.track {
                showTrackOptions(track)
            } else {
                navigator.selectedItem?.onHold?()
            }
        default:
            handleTransport(event)
        }
    }

    private func handleNowPlaying(_ event: WheelEvent) {
        switch event {
        case .rotate(let steps):
            switch nowPlayingMode {
            case .volume:
                volume.change(by: Float(steps) * 0.03)
                lastVolumeChange = Date()
            case .scrub:
                scrubPosition = min(max(scrubPosition + Double(steps) * 2, 0), engine.duration)
                scheduleScrubSeek()
            case .rating:
                changeRating(by: steps)
            }
            if nowPlayingMode != .volume { scheduleModeReset() }
        case .press(.center):
            // Like the original: each press shows the next control.
            switch nowPlayingMode {
            case .volume:
                scrubPosition = engine.currentTime
                scrubTrackID = engine.current?.id
                nowPlayingMode = .scrub
            case .scrub:
                nowPlayingMode = .rating
            case .rating:
                nowPlayingMode = .volume
            }
            if nowPlayingMode != .volume { scheduleModeReset() }
        case .hold(.center):
            if let track = engine.current { addToOnTheGo(track) }
        case .press(.menu):
            leaveScreen()
        default:
            handleTransport(event)
        }
    }

    private func handleCoverFlow(_ event: WheelEvent) {
        let albums = library.albumEntries
        switch event {
        case .rotate(let steps):
            coverFlowIndex = min(max(coverFlowIndex + steps, 0), max(albums.count - 1, 0))
        case .press(.next):
            coverFlowIndex = min(coverFlowIndex + 1, max(albums.count - 1, 0))
        case .press(.previous):
            coverFlowIndex = max(coverFlowIndex - 1, 0)
        case .press(.center):
            guard albums.indices.contains(coverFlowIndex) else { return }
            let album = albums[coverFlowIndex]
            navigator.push(title: album.name,
                           content: .list(trackItems(library.tracks(album: album.name, artist: nil))))
        case .press(.menu):
            navigator.back()
        default:
            handleTransport(event)
        }
    }

    private func handleSearch(_ event: WheelEvent) {
        let count = Self.searchAlphabet.count
        switch event {
        case .rotate(let steps):
            searchLetterIndex = ((searchLetterIndex + steps) % count + count) % count
        case .press(.center):
            let letter = Self.searchAlphabet[searchLetterIndex]
            searchQuery += letter == "␣" ? " " : letter
        case .press(.next):
            searchQuery += " "
        case .press(.previous):
            if !searchQuery.isEmpty { searchQuery.removeLast() }
        case .press(.menu):
            // Like the original: MENU shows the result list; with an empty query it goes back.
            let results = searchResultItems()
            if results.isEmpty {
                navigator.back()
            } else {
                navigator.push(title: "Suchergebnisse", content: .list(results))
            }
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
        case .hold(.next): engine.seek(by: holdSeekStep())
        case .hold(.previous): engine.seek(by: -holdSeekStep())
        case .hold(.playPause): engine.pause()
        default: break
        }
    }

    /// Holding a skip button seeks slowly at first and faster the longer it is held, like the original.
    private func holdSeekStep() -> Double {
        let now = Date()
        holdStreak = now.timeIntervalSince(lastHold) < 0.5 ? holdStreak + 1 : 0
        lastHold = now
        switch holdStreak {
        case ..<8: return 2
        case ..<20: return 5
        default: return 10
        }
    }

    // MARK: Fast scroll by letter

    /// Fast spinning in a long list switches to jumping by first letter, like the original.
    private func rotateList(by steps: Int) {
        let page = navigator.current
        let now = Date()
        recentSteps = recentSteps.filter { now.timeIntervalSince($0) < 0.35 } + [now]

        guard page.items.count >= 25, jumpLetter != nil || recentSteps.count >= 6 else {
            navigator.move(by: steps)
            return
        }
        let target = Self.jumpTarget(in: page.items, from: page.selection, steps: steps)
        navigator.setSelection(target)
        jumpLetter = Self.initial(of: page.items[target].title)
        jumpGeneration += 1
        let generation = jumpGeneration
        Task {
            try? await Task.sleep(for: .milliseconds(800))
            if generation == self.jumpGeneration {
                self.jumpLetter = nil
                self.recentSteps = []
            }
        }
    }

    /// Row where the next group of titles with the same initial starts (or the previous one).
    /// Works from the current row, so lists in their own order never jump the wrong way.
    static func jumpTarget(in items: [MenuItem], from start: Int, steps: Int) -> Int {
        func groupStart(_ row: Int) -> Int {
            let letter = initial(of: items[row].title)
            var first = row
            while first > 0, initial(of: items[first - 1].title) == letter { first -= 1 }
            return first
        }
        var row = start
        for _ in 0..<abs(steps) {
            if steps > 0 {
                let letter = initial(of: items[row].title)
                guard let next = items[row...].firstIndex(where: { initial(of: $0.title) != letter }) else { break }
                row = next
            } else {
                let first = groupStart(row)
                row = first > 0 ? groupStart(first - 1) : 0
            }
        }
        return row
    }

    static func initial(of title: String) -> String {
        let folded = title.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
        guard let first = folded.uppercased().first, first.isLetter else { return "#" }
        return String(first)
    }

    /// Like the original: scrubbing and stars fall back to the volume bar after a few idle seconds.
    private func scheduleModeReset() {
        modeGeneration += 1
        let generation = modeGeneration
        Task {
            try? await Task.sleep(for: .seconds(4))
            guard generation == self.modeGeneration else { return }
            self.nowPlayingMode = .volume
        }
    }

    /// The position marker belongs to one track: when the next one starts, show its own position.
    private func leaveScrubIfTrackChanged() {
        guard nowPlayingMode == .scrub, scrubTrackID != engine.current?.id else { return }
        nowPlayingMode = .volume
    }

    /// Seeks once the wheel rests for a moment, instead of on every tick.
    private func scheduleScrubSeek() {
        scrubGeneration += 1
        let generation = scrubGeneration
        let trackID = engine.current?.id
        Task {
            try? await Task.sleep(for: .milliseconds(300))
            // The next track may have started in the meantime.
            guard generation == self.scrubGeneration, trackID == self.engine.current?.id else { return }
            self.engine.seek(to: self.scrubPosition)
        }
    }
}
