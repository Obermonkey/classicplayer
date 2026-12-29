import AVFoundation
import Foundation
import Observation

/// One player node with the bookkeeping for the file it plays.
/// Two decks allow crossfading; gapless playback uses a single deck.
final class Deck {
    let player = AVAudioPlayerNode()
    var file: AVAudioFile?
    var format: AVAudioFormat?
    /// Frame in the file where the scheduled segment starts (after a seek).
    var segmentStart: AVAudioFramePosition = 0
    /// Player timeline frames of tracks that already finished on this deck since `play()`.
    var timelineOffset: AVAudioFramePosition = 0
    /// Next track scheduled right behind the current one (gapless).
    var prepared: (index: Int, file: AVAudioFile)?
}

/// Plays a queue of tracks with AVAudioEngine (ADR-0006):
/// player decks → mixer → EQ → output.
/// Gapless when crossfade is off and both files share the same format.
@MainActor
@Observable
final class PlaybackEngine {
    enum RepeatMode: String, CaseIterable {
        case off, one, all
    }

    private(set) var queue: [Track] = []
    private(set) var index = 0
    private(set) var isPlaying = false
    private(set) var currentTime: Double = 0
    private(set) var duration: Double = 0
    private(set) var repeatMode: RepeatMode = .off
    /// 0 = off (gapless). Otherwise seconds of overlap between tracks.
    private(set) var crossfadeSeconds: Double = 0
    private(set) var eqPreset: EQPreset = .off
    private(set) var normalizeLoudness = false

    /// Increases whenever a new queue is set (the saved queue is only rewritten then).
    private(set) var queueVersion = 0

    var current: Track? { queue.indices.contains(index) ? queue[index] : nil }

    /// Called whenever track or play state changes (used for the lock screen).
    @ObservationIgnored var onChange: (() -> Void)?

    @ObservationIgnored private let engine = AVAudioEngine()
    @ObservationIgnored private let decks = [Deck(), Deck()]
    @ObservationIgnored private var active = 0
    @ObservationIgnored private let deckMixer = AVAudioMixerNode()
    @ObservationIgnored private let equalizer = AVAudioUnitEQ(numberOfBands: EQPreset.frequencies.count)
    /// Increases on every restart so callbacks of old segments are ignored.
    @ObservationIgnored private var token = 0
    @ObservationIgnored private var fading = false
    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored private var observers: [NSObjectProtocol] = []
    @ObservationIgnored private var gains = LoudnessCache.load()
    @ObservationIgnored private var measuring = Set<String>()

    private var deck: Deck { decks[active] }

    init() {
        for d in decks { engine.attach(d.player) }
        engine.attach(deckMixer)
        engine.attach(equalizer)
        engine.connect(deckMixer, to: equalizer, format: nil)
        engine.connect(equalizer, to: engine.mainMixerNode, format: nil)
        for (i, band) in equalizer.bands.enumerated() {
            band.filterType = .parametric
            band.frequency = EQPreset.frequencies[i]
            band.bandwidth = 1.0
            band.gain = 0
            band.bypass = false
        }
        equalizer.bypass = true
        configureSession()
        observeSystem()
    }

    // MARK: Settings

    func setRepeatMode(_ mode: RepeatMode) {
        repeatMode = mode
        reschedulePrepared()
    }

    func setCrossfade(_ seconds: Double) {
        crossfadeSeconds = seconds
        reschedulePrepared()
    }

    /// The following title is already scheduled in the last seconds of a track. If the
    /// queue or a setting changes then, the current track is scheduled again without it.
    private func reschedulePrepared() {
        guard deck.prepared != nil else { return }
        startTrack(at: index, playing: isPlaying, from: currentTime)
    }

    func setEQ(_ preset: EQPreset) {
        eqPreset = preset
        for (i, band) in equalizer.bands.enumerated() {
            band.gain = preset.gains[i]
        }
        updateGain()
    }

    func setNormalizeLoudness(_ on: Bool) {
        normalizeLoudness = on
        if on, let track = current { measureIfNeeded(track) }
        updateGain()
    }

    /// EQ preamp (avoids clipping) plus the per-track loudness correction.
    private func updateGain() {
        let preamp = -max(eqPreset.gains.max() ?? 0, 0)
        let trackGain = normalizeLoudness ? (current.flatMap { gains[$0.id] } ?? 0) : 0
        equalizer.globalGain = preamp + trackGain
        equalizer.bypass = eqPreset.isFlat && !normalizeLoudness
    }

