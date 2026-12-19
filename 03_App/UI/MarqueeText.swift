import SwiftUI

/// One line of text that fills the offered width. If the text is too long it waits,
/// moves slowly to the left until it has run through once, and starts again.
/// Short texts stand still and cost nothing: the timeline only exists while needed.
struct MarqueeText: View {
    let text: String
    let size: CGFloat
    var weight: PlayerFontWeight = .bold
    var alignment: Alignment = .leading
    /// false = cut off with "…" and stand still (list rows that are not highlighted).
    var active = true

    /// Points per second, pause before each run, gap between the end and the next start.
    private static let speed: Double = 28
    private static let pause: Double = 1.5
    private static let gap: CGFloat = 36

    @State private var boxWidth: CGFloat = 0
    @State private var textWidth: CGFloat = 0
    @State private var start = Date()

    private var scrolls: Bool { active && boxWidth > 0 && textWidth > boxWidth + 1 }

    var body: some View {
        Text(text)
            .playerFont(size, weight)
            .lineLimit(1)
            .opacity(scrolls ? 0 : 1)
            .frame(maxWidth: .infinity, alignment: alignment)
            .onGeometryChange(for: CGFloat.self, of: { $0.size.width }) { boxWidth = $0 }
            .background(alignment: .leading) {
                // Invisible copy in full length, only for measuring.
                Text(text)
                    .playerFont(size, weight)
                    .lineLimit(1)
                    .fixedSize()
                    .hidden()
                    .onGeometryChange(for: CGFloat.self, of: { $0.size.width }) { textWidth = $0 }
            }
            .overlay(alignment: .leading) {
                if scrolls {
                    TimelineView(.animation(minimumInterval: 1.0 / 30)) { context in
                        HStack(spacing: Self.gap) {
                            Text(text).playerFont(size, weight).lineLimit(1).fixedSize()
                            Text(text).playerFont(size, weight).lineLimit(1).fixedSize()
                        }
                        .offset(x: offset(at: context.date))
                        .frame(width: boxWidth, alignment: .leading)
                    }
                }
            }
            .clipped()
            .onChange(of: text) { start = Date() }
            .onChange(of: scrolls) { start = Date() }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(text)
    }

    private func offset(at date: Date) -> CGFloat {
        let distance = Double(textWidth + Self.gap)
        let cycle = Self.pause + distance / Self.speed
        let t = max(date.timeIntervalSince(start), 0).truncatingRemainder(dividingBy: cycle)
        return t < Self.pause ? 0 : -CGFloat((t - Self.pause) * Self.speed)
    }
}
