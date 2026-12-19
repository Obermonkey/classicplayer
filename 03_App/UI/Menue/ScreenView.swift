import SwiftUI
import UIKit

/// The "display": header bar plus the current page, styled after the reference photos
/// of the 7th-generation device (own drawing, no original assets).
struct ScreenView: View {
    let model: AppModel
    let theme: PlayerTheme

    static let headerHeight: CGFloat = 24
    static let rowHeight: CGFloat = 27

    var body: some View {
        Group {
            if let items = previewItems {
                // Main menu and music menu like the reference: header and list on the left,
                // covers on the right reaching up to the top edge.
                GeometryReader { geo in
                    // Cover takes 52 % (user feedback 12.12.2026), the list stays readable.
                    let coverWidth = (geo.size.width * 0.52).rounded()
                    let page = model.navigator.current
                    HStack(spacing: 0) {
                        VStack(spacing: 0) {
                            StatusHeader(model: model, theme: theme)
                            MenuListView(items: items, selection: page.selection, pageID: page.id, theme: theme)
                                .frame(maxHeight: .infinity)
                        }
                        .frame(width: geo.size.width - coverWidth)
                        CoverSlideshow(model: model)
                            .frame(width: coverWidth, height: geo.size.height)
                            .clipped()
                    }
                }
            } else {
                VStack(spacing: 0) {
                    StatusHeader(model: model, theme: theme)
                    content
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .clipped()
                }
            }
        }
        .background(Color.white)
        .overlay { overlays }
    }

    // MARK: Content

    @ViewBuilder
    private var content: some View {
        let page = model.navigator.current
        switch page.content {
        case .list(let items):
            if items.isEmpty {
                message(model.library.isScanning ? "Musik wird eingelesen …" : "Keine Einträge")
            } else {
                let list = MenuListView(items: items, selection: page.selection, pageID: page.id, theme: theme,
                                        currentTrackID: model.engine.current?.id)
                if showsLetterBar(items) {
                    GeometryReader { geo in
                        HStack(spacing: 0) {
                            LetterBar(current: AppModel.initial(of: items[min(page.selection, items.count - 1)].title))
                                .frame(width: max((geo.size.width * LetterBar.widthFraction).rounded(), 6))
                            list
                        }
                    }
                } else {
                    list
                }
            }
        case .screen(.nowPlaying):
            NowPlayingView(model: model, theme: theme)
        case .screen(.importMusic):
            ImportView(model: model, theme: theme)
        case .screen(.about):
            AboutView(model: model, theme: theme)
        case .screen(.coverFlow):
            CoverFlowView(model: model, theme: theme)
        case .screen(.search):
            SearchView(model: model, theme: theme)
        case .screen(.clock(let zone)):
            ClockView(zone: zone)
        case .screen(.stopwatch):
            StopwatchView(stopwatch: model.stopwatch)
        case .screen(.alarmTime):
            AlarmTimeView(alarm: model.alarm, editingMinutes: model.alarmEditingMinutes)
        case .screen(.voiceRecorder):
            VoiceRecorderView(recorder: model.recorder)
        case .screen(.note(let name)):
            NoteView(name: name, offset: model.noteOffset) { model.noteMaxOffset = $0 }
        case .message(let text):
            message(text)
        }
    }

    /// Letter bar in every music list (below "Musik") that lists titles or leads on, not in small choice menus.
    private func showsLetterBar(_ items: [MenuItem]) -> Bool {
        let stack = model.navigator.stack
        guard stack.count >= 3, stack[1].title == "Musik" else { return false }
        return items.contains { item in
            if item.track != nil { return true }
            if case .submenu = item.kind { return true }
            return false
        }
    }

    /// Items of the current page if it shows the cover preview (main menu, music menu).
    private var previewItems: [MenuItem]? {
        guard case .list(let items) = model.navigator.current.content, !items.isEmpty else { return nil }
        return showsPreview ? items : nil
    }

