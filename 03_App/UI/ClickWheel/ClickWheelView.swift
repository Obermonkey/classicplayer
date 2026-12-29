import SwiftUI
import UIKit

/// The round control in the lower half: circular swipe scrolls,
/// taps on the four sides and the center act as buttons, holding repeats.
struct ClickWheelView: View {
    let diameter: CGFloat
    let theme: PlayerTheme
    /// Rotation per list step in radians.
    let stepAngle: Double
    /// Strength of the tick per step, 0 = off.
    let hapticIntensity: CGFloat
    let onEvent: (WheelEvent) -> Void

    @State private var lastAngle: Double?
    @State private var pendingRotation: Double = 0
    @State private var totalRotation: Double = 0
    @State private var pressedButton: WheelButton?
    @State private var touchActive = false
    @State private var holdFired = false
    @State private var holdTask: Task<Void, Never>?
    @State private var touchID = 0
    /// Falls back to false even if iOS takes the touch away (then onEnded is not called).
    @GestureState private var fingerDown = false

    /// Tick per step: a light impact at 0.7 is about 10 % stronger than the system
    /// selection tick used before (user feedback 12.12.2026).
    private let tick = UIImpactFeedbackGenerator(style: .light)
    private let press = UIImpactFeedbackGenerator(style: .medium)

    /// Rotation (radians) above which a touch counts as scrolling, not as a press.
    private let pressTolerance = 0.15

    var body: some View {
        let centerDiameter = diameter * WheelGeometry.centerRadiusRatio * 2
        let tone = theme.bodyTone
        return ZStack {
            // The plate rolls down into the slot around the wheel (light from the top).
            Circle()
                .fill(LinearGradient(colors: [Color(white: tone * 0.7), Color(white: min(tone + 0.15, 1))],
                                     startPoint: .top, endPoint: .bottom))
                .frame(width: diameter + 4, height: diameter + 4)
                .blur(radius: 0.6)
            // Narrow slot between plate and wheel.
            Circle()
                .fill(Color.black.opacity(0.65))
                .frame(width: diameter + 1.5, height: diameter + 1.5)

            // Wheel surface: matte, with a soft sheen and a rounded rim that catches the light on top.
            Circle()
                .fill(theme.wheel)
                .overlay(
                    Circle().fill(RadialGradient(colors: [.white.opacity(0.07), .clear],
                                                 center: UnitPoint(x: 0.35, y: 0.25),
                                                 startRadius: 0, endRadius: diameter * 0.6))
                )
                .overlay(
                    Circle().strokeBorder(LinearGradient(colors: [.white.opacity(0.35), .clear, .black.opacity(0.35)],
                                                         startPoint: .top, endPoint: .bottom),
                                          lineWidth: 1.5)
                )
                .frame(width: diameter, height: diameter)

            labels

            // Slot around the center button.
            Circle()
                .fill(Color.black.opacity(0.5))
                .frame(width: centerDiameter + 1.5, height: centerDiameter + 1.5)
            Circle()
                .fill(pressedButton == .center ? theme.centerPressed : theme.center)
                .overlay(
                    Circle().strokeBorder(LinearGradient(colors: [.white.opacity(0.45), .clear, .black.opacity(0.30)],
                                                         startPoint: .top, endPoint: .bottom),
                                          lineWidth: 1.2)
                )
                .frame(width: centerDiameter, height: centerDiameter)
                .scaleEffect(pressedButton == .center ? 0.985 : 1)
        }
        .frame(width: diameter, height: diameter)
        .contentShape(Circle())
        .gesture(dragGesture)
        .onChange(of: fingerDown) { _, down in
            if !down { touchLost() }
        }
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
            .updating($fingerDown) { _, down, _ in down = true }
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
                resetTouch()
            }
    }

    private func resetTouch() {
        touchActive = false
        holdFired = false
        lastAngle = nil
        pendingRotation = 0
        totalRotation = 0
        pressedButton = nil
    }

    /// The finger is up. Normally onEnded has cleaned up already; if iOS cancelled the touch,
    /// a held button would otherwise keep repeating.
    private func touchLost() {
        holdTask?.cancel()
        let id = touchID
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(100))
            if touchActive, touchID == id { resetTouch() }
        }
    }

    private func touchBegan(at point: CGPoint) {
        touchActive = true
        touchID += 1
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