    private func measureIfNeeded(_ track: Track) {
        guard normalizeLoudness, gains[track.id] == nil, !measuring.contains(track.id) else { return }
        measuring.insert(track.id)
        let url = track.url
        Task {
            let gain = await Task.detached(priority: .utility) { LoudnessCache.measureGain(url: url) }.value
            self.measuring.remove(track.id)
            self.gains[track.id] = gain
            LoudnessCache.save(self.gains)
            if self.current?.id == track.id { self.updateGain() }
        }
    }

    // MARK: Public controls

    func play(queue newQueue: [Track], startAt start: Int, shuffled: Bool) {
        guard newQueue.indices.contains(start) else { return }
        updateBookmark()
        var q = newQueue
        var first = start
        if shuffled {
            let chosen = q.remove(at: start)
            q.shuffle()
            q.insert(chosen, at: 0)
            first = 0
        }
        // Titles marked "Als Nächstes" stay: they follow the chosen title, then the new list.
        let pending = Array(queue[upNext])
        q.insert(contentsOf: pending, at: first + 1)
        upNext = (first + 1)..<(first + 1 + pending.count)
        queue = q
        queueVersion += 1
        startTrack(at: first, playing: true, from: bookmarkStart(first))
    }

    // MARK: Als Nächstes

    /// Queue positions of the marked titles that have not been played yet.
    @ObservationIgnored private var upNext = 0..<0

    /// Changes the current position; marked titles that were reached or skipped are done.
    private func moveTo(_ newIndex: Int) {
        index = newIndex
        if newIndex >= upNext.lowerBound {
            upNext = min(newIndex + 1, upNext.upperBound)..<upNext.upperBound
        }
    }

    /// Plays the track after the current one; several marked tracks line up in order.
    func playNext(_ track: Track) {
        guard current != nil else {
            play(queue: [track], startAt: 0, shuffled: false)
            return
        }
        let position = upNext.isEmpty ? index + 1 : upNext.upperBound
        queue.insert(track, at: position)
        upNext = (upNext.isEmpty ? position : upNext.lowerBound)..<(position + 1)
        queueVersion += 1
        reschedulePrepared()
        onChange?()
    }

    func togglePlayPause() {
        isPlaying ? pause() : resume()
    }

    func pause() {
        guard isPlaying else { return }
        if fading { finishFade() }
        deck.player.pause()
        isPlaying = false
        stopTimer()
        onChange?()
        scheduleIdleStop()
    }

    func resume() {
        guard current != nil else { return }
        // After an interruption the system may have stopped the engine: start the track
        // again at the same position instead of relying on the old schedule.
        guard deck.file != nil, engine.isRunning else {
            startTrack(at: index, playing: true, from: currentTime)
            return
        }
        deck.player.play()
        isPlaying = true
        idleGeneration += 1
        startTimer()
        onChange?()
    }

    func next() {
        updateBookmark()
        if index + 1 < queue.count {
            startTrack(at: index + 1, playing: isPlaying, from: bookmarkStart(index + 1))
        } else if repeatMode == .all, !queue.isEmpty {
            startTrack(at: 0, playing: isPlaying, from: bookmarkStart(0))
        }
    }

    /// Like the original: back to the start of the track, or to the previous one in the first seconds.
    func previous() {
        updateBookmark()
        if currentTime > 3 || index == 0 {
            seek(to: 0)
        } else {
            startTrack(at: index - 1, playing: isPlaying, from: bookmarkStart(index - 1))
        }
    }

    func seek(to time: Double) {
        guard current != nil else { return }
        let target = min(max(time, 0), max(duration - 0.5, 0))
        startTrack(at: index, playing: isPlaying, from: target)
    }

    func seek(by delta: Double) {
        seek(to: currentTime + delta)
    }

    // MARK: Scheduling

