import CoreGraphics
import Foundation

/// The five press areas of the wheel.
enum WheelButton: Equatable {
    case center, menu, playPause, next, previous
}

/// Input events produced by the click wheel.
enum WheelEvent: Equatable {
    /// Positive = clockwise = down the list / louder.
    case rotate(Int)
    /// Short press.
    case press(WheelButton)
    /// Held down; repeats for next/previous (fast forward / rewind).
    case hold(WheelButton)
}

/// Pure math for the wheel, kept free of UI so it can be unit tested later.
enum WheelGeometry {
    /// Radius of the center button relative to the wheel diameter.
    static let centerRadiusRatio: CGFloat = 0.18
    /// One list step per 15 degrees of rotation (24 steps per turn).
    static let stepAngle: Double = .pi / 12

    /// Angle of a point around the wheel center in radians.
    /// 0 = right, +pi/2 = down (screen coordinates, so clockwise is positive).
    static func angle(of point: CGPoint, diameter: CGFloat) -> Double {
        let c = diameter / 2
        return atan2(Double(point.y - c), Double(point.x - c))
    }

    static func distanceFromCenter(_ point: CGPoint, diameter: CGFloat) -> CGFloat {
        let c = diameter / 2
        return hypot(point.x - c, point.y - c)
    }

    /// Shortest signed difference between two angles, in (-pi, pi].
    static func delta(from old: Double, to new: Double) -> Double {
        var d = new - old
        while d > .pi { d -= 2 * .pi }
        while d <= -.pi { d += 2 * .pi }
        return d
    }

    /// Which button a touch at `point` hits, or nil if it is outside the wheel.
    static func button(at point: CGPoint, diameter: CGFloat) -> WheelButton? {
        let r = distanceFromCenter(point, diameter: diameter)
        if r <= diameter * centerRadiusRatio { return .center }
        if r > diameter / 2 { return nil }
        let degrees = angle(of: point, diameter: diameter) * 180 / .pi
        switch degrees {
        case -45..<45: return .next
        case 45..<135: return .playPause
        case -135 ..< -45: return .menu
        default: return .previous
        }
    }
}
