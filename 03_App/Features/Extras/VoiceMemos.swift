import AVFoundation
import Foundation
import Observation
import SwiftUI

/// Voice memos: records with the microphone into Documents/Sprachmemos (m4a).
/// Play/Pause or center starts and pauses, MENU stops and saves (like the original).
@MainActor
@Observable
final class VoiceMemoRecorder {
    enum State { case idle, recording, paused }

    static let folderName = "Sprachmemos"
    static var folder: URL { MusicStorage.root.appendingPathComponent(folderName, isDirectory: true) }

    private(set) var state: State = .idle
    var errorMessage: String?
    private var recorder: AVAudioRecorder?

    var currentTime: Double { recorder?.currentTime ?? 0 }

    func toggle() async {
        switch state {
        case .idle: await start()
        case .recording:
            recorder?.pause()
            state = .paused
        case .paused:
            recorder?.record()
            state = .recording
        }
    }

    private func start() async {
        guard await AVAudioApplication.requestRecordPermission() else {
            errorMessage = "Mikrofon nicht erlaubt (Einstellungen › MyPod)"
            return
        }
        do {
            try FileManager.default.createDirectory(at: Self.folder, withIntermediateDirectories: true)
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetoothA2DP])
            try session.setActive(true)
            let f = DateFormatter()
            f.dateFormat = "yyyy-MM-dd HH.mm.ss"
            let url = Self.folder.appendingPathComponent("Memo \(f.string(from: Date())).m4a")
            let settings: [String: Any] = [
                AVFormatIDKey: kAudioFormatMPEG4AAC,
                AVSampleRateKey: 44_100,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
            ]
            let r = try AVAudioRecorder(url: url, settings: settings)
            guard r.record() else { throw CocoaError(.fileWriteUnknown) }
            recorder = r
            state = .recording
        } catch {
            errorMessage = "Aufnahme nicht möglich"
            restoreSession()
        }
    }

    /// Stops and keeps the file. Returns true if something was saved.
    @discardableResult
    func stopAndSave() -> Bool {
        guard let r = recorder else { return false }
        r.stop()
        recorder = nil
        state = .idle
        restoreSession()
        return true
    }

    private func restoreSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default)
        try? session.setActive(true)
    }

    /// Saved memos, newest first.
    static func memos() -> [Track] {
        let keys: [URLResourceKey] = [.contentModificationDateKey, .fileSizeKey]
        let urls = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: keys,
                                                                   options: [.skipsHiddenFiles])) ?? []
        return urls
            .filter { MusicStorage.audioExtensions.contains($0.pathExtension.lowercased()) }
            .map { url in
                let values = try? url.resourceValues(forKeys: Set(keys))
                return Track(id: "\(folderName)/\(url.lastPathComponent)",
                             title: url.deletingPathExtension().lastPathComponent,
                             artist: "Sprachmemo", album: "Sprachmemos", genre: "",
                             trackNumber: 0, duration: 0,
                             fileSize: Int64(values?.fileSize ?? 0),
                             modified: values?.contentModificationDate ?? .distantPast)
            }
            .sorted { $0.modified > $1.modified }
    }
}

struct VoiceRecorderView: View {
    let recorder: VoiceMemoRecorder

    var body: some View {
        // Battery: only ticks while recording.
        TimelineView(.animation(minimumInterval: 0.2, paused: recorder.state != .recording)) { _ in
            VStack(spacing: 10) {
                Circle()
                    .fill(recorder.state == .recording ? Color(red: 0.85, green: 0.1, blue: 0.1) : Color(white: 0.7))
                    .frame(width: 34, height: 34)
                    .overlay(Circle().stroke(Color(white: 0.3), lineWidth: 1))
                Text(statusText)
                    .playerFont(15, .bold)
                Text(NowPlayingView.format(recorder.currentTime))
                    .playerFont(30, .bold)
                    .monospacedDigit()
                Text(recorder.state == .idle ? "Play/Pause: Aufnahme starten"
                                             : "Play/Pause: Pause · MENU: Stoppen und sichern")
                    .playerFont(11, .bold)
                    .foregroundStyle(Color(white: 0.4))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .foregroundStyle(Color.black)
        }
    }

    private var statusText: String {
        switch recorder.state {
        case .idle: return "Bereit"
        case .recording: return "Aufnahme"
        case .paused: return "Pause"
        }
    }
}