    private func startTrack(at newIndex: Int, playing: Bool, from time: Double) {
        // Unreadable or empty files are skipped.
        var target = newIndex
        var opened: AVAudioFile?
        while opened == nil, queue.indices.contains(target) {
            if let file = try? AVAudioFile(forReading: queue[target].url), file.length > 0 {
                opened = file
            } else {
                target += 1
            }
        }
        guard let f = opened else {
            stopAtEnd()
            return
        }
        token += 1
        fading = false
        for d in decks {
            d.player.stop()
            d.prepared = nil
        }
        moveTo(target)
        let d = deck
        let rate = f.processingFormat.sampleRate
        duration = Double(f.length) / rate
        let startTime = target == newIndex ? time : 0
        let startFrame = min(max(AVAudioFramePosition(startTime * rate), 0), f.length - 1)
        d.segmentStart = startFrame
        d.timelineOffset = 0
        currentTime = Double(startFrame) / rate
        connect(d, format: f.processingFormat)
        updateGain()
        do {
            try startEngineIfNeeded()
        } catch {
            // No audio right now (e.g. during a call): stay paused on this track.
            // Without a file, resume() starts it again from here.
            d.file = nil
            isPlaying = false
            stopTimer()
            onChange?()
            return
        }
        d.file = f
        d.player.volume = 1
        decks[1 - active].player.volume = 0
        schedule(f, on: active, from: startFrame, index: target)
        prepareTried = false
        measureIfNeeded(queue[target])
        if playing {
            d.player.play()
            isPlaying = true
            idleGeneration += 1
            startTimer()
        } else {
            isPlaying = false
            stopTimer()
            scheduleIdleStop()
        }
        onChange?()
    }

    private func schedule(_ f: AVAudioFile, on deckIndex: Int, from startFrame: AVAudioFramePosition, index trackIndex: Int) {
        let frames = AVAudioFrameCount(max(f.length - startFrame, 0))
        guard frames > 0 else { return }
        let currentToken = token
        decks[deckIndex].player.scheduleSegment(f, startingFrame: startFrame, frameCount: frames, at: nil,
                                                completionCallbackType: .dataPlayedBack) { [weak self] _ in
            Task { @MainActor in
                self?.segmentFinished(token: currentToken, index: trackIndex, deck: deckIndex)
            }
        }
    }

    private var upcomingIndex: Int? {
        if repeatMode == .one { return nil }
        if index + 1 < queue.count { return index + 1 }
        if repeatMode == .all, !queue.isEmpty { return 0 }
        return nil
    }

    /// Gapless: the following track is scheduled right behind the current one on the same deck,
    /// but only in its last seconds, so "Als Nächstes" can still change what comes next until then.
    @ObservationIgnored private var prepareTried = false
    static let prepareLeadTime: Double = 15

    private func prepareNext() {
        guard !prepareTried else { return }
        prepareTried = true
        guard crossfadeSeconds == 0,
              let n = upcomingIndex,
              // A bookmarked track starts in the middle; segmentFinished() takes care of it.
              bookmarkStart(n) == 0,
              let f = try? AVAudioFile(forReading: queue[n].url), f.length > 0,
              f.processingFormat == deck.format else { return }
        schedule(f, on: active, from: 0, index: n)
        deck.prepared = (n, f)
        measureIfNeeded(queue[n])
    }

    private func segmentFinished(token finishedToken: Int, index finishedIndex: Int, deck deckIndex: Int) {
        guard finishedToken == token, finishedIndex == index, deckIndex == active else { return }
        clearBookmark(at: finishedIndex)
        let d = deck
        if let next = d.prepared, let old = d.file {
            d.timelineOffset += old.length - d.segmentStart
            d.file = next.file
            d.segmentStart = 0
            d.prepared = nil
            moveTo(next.index)
            duration = Double(next.file.length) / next.file.processingFormat.sampleRate
            currentTime = 0
            prepareTried = false
            updateGain()
            onChange?()
        } else if repeatMode == .one {
            startTrack(at: index, playing: true, from: 0)
        } else if let n = upcomingIndex {
            startTrack(at: n, playing: true, from: bookmarkStart(n))
        } else {
            stopAtEnd()
        }
    }

    // MARK: Crossfade

