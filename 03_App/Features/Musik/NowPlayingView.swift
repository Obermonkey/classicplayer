import SwiftUI
import UIKit

/// "Jetzt läuft": cover, track info, position in queue and a bottom bar
/// that shows progress, the scrub marker or the volume (wheel mode, like the original).
struct NowPlayingView: View {
    let model: AppModel
    let theme: PlayerTheme

    @State private var artwork: UIImage?

    var body: some View {
        if let track = model.engine.current {
            VStack(alignment: .leading, spacing: 8) {
                Text("\(model.engine.index + 1) von \(model.engine.queue.count)")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(theme.screenText.opacity(0.65))
                HStack(alignment: .top, spacing: 12) {
                    cover
                        .frame(width: 118, height: 118)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                        .shadow(color: .black.opacity(0.25), radius: 3, y: 2)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(track.title)
                            .font(.system(size: 17, weight: .bold))
                            .lineLimit(3)
                        Text(track.artist)
                            .font(.system(size: 15))
                            .lineLimit(2)
                        Text(track.album)
                            .font(.system(size: 15))
                            .foregroundStyle(theme.screenText.opacity(0.65))
                            .lineLimit(2)
                    }
                }
                Spacer(minLength: 0)
                TimelineView(.periodic(from: .now, by: 0.5)) { context in
                    bottomBar(now: context.date)
                }
                .frame(height: 40)
            }
            .padding(12)
            .foregroundStyle(theme.screenText)
            .task(id: track.id) {
                artwork = await model.library.artwork(for: track)
            }
        } else {
            Text("Keine Wiedergabe")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(theme.screenText.opacity(0.6))
        }
    }

    @ViewBuilder
    private var cover: some View {
        if let artwork {
            Image(uiImage: artwork)
                .resizable()
                .scaledToFill()
        } else {
            ZStack {
                LinearGradient(colors: [Color(white: 0.85), Color(white: 0.65)],
                               startPoint: .top, endPoint: .bottom)
                Image(systemName: "music.note")
                    .font(.system(size: 44, weight: .light))
                    .foregroundStyle(.white)
            }
        }
    }

    @ViewBuilder
    private func bottomBar(now: Date) -> some View {
        if now.timeIntervalSince(model.lastVolumeChange) < 2 {
            HStack(spacing: 8) {
                Image(systemName: "speaker.fill")
                bar(fraction: Double(model.volume.level), marker: false)
                Image(systemName: "speaker.wave.3.fill")
            }
            .font(.system(size: 13))
        } else if model.nowPlayingMode == .scrub {
            timeBar(position: model.scrubPosition, marker: true)
        } else {
            timeBar(position: model.engine.currentTime, marker: false)
        }
    }

    private func timeBar(position: Double, marker: Bool) -> some View {
        let duration = max(model.engine.duration, 0.001)
        return VStack(spacing: 3) {
            bar(fraction: position / duration, marker: marker)
            HStack {
                Text(Self.format(position))
                Spacer()
                Text("-" + Self.format(max(duration - position, 0)))
            }
            .font(.system(size: 12, weight: .semibold).monospacedDigit())
        }
    }

    /// Progress bar; with `marker` a diamond shows the scrub position (own design).
    private func bar(fraction: Double, marker: Bool) -> some View {
        GeometryReader { geo in
            let f = min(max(fraction, 0), 1)
            ZStack(alignment: .leading) {
                Capsule().fill(theme.screenText.opacity(0.15))
                Capsule().fill(theme.highlight)
                    .frame(width: geo.size.width * f)
                if marker {
                    Rectangle()
                        .fill(theme.screenText)
                        .frame(width: 10, height: 10)
                        .rotationEffect(.degrees(45))
                        .offset(x: geo.size.width * f - 5)
                }
            }
        }
        .frame(height: 10)
    }

    static func format(_ seconds: Double) -> String {
        guard seconds.isFinite else { return "0:00" }
        let total = Int(seconds.rounded(.down))
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
