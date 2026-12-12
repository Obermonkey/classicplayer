import SwiftUI

/// Full-screen clock for one time zone: analog face (light by day, dark at night,
/// like the original), digital time, city and date. Own drawing.
struct ClockView: View {
    let zone: String

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let parts = Self.components(context.date, zone: zone)
            let night = parts.hour < 6 || parts.hour >= 19
            HStack(spacing: 18) {
                AnalogClockFace(hour: parts.hour, minute: parts.minute, second: parts.second, night: night)
                    .frame(width: 128, height: 128)
                VStack(alignment: .leading, spacing: 6) {
                    Text(CityCatalog.name(for: zone))
                        .playerFont(17, .bold)
                    Text(WorldClockStore.timeString(context.date, zone: zone))
                        .playerFont(30, .bold)
                        .monospacedDigit()
                    Text(WorldClockStore.dateString(context.date, zone: zone))
                        .playerFont(12, .bold)
                        .foregroundStyle(Color(white: 0.35))
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .foregroundStyle(Color.black)
        }
    }

    static func components(_ date: Date, zone: String) -> (hour: Int, minute: Int, second: Int) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: zone) ?? .current
        let c = calendar.dateComponents([.hour, .minute, .second], from: date)
        return (c.hour ?? 0, c.minute ?? 0, c.second ?? 0)
    }
}

/// Simple analog face with hour marks and three hands.
struct AnalogClockFace: View {
    let hour: Int
    let minute: Int
    let second: Int
    let night: Bool

    var body: some View {
        Canvas { context, size in
            let r = min(size.width, size.height) / 2
            let c = CGPoint(x: size.width / 2, y: size.height / 2)
            let faceRect = CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r)
            let face = Path(ellipseIn: faceRect)
            context.fill(face, with: .linearGradient(
                Gradient(colors: night ? [Color(white: 0.25), Color(white: 0.05)]
                                       : [Color.white, Color(white: 0.85)]),
                startPoint: CGPoint(x: c.x, y: c.y - r), endPoint: CGPoint(x: c.x, y: c.y + r)))
            context.stroke(face, with: .color(Color(white: night ? 0.5 : 0.55)), lineWidth: 2)

            let ink = night ? Color.white : Color.black
            for i in 0..<12 {
                let a = Double(i) / 12 * 2 * .pi
                let long = i % 3 == 0
                var tick = Path()
                tick.move(to: point(c, r * (long ? 0.78 : 0.84), a))
                tick.addLine(to: point(c, r * 0.92, a))
                context.stroke(tick, with: .color(ink), lineWidth: long ? 3 : 1.5)
            }
            let hourAngle = (Double(hour % 12) + Double(minute) / 60) / 12 * 2 * .pi
            let minuteAngle = (Double(minute) + Double(second) / 60) / 60 * 2 * .pi
            let secondAngle = Double(second) / 60 * 2 * .pi
            hand(context, c, r * 0.5, hourAngle, ink, 4)
            hand(context, c, r * 0.75, minuteAngle, ink, 2.5)
            hand(context, c, r * 0.82, secondAngle, Color(red: 0.85, green: 0.15, blue: 0.1), 1)
            context.fill(Path(ellipseIn: CGRect(x: c.x - 3, y: c.y - 3, width: 6, height: 6)), with: .color(ink))
        }
    }

    private func point(_ c: CGPoint, _ length: CGFloat, _ angle: Double) -> CGPoint {
        CGPoint(x: c.x + length * CGFloat(sin(angle)), y: c.y - length * CGFloat(cos(angle)))
    }

    private func hand(_ context: GraphicsContext, _ c: CGPoint, _ length: CGFloat,
                      _ angle: Double, _ color: Color, _ width: CGFloat) {
        var p = Path()
        p.move(to: c)
        p.addLine(to: point(c, length, angle))
        context.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .butt))
    }
}