    private func beginCrossfade() {
        guard !fading, let n = upcomingIndex,
              let f = try? AVAudioFile(forReading: queue[n].url), f.length > 0 else { return }
        clearBookmark(at: index)
        let oldIndex = active
        let newIndex = 1 - active
        let newDeck = decks[newIndex]
        let rate = f.processingFormat.sampleRate
        let startFrame = min(AVAudioFramePosition(bookmarkStart(n) * rate), f.length - 1)
        newDeck.player.stop()
        connect(newDeck, format: f.processingFormat)
        fading = true
        newDeck.file = f
        newDeck.segmentStart = startFrame
        newDeck.timelineOffset = 0
        newDeck.prepared = nil
        newDeck.player.volume = 0
        schedule(f, on: newIndex, from: startFrame, index: n)
        newDeck.player.play()

        active = newIndex
        moveTo(n)
        duration = Double(f.length) / rate
        currentTime = Double(startFrame) / rate
        prepareTried = false
        updateGain()
        measureIfNeeded(queue[n])
        onChange?()

        let fadeToken = token
        let steps = max(Int(crossfadeSeconds / 0.05), 1)
        Task {
            for step in 1...steps {
                try? await Task.sleep(for: .milliseconds(50))
                guard fadeToken == self.token, self.fading else { return }
                let level = Float(step) / Float(steps)
                self.decks[newIndex].player.volume = level
                self.decks[oldIndex].player.volume = 1 - level
            }
            self.finishFade()
        }
    }

    /// Ends a crossfade: only the new track stays, at full volume.
    private func finishFade() {
        fading = false
        let old = decks[1 - active]
        old.player.stop()
        old.file = nil
        deck.player.volume = 1
    }

    private func stopAtEnd() {
        token += 1
        fading = false
        for d in decks {
            d.player.stop()
            d.prepared = nil
            d.file = nil
        }
        isPlaying = false
        currentTime = 0
        stopTimer()
        onChange?()
        scheduleIdleStop()
    }

    // MARK: Engine and session

    private func connect(_ d: Deck, format: AVAudioFormat) {
        guard format != d.format else { return }
        let bus = d === decks[0] ? 0 : 1
        engine.connect(d.player, to: deckMixer, fromBus: 0, toBus: bus, format: format)
        d.format = format
    }

    private func startEngineIfNeeded() throws {
        guard !engine.isRunning else { return }
        try AVAudioSession.sharedInstance().setActive(true)
        engine.prepare()
        try engine.start()
    }

