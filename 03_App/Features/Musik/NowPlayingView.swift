import SwiftUI
import QuartzCore
import UIKit

/// "Jetzt läuft", laid out like the reference photos: cover with reflection on the left,
/// title / artist / album / stars / "N von M" on the right, glossy bar with times below.
/// The bar switches to volume, scrub marker or rating with the center button (like the original).
struct NowPlayingView: View {
    let model: AppModel
    let theme: PlayerTheme

    @State private var artwork: UIImage?

    var body: some View {
        if let track = model.engine.current {
            GeometryReader { geo in
                let cover = min(geo.size.height * 0.56, geo.size.width * 0.42)
                VStack(spacing: 0) {
                    HStack(alignment: .top, spacing: 12) {
                        coverWithReflection(size: cover)
                        info(track)
                            .padding(.top, cover * 0.12)
                    }
                    .padding(.horizontal, 12)
                    .padding(.top, 12)
                    Spacer(minLength: 0)
                    TimelineView(.periodic(from: .now, by: 0.5)) { context in
                        bottomRow(now: context.date)
                    }
                    .frame(height: 22)
                    .padding(.horizontal, 10)
                    .padding(.bottom, 12)
                }
            }
            .foregroundStyle(Color.black)
            .task(id: track.id) {
                artwork = await model.library.artwork(for: track)
            }
        } else {
            Text("Keine Wiedergabe")
                .playerFont(15, .bold)
                .foregroundStyle(Color(white: 0.4))
        }
    }

    // MARK: Cover

    /// Cover standing on a horizontal mirror, turned slightly about its left edge.
    /// Both cover and reflection are projected with the same perspective, so the
    /// reflection follows the slanted bottom edge and converges like a floor.
    private func coverWithReflection(size s: CGFloat) -> some View {
        let p = Self.perspective(size: s)
        return ZStack(alignment: .topLeading) {
            coverImage
                .frame(width: s, height: s)
                .clipped()
                // Very slight fade towards the bottom edge.
                .overlay(LinearGradient(stops: [.init(color: .clear, location: 0.7),
                                                 .init(color: .white.opacity(0.22), location: 1)],
                                        startPoint: .top, endPoint: .bottom))
                .projectionEffect(Self.quad(size: s, p.cover))
            coverImage
                .frame(width: s, height: s)
                .clipped()
                .scaleEffect(x: 1, y: -1)
                .opacity(0.4)
                .mask(LinearGradient(stops: [.init(color: .white, location: 0),
                                             .init(color: .clear, location: 0.36)],
                                     startPoint: .top, endPoint: .bottom))
                .projectionEffect(Self.quad(size: s, p.reflection))
        }
        .frame(width: s, height: s * 1.36, alignment: .topLeading)
    }

    /// Corner points (top-left, top-right, bottom-right, bottom-left) of the cover and of its
    /// mirror image on the floor, for a square of side `s` turned by `coverTilt` about its left edge.
    static func perspective(size s: CGFloat) -> (cover: [CGPoint], reflection: [CGPoint]) {
        let angle = coverTilt * .pi / 180
        let viewerDistance = 2.2 * s          // smaller = stronger perspective
        let horizon = 0.3 * s                 // eye level, measured from the cover's top
        let depth = s * sin(angle)
        let scale = viewerDistance / (viewerDistance + depth)
        let right = s * cos(angle) * scale
        func farY(_ y: CGFloat) -> CGFloat { horizon + (y - horizon) * scale }
        let cover = [CGPoint(x: 0, y: 0), CGPoint(x: right, y: farY(0)),
                     CGPoint(x: right, y: farY(s)), CGPoint(x: 0, y: s)]
        // Mirror image of the cover: spans s ... 2s below the floor line.
        let reflection = [CGPoint(x: 0, y: s), CGPoint(x: right, y: farY(s)),
                          CGPoint(x: right, y: farY(2 * s)), CGPoint(x: 0, y: 2 * s)]
        return (cover, reflection)
    }

    /// Projection that maps a `size`×`size` view onto the quadrilateral `q` (perspective homography).
    static func quad(size: CGFloat, _ q: [CGPoint]) -> ProjectionTransform {
        let (x0, y0, x1, y1) = (q[0].x, q[0].y, q[1].x, q[1].y)
        let (x2, y2, x3, y3) = (q[2].x, q[2].y, q[3].x, q[3].y)
        let dx1 = x1 - x2, dx2 = x3 - x2, dx3 = x0 - x1 + x2 - x3
        let dy1 = y1 - y2, dy2 = y3 - y2, dy3 = y0 - y1 + y2 - y3
        let den = dx1 * dy2 - dx2 * dy1
        let g = den == 0 ? 0 : (dx3 * dy2 - dx2 * dy3) / den
        let h = den == 0 ? 0 : (dx1 * dy3 - dx3 * dy1) / den
        let a = x1 - x0 + g * x1, b = x3 - x0 + h * x3, c = x0
        let d = y1 - y0 + g * y1, e = y3 - y0 + h * y3, f = y0
        var t = CATransform3DIdentity
        t.m11 = a / size; t.m12 = d / size; t.m14 = g / size
        t.m21 = b / size; t.m22 = e / size; t.m24 = h / size
        t.m41 = c;        t.m42 = f;        t.m44 = 1
        return ProjectionTransform(t)
    }

