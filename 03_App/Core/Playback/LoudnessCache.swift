import AVFoundation
import Foundation

/// Loudness normalisation: measures each track once (RMS), stores a correction in dB.
/// Own simple ReplayGain-like approach; tags are not needed.
enum LoudnessCache {
    /// Target average level in dBFS.
    static let target: Float = -16
    static let maxGain: Float = 9

    private static var fileURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("loudness.json")
    }

    static func load() -> [String: Float] {
        guard let data = try? Data(contentsOf: fileURL),
              let dict = try? JSONDecoder().decode([String: Float].self, from: data) else { return [:] }
        return dict
    }

    static func save(_ gains: [String: Float]) {
        if let data = try? JSONEncoder().encode(gains) {
            try? data.write(to: fileURL, options: .atomic)
        }
    }

    /// Reads every 8th block of the file to keep it fast. Runs off the main thread.
    static func measureGain(url: URL) -> Float {
        guard let file = try? AVAudioFile(forReading: url) else { return 0 }
        let format = file.processingFormat
        let blockSize: AVAudioFrameCount = 16384
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: blockSize) else { return 0 }
        var sum: Double = 0
        var count: Int = 0
        var block = 0
        while file.framePosition < file.length {
            if block % 8 == 0 {
                do { try file.read(into: buffer, frameCount: blockSize) } catch { break }
                guard let channels = buffer.floatChannelData else { break }
                let frames = Int(buffer.frameLength)
                if frames == 0 { break }
                for c in 0..<Int(format.channelCount) {
                    let samples = channels[c]
                    for i in stride(from: 0, to: frames, by: 4) {
                        let s = Double(samples[i])
                        sum += s * s
                    }
                    count += (frames + 3) / 4
                }
            } else {
                file.framePosition = min(file.framePosition + AVAudioFramePosition(blockSize), file.length)
            }
            block += 1
        }
        guard count > 0, sum > 0 else { return 0 }
        let rms = sqrt(sum / Double(count))
        let level = Float(20 * log10(rms))
        return min(max(target - level, -maxGain), maxGain)
    }
}
