import Foundation

/// Equalizer presets (own values). Ten bands, gains in dB.
enum EQPreset: String, CaseIterable {
    case off, bassBoost, bassReduce, trebleBoost, trebleReduce, vocal, loudness, dance, electronic, hipHop, rock, jazz, classical, acoustic, spokenWord, smallSpeakers

    static let frequencies: [Float] = [32, 64, 125, 250, 500, 1000, 2000, 4000, 8000, 16000]

    var label: String {
        switch self {
        case .off: return "Aus"
        case .bassBoost: return "Mehr Bass"
        case .bassReduce: return "Weniger Bass"
        case .trebleBoost: return "Mehr Höhen"
        case .trebleReduce: return "Weniger Höhen"
        case .vocal: return "Stimme"
        case .loudness: return "Loudness"
        case .dance: return "Dance"
        case .electronic: return "Elektronisch"
        case .hipHop: return "Hip-Hop"
        case .rock: return "Rock"
        case .jazz: return "Jazz"
        case .classical: return "Klassik"
        case .acoustic: return "Akustik"
        case .spokenWord: return "Hörbuch"
        case .smallSpeakers: return "Kleine Lautsprecher"
        }
    }

    var gains: [Float] {
        switch self {
        case .off: return [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
        case .bassBoost: return [6, 5, 4, 2, 0, 0, 0, 0, 0, 0]
        case .bassReduce: return [-6, -5, -4, -2, 0, 0, 0, 0, 0, 0]
        case .trebleBoost: return [0, 0, 0, 0, 0, 1, 2, 4, 5, 6]
        case .trebleReduce: return [0, 0, 0, 0, 0, -1, -2, -4, -5, -6]
        case .vocal: return [-2, -2, -1, 1, 3, 4, 3, 2, 0, -1]
        case .loudness: return [5, 4, 2, 0, -1, -1, 0, 2, 4, 5]
        case .dance: return [5, 4, 2, 0, 0, -1, 0, 2, 3, 3]
        case .electronic: return [5, 4, 1, 0, -2, 1, 0, 1, 4, 5]
        case .hipHop: return [5, 4, 2, 3, -1, -1, 1, 0, 2, 3]
        case .rock: return [5, 4, 3, 1, -1, -1, 1, 3, 4, 5]
        case .jazz: return [3, 2, 1, 2, -1, -1, 0, 1, 2, 3]
        case .classical: return [4, 3, 2, 1, 0, 0, 0, 1, 2, 3]
        case .acoustic: return [4, 4, 3, 1, 2, 1, 3, 3, 3, 2]
        case .spokenWord: return [-3, -2, -1, 1, 3, 4, 4, 2, 0, -2]
        case .smallSpeakers: return [6, 5, 4, 2, 1, 0, 0, -1, -2, -3]
        }
    }

    var isFlat: Bool { gains.allSatisfy { $0 == 0 } }
}