    private func configureSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default)
        try? session.setActive(true)
    }

    private func observeSystem() {
        let center = NotificationCenter.default
        observers.append(center.addObserver(forName: AVAudioSession.interruptionNotification,
                                            object: nil, queue: .main) { [weak self] note in
            let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
            let optionsRaw = note.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
            let reasonRaw = note.userInfo?[AVAudioSessionInterruptionReasonKey] as? UInt
            MainActor.assumeIsolated {
                guard let self, let raw, let type = AVAudioSession.InterruptionType(rawValue: raw) else { return }
                self.handleInterruption(type, options: AVAudioSession.InterruptionOptions(rawValue: optionsRaw),
                                        reason: reasonRaw.flatMap(AVAudioSession.InterruptionReason.init))
            }
        })
        // Headphones unplugged or Bluetooth gone: pause, like the original.
        observers.append(center.addObserver(forName: AVAudioSession.routeChangeNotification,
                                            object: nil, queue: .main) { [weak self] note in
            let raw = note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt
            MainActor.assumeIsolated {
                if let raw, AVAudioSession.RouteChangeReason(rawValue: raw) == .oldDeviceUnavailable {
                    self?.pause()
                }
            }
        })
        // Output changed (e.g. Bluetooth connected): the engine stops itself, so restart in place.
        observers.append(center.addObserver(forName: .AVAudioEngineConfigurationChange,
                                            object: engine, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self, self.current != nil else { return }
                for d in self.decks { d.format = nil }
                self.startTrack(at: self.index, playing: self.isPlaying, from: self.currentTime)
            }
        })
    }

    // MARK: Interruptions (calls, Siri, system overlays)

    /// Whether music was playing when the current interruption began.
    @ObservationIgnored private var interruptedWhilePlaying = false
    @ObservationIgnored private var interruptionStart: Date?

    private func handleInterruption(_ type: AVAudioSession.InterruptionType,
                                    options: AVAudioSession.InterruptionOptions,
                                    reason: AVAudioSession.InterruptionReason?) {
        switch type {
        case .began:
            // Delivered late for a suspension that already ended: nothing to do.
            if reason == .appWasSuspended { return }
            interruptedWhilePlaying = isPlaying
            interruptionStart = Date()
            if isPlaying { pause() }
        case .ended:
            // Only continue if we were playing before; never start music that was paused
            // (bug 13.12.2026: toggling Guided Access started paused music).
            let shouldContinue = interruptedWhilePlaying && options.contains(.shouldResume)
            interruptedWhilePlaying = false
            interruptionStart = nil
            if shouldContinue { resume() }
        @unknown default:
            break
        }
    }

    /// App back in front. Some system overlays (e.g. Guided Access) begin an interruption
    /// but never end it; if it was short and we were playing, continue.
    func appBecameActive() {
        guard interruptedWhilePlaying, let start = interruptionStart,
              Date().timeIntervalSince(start) < 30 else { return }
        interruptedWhilePlaying = false
        interruptionStart = nil
        resume()
    }

    // MARK: Bookmarks (R08)

    /// Long tracks (DJ mixes, sets) remember where they were left, like audiobooks on the original.
    static let bookmarkMinDuration: Double = 10 * 60
    /// Saved by AppModel (no didSet on observed properties).
    var bookmarksOn = UserDefaults.standard.object(forKey: "bookmarksOn") as? Bool ?? true
    @ObservationIgnored private var bookmarks: [String: Double] =
        (UserDefaults.standard.dictionary(forKey: "bookmarks") as? [String: Double]) ?? [:]

    /// Start position for a track that is started anew (not a seek within it).
    private func bookmarkStart(_ trackIndex: Int) -> Double {
        guard bookmarksOn, queue.indices.contains(trackIndex) else { return 0 }
        return bookmarks[queue[trackIndex].id] ?? 0
    }

    /// A track that played to the end starts from the beginning next time.
    private func clearBookmark(at trackIndex: Int) {
        guard queue.indices.contains(trackIndex), bookmarks[queue[trackIndex].id] != nil else { return }
        bookmarks[queue[trackIndex].id] = nil
        UserDefaults.standard.set(bookmarks, forKey: "bookmarks")
    }

    /// Stores the position of the current long track; cleared near start and end.
    func updateBookmark() {
        guard bookmarksOn, let track = current, duration >= Self.bookmarkMinDuration else { return }
        if currentTime < 30 || currentTime > duration - 30 {
            guard bookmarks[track.id] != nil else { return }
            bookmarks[track.id] = nil
        } else {
            bookmarks[track.id] = currentTime
        }
        UserDefaults.standard.set(bookmarks, forKey: "bookmarks")
    }

    // MARK: Restore after launch

    /// Loads a saved queue, paused at the saved position (like the original after waking up).
    func restore(queue saved: [Track], index savedIndex: Int, time: Double) {
        guard saved.indices.contains(savedIndex) else { return }
        upNext = 0..<0
        queue = saved
        queueVersion += 1
        startTrack(at: savedIndex, playing: false, from: time)
    }

    // MARK: Time

    /// Screen off or app in the background: nobody sees the time, so tick only once a second
    /// (still enough for crossfade and lock screen).
    @ObservationIgnored private var inBackground = false

    func setBackground(_ background: Bool) {
        guard background != inBackground else { return }
        inBackground = background
        if timer != nil {
            stopTimer()
            startTimer()
        }
    }

    /// Battery: while paused the audio hardware would keep running. After a minute of pause
    /// the engine is stopped; play starts it again at the same position (resume() handles it).
    @ObservationIgnored private var idleGeneration = 0

    private func scheduleIdleStop() {
        idleGeneration += 1
        let generation = idleGeneration
        Task {
            try? await Task.sleep(for: .seconds(60))
            guard generation == self.idleGeneration, !self.isPlaying, !self.fading,
                  self.engine.isRunning else { return }
            self.engine.stop()
        }
    }

    private func startTimer() {
        guard timer == nil else { return }
        timer = Timer.scheduledTimer(withTimeInterval: inBackground ? 1.0 : 0.25, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func tick() {
        let d = deck
        guard isPlaying, let f = d.file,
              let nodeTime = d.player.lastRenderTime,
              let playerTime = d.player.playerTime(forNodeTime: nodeTime) else { return }
        let frames = playerTime.sampleTime - d.timelineOffset + d.segmentStart
        currentTime = min(max(Double(frames) / f.processingFormat.sampleRate, 0), duration)
        if crossfadeSeconds == 0, d.prepared == nil, duration - currentTime <= Self.prepareLeadTime {
            prepareNext()
        }
        if crossfadeSeconds > 0, !fading, duration > crossfadeSeconds * 2,
           duration - currentTime <= crossfadeSeconds {
            beginCrossfade()
        }
    }
}
