import SwiftUI
import UIKit

/// Derives a highlight color from an album cover ("Farben passend zum Cover").
enum CoverColor {
    /// Average color, made strong and dark enough for white text. Nil for grey covers.
    static func accent(from image: UIImage) -> Color? {
        let size = CGSize(width: 8, height: 8)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let small = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
        guard let cg = small.cgImage,
              let data = cg.dataProvider?.data,
              let bytes = CFDataGetBytePtr(data) else { return nil }
        let bytesPerPixel = cg.bitsPerPixel / 8
        guard bytesPerPixel >= 3 else { return nil }
        // Pick the most saturated of the 64 pixels rather than the plain average,
        // so a colorful detail wins over a large grey area.
        var best: (h: CGFloat, s: CGFloat, b: CGFloat) = (0, 0, 0)
        for y in 0..<cg.height {
            for x in 0..<cg.width {
                let i = y * cg.bytesPerRow + x * bytesPerPixel
                let color = UIColor(red: CGFloat(bytes[i]) / 255, green: CGFloat(bytes[i + 1]) / 255,
                                    blue: CGFloat(bytes[i + 2]) / 255, alpha: 1)
                var h: CGFloat = 0, s: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
                color.getHue(&h, saturation: &s, brightness: &b, alpha: &a)
                if s * b > best.s * best.b { best = (h, s, b) }
            }
        }
        guard best.s > 0.18, best.b > 0.15 else { return nil }
        return Color(hue: Double(best.h),
                     saturation: Double(min(max(best.s, 0.45), 0.85)),
                     brightness: Double(min(max(best.b, 0.45), 0.72)))
    }
}

extension PlayerTheme {
    /// Same theme with another highlight color (gradient from light to dark).
    func withHighlight(_ color: Color?) -> PlayerTheme {
        guard let color else { return self }
        return PlayerTheme(
            name: name, body: body, wheel: wheel, wheelEdge: wheelEdge, wheelLabel: wheelLabel,
            center: center, centerPressed: centerPressed,
            screenBackground: screenBackground, screenText: screenText,
            header: header, headerText: headerText,
            highlight: LinearGradient(colors: [color.opacity(0.8), color], startPoint: .top, endPoint: .bottom),
            highlightText: .white)
    }
}