    private var showsPreview: Bool {
        let nav = model.navigator
        return (nav.isAtRoot || (nav.stack.count == 2 && nav.current.title == "Musik"))
            && !model.library.albumEntries.isEmpty
    }

    @ViewBuilder
    private var overlays: some View {
        if let letter = model.jumpLetter {
            Text(letter)
                .playerFont(40, .bold)
                .foregroundStyle(.white)
                .frame(width: 70, height: 70)
                .background(Color.black.opacity(0.7))
        } else if let toast = model.toast {
            Text(toast)
                .playerFont(14, .bold)
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(Color.black.opacity(0.75))
        }
    }

    private func message(_ text: String) -> some View {
        Text(text)
            .playerFont(15, .bold)
            .multilineTextAlignment(.center)
            .foregroundStyle(Color(white: 0.35))
            .padding()
    }
}

// MARK: Header

/// Light grey bar: page title left, small clock in the middle, play state and battery right.
struct StatusHeader: View {
    let model: AppModel
    let theme: PlayerTheme

    var body: some View {
        HStack(spacing: 6) {
            // Title and status side get the same width, so the clock sits exactly in the middle.
            MarqueeText(text: model.navigator.current.title, size: 13)
                .foregroundStyle(Color(white: 0.12))
            HeaderClock()
            HStack(spacing: 6) {
                if model.engine.current != nil {
                    if model.engine.isPlaying {
                        PlayIcon()
                            .fill(LinearGradient(colors: [Color(red: 0.45, green: 0.72, blue: 1.0),
                                                          Color(red: 0.10, green: 0.42, blue: 0.85)],
                                                 startPoint: .top, endPoint: .bottom))
                            .frame(width: 9, height: 10)
                    } else {
                        PauseIcon()
                            .fill(LinearGradient(colors: [Color(red: 0.45, green: 0.72, blue: 1.0),
                                                          Color(red: 0.10, green: 0.42, blue: 0.85)],
                                                 startPoint: .top, endPoint: .bottom))
                            .frame(width: 9, height: 10)
                    }
                }
                BatteryView()
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(.horizontal, 6)
        .frame(height: ScreenView.headerHeight)
        .background(
            LinearGradient(colors: [Color(white: 0.98), Color(white: 0.86), Color(white: 0.80)],
                           startPoint: .top, endPoint: .bottom)
        )
        .overlay(alignment: .bottom) {
            Rectangle().fill(Color(white: 0.55)).frame(height: 1)
        }
    }
}

/// Small, unobtrusive time of day (24 h); redrawn once a minute.
struct HeaderClock: View {
    var body: some View {
        TimelineView(.everyMinute) { context in
            let c = Calendar.current.dateComponents([.hour, .minute], from: context.date)
            Text(String(format: "%02d:%02d", c.hour ?? 0, c.minute ?? 0))
                .playerFont(11, .medium)
                .monospacedDigit()
                .foregroundStyle(Color(white: 0.38))
                .lineLimit(1)
                .fixedSize()
        }
    }
}

/// Drawn battery: outlined body with nub, green fill (yellow/red when low), bolt when charging.
struct BatteryView: View {
    @State private var level: Float = 1
    @State private var state: UIDevice.BatteryState = .unknown

    var body: some View {
        HStack(spacing: 0) {
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(LinearGradient(colors: [Color(white: 0.92), Color(white: 0.78)],
                                         startPoint: .top, endPoint: .bottom))
                Rectangle()
                    .fill(fill)
                    .frame(width: 19 * CGFloat(shownLevel))
                    .padding(1)
                if charging {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 7, weight: .black))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.5), radius: 0.5)
                        .frame(maxWidth: .infinity)
                }
            }
            .frame(width: 21, height: 10)
            .overlay(Rectangle().stroke(Color(white: 0.35), lineWidth: 1))
            Rectangle()
                .fill(Color(white: 0.35))
                .frame(width: 2, height: 5)
        }
        .onAppear(perform: refresh)
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.batteryLevelDidChangeNotification)) { _ in
            refresh()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.batteryStateDidChangeNotification)) { _ in
            refresh()
        }
    }

    private var charging: Bool { state == .charging || state == .full }
    private var shownLevel: Float { level < 0 ? 1 : max(level, 0.06) }

    private var fill: LinearGradient {
        let colors: [Color]
        switch shownLevel {
        case ..<0.15: colors = [Color(red: 1.0, green: 0.45, blue: 0.40), Color(red: 0.80, green: 0.10, blue: 0.08)]
        case ..<0.3: colors = [Color(red: 1.0, green: 0.90, blue: 0.40), Color(red: 0.85, green: 0.65, blue: 0.05)]
        default: colors = [Color(red: 0.62, green: 0.95, blue: 0.45), Color(red: 0.20, green: 0.70, blue: 0.12)]
        }
        return LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom)
    }

    private func refresh() {
        UIDevice.current.isBatteryMonitoringEnabled = true
        level = UIDevice.current.batteryLevel
        state = UIDevice.current.batteryState
    }
}

