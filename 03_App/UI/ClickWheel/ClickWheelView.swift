import SwiftUI
import UIKit

/// The round control in the lower half: circular swipe scrolls,
/// taps on the four sides and the center act as buttons, holding repeats.
struct ClickWheelView: View {
    let diameter: CGFloat
    let theme: PlayerTheme
    var stepAngle: Double = WheelGeometry.stepAngle
    var hapticIntensity: CGFloat = 0.7
    let onEvent: (WheelEvent) -> Void

    @State private var lastAngle: Double?
    @State private var pendingRotation: Double = 0
    @State private var totalRotation: Double = 0
    @State private var pressedButton: WheelButton?
    @State private var touchActive = false
    @State private var holdFired = false
    @State private var holdTask: Task<Void, Never>?

    /// Tick per step: a light impact at 0.7 is about 10 % stronger than the system
    /// selection tick used before (user feedback 12.12.2026).
    private let tick = UIImpactFeedbackGenerator(style: .light)
    private let press = UIImpactFeedbackGenerator(style: .medium)

    /// Rotation (radians) above which a touch counts as scrolling, not as a press.
    private let pressTolerance = 0.15

    var body: some View {
        ZStack {
            Circle()
                .fill(theme.wheel)
                .overlay(Circle().stroke(theme.wheelEdge, lineWidth: 1))
                .shadow(color: .black.opacity(0.25), radius: 6, y: 3)

            labels

            Circle()
                .fill(pressedButton == .center ? theme.centerPressed : theme.center)
                .overlay(Circle().stroke(theme.wheelEdge, lineWidth: 1))
                .frame(width: diameter * WheelGeometry.centerRadiusRatio * 2,
                       height: diameter * WheelGeometry.centerRadiusRatio * 2)
        }
        .frame(width: diameter, height: diameter)
        .contentShape(Circle())
        .gesture(dragGesture)
        .accessibilityElement()
        .accessibilityLabel("Steuerrad")
    }

    private var labels: some View {
        let offset = diameter * 0.37
        let iconHeight = diameter * 0.045
        return ZStack {
            Text("MENU")
                .playerFont(diameter * 0.058, .bold)
                .offset(y: -offset)
            SkipIcon(forward: true)
                .frame(width: iconHeight * 2.1, height: iconHeight)
                .offset(x: offset)
            SkipIcon(forward: false)
                .frame(width: iconHeight * 2.1, height: iconHeight)
                .offset(x: -offset)
            PlayPauseIcon()
                .frame(width: iconHeight * 1.9, height: iconHeight)
                .offset(y: offset)
        }
        .foregroundStyle(theme.wheelLabel)
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .local)
            .onChanged { value in
                if !touchActive { touchBegan(at: value.startLocation) }
                let r = WheelGeometry.distanceFromCenter(value.location, diameter: diameter)
                // Rotation only counts on the ring, not on the center button.
                guard r > diameter * WheelGeometry.centerRadiusRatio else {
                    lastAngle = nil
                    return
                }
                let angle = WheelGeometry.angle(of: value.location, diameter: diameter)
                if let last = lastAngle {
                    let d = WheelGeometry.delta(from: last, to: angle)
                    pendingRotation += d
                    totalRotation += abs(d)
                    if totalRotation > pressTolerance {
                        holdTask?.cancel()
                        pressedButton = nil
                    }
                    emitSteps()
                }
                lastAngle = angle
            }
            .onEnded { value in
                holdTask?.cancel()
                let moved = hypot(value.location.x - value.startLocation.x,
                                  value.location.y - value.startLocation.y)
                if !holdFired, totalRotation < pressTolerance, moved < 14,
                   let button = WheelGeometry.button(at: value.startLocation, diameter: diameter) {
                    if hapticIntensity > 0 { press.impactOccurred() }
                    onEvent(.press(button))
                }
                touchActive = false
                holdFired = false
                lastAngle = nil
                pendingRotation = 0
                totalRotation = 0
                pressedButton = nil
            }
    }

    private func touchBegan(at point: CGPoint) {
        touchActive = true
        tick.prepare()
        press.prepare()
        let button = WheelGeometry.button(at: point, diameter: diameter)
        pressedButton = button
        guard let button else { return }
        holdTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(550))
            while !Task.isCancelled, touchActive, totalRotation < pressTolerance {
                holdFired = true
                if hapticIntensity > 0 { press.impactOccurred() }
                onEvent(.hold(button))
                // Only skip buttons repeat while held (fast forward / rewind).
                guard button == .next || button == .previous else { break }
                try? await Task.sleep(for: .milliseconds(250))
            }
        }
    }

    private func emitSteps() {
        let step = stepAngle
        while pendingRotation >= step {
            pendingRotation -= step
            if hapticIntensity > 0 { tick.impactOccurred(intensity: hapticIntensity) }
            onEvent(.rotate(1))
        }
        while pendingRotation <= -step {
            pendingRotation += step
            if hapticIntensity > 0 { tick.impactOccurred(intensity: hapticIntensity) }
            onEvent(.rotate(-1))
        }
    }
}
