import AVFoundation
import Foundation

/// Own click sound for the wheel (synthesized, no recorded or third-party sound).
/// A very short tone burst with a sharp attack, generated once as WAV data in memory.
@MainActor
final class ClickSound {
    enum Level: Int, CaseIterable {
        case off, quiet, loud

        var label: String {
            switch self {
            case .off: return "Aus"
            case .quiet: return "Leise"
            case .loud: return "Laut"
            }
        }

        var volume: Float {
            switch self {
            case .off: return 0
            case .quiet: return 0.25
            case .loud: return 0.7
            }
        }
    }

    var level: Level {
        didSet { applyVolume() }
    }

    private var players: [AVAudioPlayer] = []
    private var next = 0

    init(level: Level) {
        self.level = level
        let data = Self.makeClick()
        // Several players so fast spinning does not cut clicks off.
        for _ in 0..<4 {
            if let p = try? AVAudioPlayer(data: data) {
                p.prepareToPlay()
                players.append(p)
            }
        }
        applyVolume()
    }

    func play() {
        guard level != .off, !players.isEmpty else { return }
        let p = players[next]
        next = (next + 1) % players.count
        p.currentTime = 0
        p.play()
    }

    private func applyVolume() {
        for p in players { p.volume = level.volume }
    }

    /// 6 ms: mix of a 2.8 kHz tone and a little noise, exponential decay. 16-bit mono WAV.
    private static func makeClick() -> Data {
        let rate = 44_100
        let count = rate * 6 / 1000
        var samples = [Int16]()
        samples.reserveCapacity(count)
        var seed: UInt32 = 12345
        for i in 0..<count {
            let t = Double(i) / Double(rate)
            let envelope = exp(-t * 900)
            seed = seed &* 1_103_515_245 &+ 12345
            let noise = Double(Int32(bitPattern: seed >> 1) % 1000) / 1000
            let tone = sin(2 * .pi * 2800 * t)
            let value = (0.75 * tone + 0.25 * noise) * envelope
            samples.append(Int16(max(min(value, 1), -1) * 30000))
        }
        var data = Data()
        func append<T>(_ value: T) { withUnsafeBytes(of: value) { data.append(contentsOf: $0) } }
        let byteCount = UInt32(samples.count * 2)
        data.append(contentsOf: Array("RIFF".utf8)); append(UInt32(36 + byteCount).littleEndian)
        data.append(contentsOf: Array("WAVE".utf8))
        data.append(contentsOf: Array("fmt ".utf8)); append(UInt32(16).littleEndian)
        append(UInt16(1).littleEndian); append(UInt16(1).littleEndian)
        append(UInt32(rate).littleEndian); append(UInt32(rate * 2).littleEndian)
        append(UInt16(2).littleEndian); append(UInt16(16).littleEndian)
        data.append(contentsOf: Array("data".utf8)); append(byteCount.littleEndian)
        for s in samples { append(s.littleEndian) }
        return data
    }
}

/// Wheel feel settings (sensitivity and haptics), stored in UserDefaults.
enum WheelSpeed: Int, CaseIterable {
    case normal, fast, slow

    var label: String {
        switch self {
        case .slow: return "Langsam"
        case .normal: return "Normal"
        case .fast: return "Schnell"
        }
    }

    /// Angle per step in radians (normal = 15°).
    var stepAngle: Double {
        switch self {
        case .slow: return .pi / 9
        case .normal: return .pi / 12
        case .fast: return .pi / 16
        }
    }
}

enum WheelHaptics: Int, CaseIterable {
    case normal, strong, off

    var label: String {
        switch self {
        case .normal: return "Normal"
        case .strong: return "Stark"
        case .off: return "Aus"
        }
    }

    var intensity: CGFloat {
        switch self {
        case .normal: return 0.7
        case .strong: return 1.0
        case .off: return 0
        }
    }
}
