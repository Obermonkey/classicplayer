import CoreMotion
import Observation
import SwiftUI
import UIKit

/// A light above and in front of the device. Tilting the iPhone moves the highlights a little,
/// as if turning a real player in the light. Kept deliberately subtle and cheap:
/// - motion runs only while the app is in front, the effect is on, Low Power Mode is off
///   and "Reduce Motion" is off; otherwise the light stays at its resting place,
/// - only tilting is followed: a slow baseline follows the way the phone is held, so the
///   highlights rest in their normal place whatever the posture and only move while tilting,
/// - values are smoothed and published only in steps of 1 %, so a phone held still
///   causes no redraws at all,
/// - only the small sheen layers read the light; the screen content never redraws because of it.
@MainActor
@Observable
final class LightSource {
    /// Offset of the light from its resting place, about −1…1 on each axis.
    private(set) var tiltX: Double = 0
    private(set) var tiltY: Double = 0
    /// 0.85…1.15 from the screen brightness (follows ambient light with auto-brightness).
    private(set) var intensity: Double = 1

    /// Setting "Lichteffekt" (feedback 13.12.2026: first version was too subtle to notice).
    enum Level: Int, CaseIterable {
        case off, normal, strong

        var label: String {
            switch self {
            case .off: return "Aus"
            case .normal: return "Ein"
            case .strong: return "Stark"
            }
        }

        /// How far the light travels when tilting.
        var travel: Double { self == .strong ? 1.3 : 0.7 }
        /// How much brighter the sheen gets while tilted.
        var boost: Double { self == .strong ? 1.6 : 0.7 }
    }

    private(set) var level = Level(rawValue: UserDefaults.standard.object(forKey: "lightLevel") as? Int ?? 1) ?? .normal
    var enabled: Bool { level != .off }

    /// Sheen strength: brightness factor, raised a little while the device is tilted.
    var glow: Double {
        intensity * (1 + min(hypot(tiltX, tiltY), 1) * level.boost)
    }

    @ObservationIgnored private let motion = CMMotionManager()
    @ObservationIgnored private var sceneActive = true
    @ObservationIgnored private var baseX = 0.0
    @ObservationIgnored private var baseY = 0.0
    @ObservationIgnored private var smoothX = 0.0
    @ObservationIgnored private var smoothY = 0.0
    @ObservationIgnored private var hasBase = false
    @ObservationIgnored private var observers: [NSObjectProtocol] = []

    init() {
        motion.deviceMotionUpdateInterval = 1.0 / 30.0
        let center = NotificationCenter.default
        for name in [UIScreen.brightnessDidChangeNotification,
                     Notification.Name.NSProcessInfoPowerStateDidChange,
                     UIAccessibility.reduceMotionStatusDidChangeNotification] {
            observers.append(center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.refresh() }
            })
        }
        refresh()
    }

    func setActive(_ active: Bool) {
        sceneActive = active
        refresh()
    }

    func cycleLevel() {
        let all = Level.allCases
        level = all[(level.rawValue + 1) % all.count]
        UserDefaults.standard.set(level.rawValue, forKey: "lightLevel")
        refresh()
    }

    /// Start or stop the sensor depending on all conditions; update the brightness factor.
    private func refresh() {
        let brightness = Double(UIScreen.main.brightness)
        let newIntensity = enabled ? (0.85 + 0.3 * brightness) : 1
        if abs(newIntensity - intensity) > 0.01 { intensity = newIntensity }

        let shouldRun = enabled && sceneActive && motion.isDeviceMotionAvailable
            && !ProcessInfo.processInfo.isLowPowerModeEnabled
            && !UIAccessibility.isReduceMotionEnabled
        if shouldRun, !motion.isDeviceMotionActive {
            hasBase = false
            motion.startDeviceMotionUpdates(to: .main) { [weak self] data, _ in
                guard let g = data?.gravity else { return }
                MainActor.assumeIsolated { self?.update(gravityX: g.x, gravityZ: g.z) }
            }
        } else if !shouldRun, motion.isDeviceMotionActive {
            motion.stopDeviceMotionUpdates()
            tiltX = 0
            tiltY = 0
        }
    }

    private func update(gravityX gx: Double, gravityZ gz: Double) {
        if !hasBase {
            baseX = gx
            baseY = gz
            smoothX = 0
            smoothY = 0
            hasBase = true
        }
        // Baseline follows the holding posture within about ten seconds, so slow tilting shows too.
        baseX += (gx - baseX) * 0.0033
        baseY += (gz - baseY) * 0.0033
        // Smooth the tilt so the light glides instead of jittering.
        smoothX += ((gx - baseX) - smoothX) * 0.2
        smoothY += ((gz - baseY) - smoothY) * 0.2
        // About 15° of tilt moves the light fully; publish only in 1 % steps.
        let x = (min(max(smoothX * 3.8, -1), 1) * 100).rounded() / 100
        let y = (min(max(smoothY * 3.8, -1), 1) * 100).rounded() / 100
        if x != tiltX { tiltX = x }
        if y != tiltY { tiltY = y }
    }

    /// Start and end point of a sheen gradient. `base` is the direction the light comes
    /// from at rest (e.g. (-1, -1) = top left); tilting shifts it by up to `amount`.
    func gradientPoints(base: CGVector, amount: Double = 0.35) -> (start: UnitPoint, end: UnitPoint) {
        let dx = base.dx + tiltX * amount * 2 * level.travel / 0.5
        let dy = base.dy + tiltY * amount * 2 * level.travel / 0.5
        // Scale so the longer axis reaches the edge: (-1, -1) gives exactly top left to bottom right.
        let scale = max(max(abs(dx), abs(dy)), 0.001)
        let ux = dx / scale * 0.5
        let uy = dy / scale * 0.5
        return (UnitPoint(x: 0.5 + ux, y: 0.5 + uy), UnitPoint(x: 0.5 - ux, y: 0.5 - uy))
    }
}
