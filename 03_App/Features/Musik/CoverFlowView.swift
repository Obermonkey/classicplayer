import SwiftUI
import UIKit

/// Cover Flow (own rendering): albums side by side, the selected one faces forward,
/// neighbours are turned away. Wheel or skip buttons browse, center opens the album.
struct CoverFlowView: View {
    let model: AppModel
    let theme: PlayerTheme

    var body: some View {
        let albums = model.library.albumEntries
        let selected = min(model.coverFlowIndex, max(albums.count - 1, 0))
        if albums.isEmpty {
            Text("Keine Alben")
                .playerFont(17, .medium)
                .foregroundStyle(theme.screenText.opacity(0.6))
        } else {
            GeometryReader { geo in
                let size = min(geo.size.height * 0.62, geo.size.width * 0.5)
                VStack(spacing: 6) {
                    ZStack {
                        ForEach(visibleRange(selected, count: albums.count), id: \.self) { i in
                            AlbumCoverView(model: model, track: albums[i].cover)
                                .frame(width: size, height: size)
                                .rotation3DEffect(.degrees(angle(i - selected)), axis: (x: 0, y: 1, z: 0),
                                                  perspective: 0.6)
                                .scaleEffect(i == selected ? 1 : 0.82)
                                .offset(x: offset(i - selected, size: size))
                                .zIndex(Double(-abs(i - selected)))
                        }
                    }
                    .frame(width: geo.size.width, height: size + 10)
                    .animation(.easeOut(duration: 0.18), value: selected)

                    MarqueeText(text: albums[selected].name, size: 15, alignment: .center)
                        .padding(.horizontal, 12)
                    MarqueeText(text: albums[selected].artist, size: 13, weight: .medium, alignment: .center)
                        .foregroundStyle(theme.screenText.opacity(0.65))
                        .padding(.horizontal, 12)
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
            .background(Color.black)
            .foregroundStyle(.white)
        }
    }

    private func visibleRange(_ selected: Int, count: Int) -> [Int] {
        Array(max(selected - 4, 0)...min(selected + 4, count - 1))
    }

    private func angle(_ distance: Int) -> Double {
        distance == 0 ? 0 : (distance > 0 ? -60 : 60)
    }

    private func offset(_ distance: Int, size: CGFloat) -> CGFloat {
        guard distance != 0 else { return 0 }
        let sign: CGFloat = distance > 0 ? 1 : -1
        return sign * (size * 0.62 + CGFloat(abs(distance) - 1) * size * 0.24)
    }
}

/// One album cover, loaded lazily from the track's tags or a cover image in its folder.
struct AlbumCoverView: View {
    let model: AppModel
    let track: Track
    @State private var image: UIImage?

    var body: some View {
        ZStack {
            if let image {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                LinearGradient(colors: [Color(white: 0.45), Color(white: 0.25)],
                               startPoint: .top, endPoint: .bottom)
                Image(systemName: "music.note")
                    .font(.system(size: 30, weight: .light))
                    .foregroundStyle(.white.opacity(0.8))
            }
        }
        .clipped()
        .task(id: track.id) {
            image = await model.library.artwork(for: track)
        }
    }
}