// MARK: List

/// Menu list: bold black rows, glossy blue highlight, arrow on rows that lead on,
/// thin scroll bar on the right when the list is longer than the screen.
struct MenuListView: View {
    let items: [MenuItem]
    let selection: Int
    let pageID: UUID
    let theme: PlayerTheme
    /// The playing track is marked in every list (user wish 14.12.2026).
    var currentTrackID: String? = nil

    var body: some View {
        GeometryReader { geo in
            let visible = max(Int(geo.size.height / ScreenView.rowHeight), 1)
            let scrolls = items.count > visible
            HStack(spacing: 0) {
                ScrollViewReader { proxy in
                    ScrollView(.vertical, showsIndicators: false) {
                        LazyVStack(spacing: 0) {
                            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                                row(item, selected: index == selection,
                                    playing: currentTrackID != nil && item.track?.id == currentTrackID)
                                    .id(index)
                            }
                        }
                    }
                    .scrollDisabled(true)
                    .onAppear { proxy.scrollTo(selection) }
                    .onChange(of: selection) { _, newValue in
                        proxy.scrollTo(newValue)
                    }
                }
                if scrolls {
                    scrollBar(height: geo.size.height, visible: visible)
                }
            }
        }
        .id(pageID)
    }

    /// Colour of the playing track when it is not highlighted: deep blue on a light blue band.
    static let playingText = Color(red: 0.0, green: 0.27, blue: 0.70)
    static let playingBand = Color(red: 0.82, green: 0.90, blue: 1.0)

    private func row(_ item: MenuItem, selected: Bool, playing: Bool) -> some View {
        HStack(spacing: 6) {
            if let icon = item.icon {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .bold))
                    .frame(width: 14)
            }
            // Long titles run through on the highlighted row, all others are cut off.
            MarqueeText(text: item.title, size: 16, active: selected)
                // Thicker strokes for the playing track: a second copy shifted by a fraction of a point.
                .shadow(color: playing ? (selected ? .white : Self.playingText) : .clear, radius: 0, x: 0.7, y: 0)
            if playing {
                PlayIcon()
                    .fill(selected ? Color.white : Self.playingText)
                    .frame(width: 8, height: 9)
            }
            // Like the reference: arrow only on the highlighted row, in white.
            if item.showsArrow, selected {
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .heavy))
            }
        }
        .padding(.leading, 7)
        .padding(.trailing, 6)
        .frame(height: ScreenView.rowHeight)
        .foregroundStyle(selected ? Color.white : (playing ? Self.playingText : Color.black))
        .background {
            if playing, !selected {
                Rectangle().fill(Self.playingBand)
                    .overlay(alignment: .leading) { Rectangle().fill(Self.playingText).frame(width: 3) }
            }
            if selected {
                ZStack(alignment: .top) {
                    Rectangle().fill(theme.highlight)
                    // Gloss on the upper half.
                    Rectangle()
                        .fill(LinearGradient(colors: [.white.opacity(0.35), .white.opacity(0.08)],
                                             startPoint: .top, endPoint: .bottom))
                        .frame(height: ScreenView.rowHeight / 2)
                }
            }
        }
    }

    private func scrollBar(height: CGFloat, visible: Int) -> some View {
        let thumb = max(height * CGFloat(visible) / CGFloat(items.count), 14)
        let maxOffset = height - thumb
        let fraction = items.count > 1 ? CGFloat(selection) / CGFloat(items.count - 1) : 0
        return ZStack(alignment: .top) {
            Rectangle().fill(Color(white: 0.90))
            Rectangle()
                .fill(LinearGradient(colors: [Color(white: 0.55), Color(white: 0.35)],
                                     startPoint: .leading, endPoint: .trailing))
                .frame(height: thumb)
                .offset(y: maxOffset * fraction)
        }
        .frame(width: 6)
        .overlay(alignment: .leading) {
            Rectangle().fill(Color(white: 0.70)).frame(width: 1)
        }
    }
}