    @ViewBuilder
    private var coverImage: some View {
        if let artwork {
            Image(uiImage: artwork).resizable().scaledToFill()
        } else {
            ZStack {
                LinearGradient(colors: [Color(white: 0.88), Color(white: 0.68)],
                               startPoint: .top, endPoint: .bottom)
                Image(systemName: "music.note")
                    .font(.system(size: 40, weight: .light))
                    .foregroundStyle(.white)
            }
        }
    }

    // MARK: Text

    private func info(_ track: Track) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(track.title)
                .playerFont(16, .bold)
                .lineLimit(2)
            Text(track.artist)
                .playerFont(13, .bold)
                .foregroundStyle(Color(white: 0.25))
                .lineLimit(1)
            Text(track.album)
                .playerFont(13, .bold)
                .foregroundStyle(Color(white: 0.25))
                .lineLimit(1)
            stars(model.rating(of: track))
            HStack(spacing: 6) {
                Text("\(model.engine.index + 1) von \(model.engine.queue.count)")
                    .playerFont(12, .bold)
                    .foregroundStyle(Color(white: 0.3))
                if model.shuffleOn {
                    Image(systemName: "shuffle").font(.system(size: 10, weight: .bold))
                }
                if model.engine.repeatMode != .off {
                    Image(systemName: model.engine.repeatMode == .one ? "repeat.1" : "repeat")
                        .font(.system(size: 10, weight: .bold))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func stars(_ value: Int) -> some View {
        HStack(spacing: 2) {
            ForEach(1...5, id: \.self) { i in
                Image(systemName: i <= value ? "star.fill" : "star")
                    .font(.system(size: 11))
            }
        }
        .foregroundStyle(Color(white: 0.3))
    }

    // MARK: Bottom row

    @ViewBuilder
    private func bottomRow(now: Date) -> some View {
        if now.timeIntervalSince(model.lastVolumeChange) < 2 {
            HStack(spacing: 8) {
                Image(systemName: "speaker.fill").font(.system(size: 11))
                GlossyBar(fraction: Double(model.volume.level), marker: false, theme: theme)
                Image(systemName: "speaker.wave.3.fill").font(.system(size: 11))
            }
        } else {
            let position = model.nowPlayingMode == .scrub ? model.scrubPosition : model.engine.currentTime
            let duration = max(model.engine.duration, 0.001)
            HStack(spacing: 8) {
                Text(Self.format(position))
                    .frame(minWidth: 36, alignment: .leading)
                GlossyBar(fraction: position / duration, marker: model.nowPlayingMode == .scrub, theme: theme)
                Text("-" + Self.format(max(duration - position, 0)))
                    .frame(minWidth: 40, alignment: .trailing)
            }
            .playerFont(13, .bold)
            .monospacedDigit()
        }
    }

    /// Tilt of the cover in degrees (user feedback: 7–10°).
    static let coverTilt: Double = 9

    static func format(_ seconds: Double) -> String {
        guard seconds.isFinite else { return "0:00" }
        let total = Int(seconds.rounded(.down))
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}

/// Rounded-looking progress bar (user wish 14.12.2026): a tube with a light reflex on top,
/// a faint shadow under the whole track and a stronger one under the part already played,
/// which grows and shrinks with the position. Optional diamond marker for scrubbing.
struct GlossyBar: View {
    let fraction: Double
    let marker: Bool
    let theme: PlayerTheme

    static let height: CGFloat = 11

    var body: some View {
        GeometryReader { geo in
            let f = CGFloat(min(max(fraction, 0), 1))
            let played = geo.size.width * f
            let h = Self.height
            ZStack(alignment: .leading) {
                // Shadows below the bar.
                Rectangle()
                    .fill(Color.black.opacity(0.10))
                    .offset(y: 1.5)
                    .blur(radius: 1.2)
                Rectangle()
                    .fill(Color.black.opacity(0.32))
                    .frame(width: played)
                    .offset(y: 2.5)
                    .blur(radius: 1.8)
                // Empty track as a tube: darker edges, bright middle.
                Rectangle()
                    .fill(LinearGradient(stops: [
                        .init(color: Color(white: 0.70), location: 0),
                        .init(color: Color(white: 0.97), location: 0.35),
                        .init(color: Color(white: 0.90), location: 0.65),
                        .init(color: Color(white: 0.76), location: 1),
                    ], startPoint: .top, endPoint: .bottom))
                // Played part: blue tube with shaded edges and a reflex band.
                Rectangle()
                    .fill(theme.highlight)
                    .frame(width: played)
                Rectangle()
                    .fill(LinearGradient(stops: [
                        .init(color: .black.opacity(0.22), location: 0),
                        .init(color: .clear, location: 0.3),
                        .init(color: .clear, location: 0.65),
                        .init(color: .black.opacity(0.28), location: 1),
                    ], startPoint: .top, endPoint: .bottom))
                    .frame(width: played)
                Rectangle()
                    .fill(LinearGradient(colors: [.white.opacity(0.75), .white.opacity(0.05)],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: played, height: h * 0.38)
                    .offset(y: -h * 0.16)
                if marker {
                    Rectangle()
                        .fill(Color(white: 0.15))
                        .frame(width: 8, height: 8)
                        .rotationEffect(.degrees(45))
                        .offset(x: played - 4)
                }
            }
            .overlay(Rectangle().stroke(Color(white: 0.55), lineWidth: 0.5))
        }
        .frame(height: Self.height)
    }
}
