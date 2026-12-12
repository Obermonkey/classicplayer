import SwiftUI

/// Own transport symbols (no system or third-party icons):
/// two triangles whose tips just touch the next shape, plus a vertical bar.
struct SkipIcon: Shape {
    var forward: Bool

    func path(in rect: CGRect) -> Path {
        let h = rect.height
        let bar = h * 0.16
        let tri = (rect.width - bar) / 2
        var p = Path()
        // Draw the forward version, mirror afterwards for backward.
        for i in 0..<2 {
            let x0 = rect.minX + CGFloat(i) * tri
            p.move(to: CGPoint(x: x0, y: rect.minY))
            p.addLine(to: CGPoint(x: x0 + tri, y: rect.midY))
            p.addLine(to: CGPoint(x: x0, y: rect.maxY))
            p.closeSubpath()
        }
        p.addRect(CGRect(x: rect.minX + 2 * tri, y: rect.minY, width: bar, height: h))
        if forward { return p }
        return p.applying(CGAffineTransform(a: -1, b: 0, c: 0, d: 1, tx: rect.minX * 2 + rect.width, ty: 0))
    }
}

/// Triangle followed by two bars, same visual weight as `SkipIcon`.
struct PlayPauseIcon: Shape {
    func path(in rect: CGRect) -> Path {
        let h = rect.height
        let tri = rect.width * 0.5
        let bar = h * 0.16
        let gap = h * 0.14
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.minX + tri, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        let x1 = rect.maxX - 2 * bar - gap
        p.addRect(CGRect(x: x1, y: rect.minY, width: bar, height: h))
        p.addRect(CGRect(x: x1 + bar + gap, y: rect.minY, width: bar, height: h))
        return p
    }
}

/// Small play triangle for the header.
struct PlayIcon: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

/// Small pause bars for the header.
struct PauseIcon: Shape {
    func path(in rect: CGRect) -> Path {
        let bar = rect.width * 0.36
        var p = Path()
        p.addRect(CGRect(x: rect.minX, y: rect.minY, width: bar, height: rect.height))
        p.addRect(CGRect(x: rect.maxX - bar, y: rect.minY, width: bar, height: rect.height))
        return p
    }
}
