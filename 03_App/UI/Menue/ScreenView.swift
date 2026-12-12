import SwiftUI
import UIKit

/// The "display" in the upper half: header bar plus the current menu page.
struct ScreenView: View {
    let navigator: MenuNavigator
    let theme: PlayerTheme

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider().background(Color(white: 0.6))
            content
        }
        .background(theme.screenBackground)
    }

    private var header: some View {
        ZStack {
            Text(navigator.current.title)
                .font(.system(size: 15, weight: .semibold))
                .lineLimit(1)
                .padding(.horizontal, 44)
            HStack {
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

    @ViewBuilder
    private var content: some View {
        let page = navigator.current
        if page.isPlaceholder {
            VStack(spacing: 10) {
                Image(systemName: "hammer")
                    .font(.system(size: 34))
                Text("\(page.title) kommt bald")
                    .font(.system(size: 17, weight: .medium))
            }
            .foregroundStyle(theme.screenText.opacity(0.6))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollViewReader { proxy in
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 0) {
                        ForEach(Array(page.items.enumerated()), id: \.offset) { index, item in
                            row(item, selected: index == page.selection)
                                .id(index)
                        }
                    }
                }
                .scrollDisabled(true)
                .onChange(of: page.selection) { _, newValue in
                    proxy.scrollTo(newValue)
                }
            }
            .id(page.id)
        }
    }

    private func row(_ item: MenuItem, selected: Bool) -> some View {
        HStack {
            Text(item.title)
                .font(.system(size: 19, weight: .semibold))
                .lineLimit(1)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .bold))
        }
        .padding(.horizontal, 10)
        .frame(height: 36)
        .foregroundStyle(selected ? theme.highlightText : theme.screenText)
        .background {
            if selected { Rectangle().fill(theme.highlight) }
        }
    }
}

/// Small battery symbol in the header, updated by the system.
struct BatteryIndicator: View {
    @State private var level: Float = -1

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 15))
            .onAppear {
                UIDevice.current.isBatteryMonitoringEnabled = true
                level = UIDevice.current.batteryLevel
            }
            .onReceive(NotificationCenter.default.publisher(
                for: UIDevice.batteryLevelDidChangeNotification)) { _ in
                level = UIDevice.current.batteryLevel
            }
    }

    private var symbol: String {
        switch level {
        case ..<0: return "battery.100percent"
        case ..<0.15: return "battery.0percent"
        case ..<0.4: return "battery.25percent"
        case ..<0.65: return "battery.50percent"
        case ..<0.9: return "battery.75percent"
        default: return "battery.100percent"
        }
    }
}
