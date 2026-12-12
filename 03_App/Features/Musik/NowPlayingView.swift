import SwiftUI
import UIKit

/// "Jetzt läuft": cover, track info, position in queue and a bottom bar
/// that shows progress, the scrub marker, the rating or the volume (wheel mode, like the original).
struct NowPlayingView: View {
    let model: AppModel
    let theme: PlayerTheme

    @State private var artwork: UIImage?

    var body: some View {
        if let track = model.engine.current {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("\(model.engine.index + 1) von \(model.engine.queue.count)")
                        .playerFont(13, .bold)
                        .foregroundStyle(theme.screenText.opacity(0.65))
                    Spacer()
                    if model.shuffleOn {
                        Image(systemName: "shuffle").font(.system(size: 12, weight: .bold))
                    }
                    if model.engine.repeatMode != .off {
                        Image(systemName: model.engine.repeatMode == .one ? "repeat.1" : "repeat")
                            .font(.system(size: 12, weight: .bold))
                    }
                }
                HStack(alignment: .top, spacing: 12) {
                    cover
                        .frame(width: 118, height: 118)
                        .clipped()
                        .shadow(color: .black.opacity(0.25), radius: 3, y: 2)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(track.title)
                            .playerFont(17, .bold)
                            .lineLimit(3)
                        Text(track.artist)
                            .playerFont(15, .medium)
                            .lineLimit(2)
                        Text(track.album)
                            .playerFont(15, .regular)
                            .foregroundStyle(theme.screenText.opacity(0.65))
                            .lineLimit(2)
                        if model.rating(of: track) > 0 || model.nowPlayingMode == .rating {
                            stars(model.rating(of: track))
                        }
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
                .playerFont(17, .medium)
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

    private func stars(_ value: Int) -> some View {
        HStack(spacing: 3) {
            ForEach(1...5, id: \.self) { i in
                Image(systemName: i <= value ? "star.fill" : (model.nowPlayingMode == .rating ? "circle.fill" : "star"))
                    .font(.system(size: i <= value ? 13 : 5))
                    .frame(width: 14, height: 14)
            }
        }
        .padding(.top, 2)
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
            .playerFont(12, .bold)
            .monospacedDigit()
        }
    }

    /// Progress bar without rounded ends; with `marker` a diamond shows the scrub position.
    private func bar(fraction: Double, marker: Bool) -> some View {
        GeometryReader { geo in
            let f = min(max(fraction, 0), 1)
            ZStack(alignment: .leading) {
                Rectangle().fill(theme.screenText.opacity(0.15))
                Rectangle().fill(theme.highlight)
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
