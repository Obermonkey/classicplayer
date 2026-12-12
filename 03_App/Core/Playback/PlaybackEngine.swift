import AVFoundation
import Foundation
import Observation

/// Plays a queue of tracks with AVAudioEngine (ADR-0006).
/// The next track is scheduled right behind the current one, so playback is gapless
/// as long as both files share the same audio format.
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
    var repeatMode: RepeatMode = .off

    var current: Track? { queue.indices.contains(index) ? queue[index] : nil }

    /// Called whenever track or play state changes (used for the lock screen).
    @ObservationIgnored var onChange: (() -> Void)?

    @ObservationIgnored private let engine = AVAudioEngine()
    @ObservationIgnored private let player = AVAudioPlayerNode()
    @ObservationIgnored let equalizer = AVAudioUnitEQ(numberOfBands: 10)
    @ObservationIgnored private var file: AVAudioFile?
    @ObservationIgnored private var connectedFormat: AVAudioFormat?
    /// Frame in the current file where the scheduled segment starts (after a seek).
    @ObservationIgnored private var segmentStart: AVAudioFramePosition = 0
    /// Player timeline frames that belong to tracks already finished since the last `play()`.
    @ObservationIgnored private var timelineOffset: AVAudioFramePosition = 0
    /// Increases on every restart so callbacks of old segments are ignored.
    @ObservationIgnored private var token = 0
    @ObservationIgnored private var prepared: (index: Int, file: AVAudioFile)?
    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored private var observers: [NSObjectProtocol] = []

    init() {
        engine.attach(player)
        engine.attach(equalizer)
        equalizer.bypass = true
        configureSession()
        observeSystem()
    }

    // MARK: Public controls

    func play(queue newQueue: [Track], startAt start: Int, shuffled: Bool) {
        guard newQueue.indices.contains(start) else { return }
        var q = newQueue
        var first = start
        if shuffled {
            let chosen = q.remove(at: start)
            q.shuffle()
            q.insert(chosen, at: 0)
            first = 0
        }
        queue = q
        startTrack(at: first, playing: true, from: 0)
    }

    func togglePlayPause() {
        isPlaying ? pause() : resume()
    }

    func pause() {
        guard isPlaying else { return }
        player.pause()
        isPlaying = false
        stopTimer()
        onChange?()
    }

    func resume() {
        guard current != nil else { return }
        guard file != nil else {
            startTrack(at: index, playing: true, from: currentTime)
            return
        }
        do {
            try startEngineIfNeeded()
            player.play()
            isPlaying = true
            startTimer()
            onChange?()
        } catch {
            startTrack(at: index, playing: true, from: currentTime)
        }
    }

    func next() {
        if index + 1 < queue.count {
            startTrack(at: index + 1, playing: isPlaying, from: 0)
        } else if repeatMode == .all, !queue.isEmpty {
            startTrack(at: 0, playing: isPlaying, from: 0)
        }
    }

    /// Like the original: back to the start of the track, or to the previous one in the first seconds.
    func previous() {
        if currentTime > 3 || index == 0 {
            seek(to: 0)
        } else {
            startTrack(at: index - 1, playing: isPlaying, from: 0)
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
        guard queue.indices.contains(newIndex) else {
            stopAtEnd()
            return
        }
        token += 1
        player.stop()
        prepared = nil
        index = newIndex
        do {
            let f = try AVAudioFile(forReading: queue[newIndex].url)
            file = f
            try connect(format: f.processingFormat)
            try startEngineIfNeeded()
            let rate = f.processingFormat.sampleRate
            duration = Double(f.length) / rate
            let startFrame = min(max(AVAudioFramePosition(time * rate), 0), max(f.length - 1, 0))
            segmentStart = startFrame
            timelineOffset = 0
            currentTime = Double(startFrame) / rate
            schedule(f, from: startFrame, index: newIndex)
            prepareNext()
            if playing {
                player.play()
                isPlaying = true
                startTimer()
            } else {
                isPlaying = false
                stopTimer()
            }
            onChange?()
        } catch {
            // Unreadable file: skip it.
            if newIndex + 1 < queue.count {
                startTrack(at: newIndex + 1, playing: playing, from: 0)
            } else {
                stopAtEnd()
            }
        }
    }

    private func schedule(_ f: AVAudioFile, from startFrame: AVAudioFramePosition, index trackIndex: Int) {
        let frames = AVAudioFrameCount(max(f.length - startFrame, 0))
        guard frames > 0 else { return }
        let currentToken = token
        player.scheduleSegment(f, startingFrame: startFrame, frameCount: frames, at: nil,
                               completionCallbackType: .dataPlayedBack) { [weak self] _ in
            Task { @MainActor in
                self?.segmentFinished(token: currentToken, index: trackIndex)
            }
        }
    }

    private var upcomingIndex: Int? {
        if repeatMode == .one { return nil }
        if index + 1 < queue.count { return index + 1 }
        if repeatMode == .all, !queue.isEmpty { return 0 }
        return nil
    }

    /// Schedules the following track right behind the current one (gapless).
    private func prepareNext() {
        guard let n = upcomingIndex,
              let f = try? AVAudioFile(forReading: queue[n].url),
              f.processingFormat == connectedFormat else { return }
        schedule(f, from: 0, index: n)
        prepared = (n, f)
    }

    private func segmentFinished(token finishedToken: Int, index finishedIndex: Int) {
        guard finishedToken == token, finishedIndex == index else { return }
        if let next = prepared, let old = file {
            timelineOffset += old.length - segmentStart
            file = next.file
            index = next.index
            segmentStart = 0
            prepared = nil
            duration = Double(next.file.length) / next.file.processingFormat.sampleRate
            currentTime = 0
            prepareNext()
            onChange?()
        } else if repeatMode == .one {
            startTrack(at: index, playing: true, from: 0)
        } else if let n = upcomingIndex {
            startTrack(at: n, playing: true, from: 0)
        } else {
            stopAtEnd()
        }
    }

    private func stopAtEnd() {
        token += 1
        player.stop()
        prepared = nil
        file = nil
        isPlaying = false
        currentTime = 0
        stopTimer()
        onChange?()
    }

    // MARK: Engine and session

    private func connect(format: AVAudioFormat) throws {
        guard format != connectedFormat else { return }
        if engine.isRunning { engine.stop() }
        engine.connect(player, to: equalizer, format: format)
        engine.connect(equalizer, to: engine.mainMixerNode, format: format)
        connectedFormat = format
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
            MainActor.assumeIsolated {
                guard let self, let raw, let type = AVAudioSession.InterruptionType(rawValue: raw) else { return }
                if type == .began {
                    self.pause()
                } else if AVAudioSession.InterruptionOptions(rawValue: optionsRaw).contains(.shouldResume) {
                    self.resume()
                }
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
                self.connectedFormat = nil
                self.startTrack(at: self.index, playing: self.isPlaying, from: self.currentTime)
            }
        })
    }

    // MARK: Time

    private func startTimer() {
        guard timer == nil else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func tick() {
        guard isPlaying, let f = file,
              let nodeTime = player.lastRenderTime,
              let playerTime = player.playerTime(forNodeTime: nodeTime) else { return }
        let frames = playerTime.sampleTime - timelineOffset + segmentStart
        currentTime = min(max(Double(frames) / f.processingFormat.sampleRate, 0), duration)
    }
}
