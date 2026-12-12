import SwiftUI
import UIKit

/// The "display" in the upper half: header bar plus the current page.
struct ScreenView: View {
    let model: AppModel
    let theme: PlayerTheme

    var body: some View {
        VStack(spacing: 0) {
            header
            Rectangle().fill(Color(white: 0.55)).frame(height: 1)
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(theme.screenBackground)
        .overlay { overlays }
    }

    // MARK: Header: play state, title, battery (like the original)

    private var header: some View {
        ZStack {
            Text(model.navigator.current.title)
                .playerFont(15, .bold)
                .lineLimit(1)
                .padding(.horizontal, 44)
            HStack {
                if model.engine.current != nil {
                    Group {
                        if model.engine.isPlaying {
                            PlayIcon().frame(width: 9, height: 10)
                        } else {
                            PauseIcon().frame(width: 9, height: 10)
                        }
                    }
                }
                Spacer()
                BatteryIndicator()
            }
            .padding(.horizontal, 8)
        }
        .foregroundStyle(theme.headerText)
        .frame(height: 28)
        .frame(maxWidth: .infinity)
        .background(theme.header)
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
                list(items, selection: page.selection, pageID: page.id)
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
        case .message(let text):
            message(text)
        }
    }

    @ViewBuilder
    private var overlays: some View {
        if let letter = model.jumpLetter {
            Text(letter)
                .playerFont(44, .bold)
                .foregroundStyle(.white)
                .frame(width: 76, height: 76)
                .background(Color.black.opacity(0.65))
        } else if let toast = model.toast {
            Text(toast)
                .playerFont(15, .bold)
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color.black.opacity(0.7))
        }
    }

    private func message(_ text: String) -> some View {
        Text(text)
            .playerFont(17, .medium)
            .multilineTextAlignment(.center)
            .foregroundStyle(theme.screenText.opacity(0.6))
            .padding()
    }

    private func list(_ items: [MenuItem], selection: Int, pageID: UUID) -> some View {
        ScrollViewReader { proxy in
            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                        row(item, selected: index == selection)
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
        .id(pageID)
    }

    private func row(_ item: MenuItem, selected: Bool) -> some View {
        HStack(spacing: 8) {
            if let icon = item.icon {
                Image(systemName: icon)
                    .font(.system(size: 13))
                    .frame(width: 18)
            }
            Text(item.title)
                .playerFont(18, .bold)
                .lineLimit(1)
            Spacer()
            if item.showsArrow {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .heavy))
            }
        }
        .padding(.horizontal, 10)
        .frame(height: 36)
        .foregroundStyle(selected ? theme.highlightText : theme.screenText)
        .background {
            if selected { Rectangle().fill(theme.highlight) }
        }
    }
}

/// Small battery symbol in the header, with charging state.
struct BatteryIndicator: View {
    @State private var level: Float = -1
    @State private var state: UIDevice.BatteryState = .unknown

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 15))
            .onAppear(perform: refresh)
            .onReceive(NotificationCenter.default.publisher(for: UIDevice.batteryLevelDidChangeNotification)) { _ in
                refresh()
            }
            .onReceive(NotificationCenter.default.publisher(for: UIDevice.batteryStateDidChangeNotification)) { _ in
                refresh()
            }
    }

    private func refresh() {
        UIDevice.current.isBatteryMonitoringEnabled = true
        level = UIDevice.current.batteryLevel
        state = UIDevice.current.batteryState
    }

    private var symbol: String {
        if state == .charging || state == .full { return "battery.100percent.bolt" }
        switch level {
        case ..<0: return "battery.100percent"
        case ..<0.2: return "battery.0percent"
        case ..<0.4: return "battery.25percent"
        case ..<0.65: return "battery.50percent"
        case ..<0.9: return "battery.75percent"
        default: return "battery.100percent"
        }
    }
}
