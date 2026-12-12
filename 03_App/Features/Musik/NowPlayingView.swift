import SwiftUI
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
                        // Slightly turned about the vertical axis (right edge further back),
                        // cover and reflection together, for a three-dimensional look.
                        coverWithReflection(size: cover)
                            .rotation3DEffect(.degrees(Self.coverTilt), axis: (x: 0, y: 1, z: 0),
                                              anchor: .leading, perspective: 0.5)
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

    private func coverWithReflection(size: CGFloat) -> some View {
        VStack(spacing: 1) {
            coverImage
                .frame(width: size, height: size)
                .clipped()
            coverImage
                .frame(width: size, height: size)
                .clipped()
                .scaleEffect(x: 1, y: -1)
                .opacity(0.35)
                .mask(LinearGradient(colors: [.white, .clear], startPoint: .top, endPoint: .bottom))
                .frame(height: size * 0.28, alignment: .top)
                .clipped()
        }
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

/// Glossy progress bar: light grey track, blue fill with a shine on the upper half,
/// optional diamond marker for scrubbing.
struct GlossyBar: View {
    let fraction: Double
    let marker: Bool
    let theme: PlayerTheme

    var body: some View {
        GeometryReader { geo in
            let f = CGFloat(min(max(fraction, 0), 1))
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(LinearGradient(colors: [Color(white: 0.80), Color(white: 0.96), Color(white: 0.90)],
                                         startPoint: .top, endPoint: .bottom))
                Rectangle()
                    .fill(theme.highlight)
                    .frame(width: geo.size.width * f)
                Rectangle()
                    .fill(LinearGradient(colors: [.white.opacity(0.55), .white.opacity(0.1)],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: geo.size.width * f, height: geo.size.height / 2)
                    .frame(maxHeight: .infinity, alignment: .top)
                if marker {
                    Rectangle()
                        .fill(Color(white: 0.15))
                        .frame(width: 8, height: 8)
                        .rotationEffect(.degrees(45))
                        .offset(x: geo.size.width * f - 4)
                }
            }
            .overlay(Rectangle().stroke(Color(white: 0.55), lineWidth: 0.5))
        }
        .frame(height: 11)
    }
}
