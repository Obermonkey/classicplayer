import CoreGraphics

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