// MARK: Cover preview

/// Right half of the main menu: album covers that slowly zoom and drift, then cross-fade.
struct CoverSlideshow: View {
    let model: AppModel

    @State private var image: UIImage?
    @State private var zoomed = false
    @State private var slide = 0

    var body: some View {
        ZStack {
            Color.black
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .scaleEffect(zoomed ? 1.25 : 1.05, anchor: slide % 2 == 0 ? .topLeading : .bottomTrailing)
                    .id(slide)
                    .transition(.opacity)
            }
        }
        .task {
            while !Task.isCancelled {
                // Battery: no new covers while the screen is off or the app is in the background.
                if model.sceneActive { await showNext() }
                try? await Task.sleep(for: .seconds(7))
            }
        }
    }

    private func showNext() async {
        let albums = model.library.albumEntries
        guard !albums.isEmpty else { return }
        for _ in 0..<6 {
            let album = albums[Int.random(in: albums.indices)]
            if let art = await model.library.artwork(for: album.cover) {
                zoomed = false
                withAnimation(.easeInOut(duration: 0.8)) {
                    image = art
                    slide += 1
                }
                withAnimation(.linear(duration: 7.5)) { zoomed = true }
                return
            }
        }
    }
}

// MARK: Letter bar

/// Narrow bar on the left of music lists: # and A–Z, the initial of the highlighted row bold,
/// all others faint (user wish 14.12.2026).
struct LetterBar: View {
    /// Share of the display width; 5 % chosen by the user after testing 2, 5 and 8 % (19.12.2026).
    static let widthFraction: CGFloat = 0.05

    let current: String

    static let letters = ["#"] + "ABCDEFGHIJKLMNOPQRSTUVWXYZ".map { String($0) }

    var body: some View {
        GeometryReader { geo in
            let rowHeight = geo.size.height / CGFloat(Self.letters.count)
            let size = max(min(rowHeight * 0.85, geo.size.width * 0.9), 5)
            VStack(spacing: 0) {
                ForEach(Self.letters, id: \.self) { letter in
                    let active = letter == current
                    Text(letter)
                        .font(.custom(active ? "HelveticaNeue-Bold" : "HelveticaNeue-Medium", fixedSize: size))
                        .foregroundStyle(Color.black.opacity(active ? 1 : 0.22))
                        .scaleEffect(active ? 1.15 : 1)
                        .frame(width: geo.size.width, height: rowHeight)
                }
            }
        }
        .background(Color(white: 0.96))
        .overlay(alignment: .trailing) {
            Rectangle().fill(Color(white: 0.82)).frame(width: 1)
        }
    }
}
