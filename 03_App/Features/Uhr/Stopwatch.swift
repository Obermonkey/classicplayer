import Foundation
import Observation
import SwiftUI

/// Stopwatch with laps. Play/Pause starts and stops, center records a lap (running)
/// or resets (stopped), like the original.
@MainActor
@Observable
final class Stopwatch {
    private(set) var isRunning = false
    private(set) var laps: [Double] = []
    private var startDate: Date?
    private var accumulated: Double = 0
    private var lapStart: Double = 0

    func elapsed(at date: Date = Date()) -> Double {
        // The screen may pass a date just before the start; never show a negative time.
        accumulated + (startDate.map { max(date.timeIntervalSince($0), 0) } ?? 0)
    }

    func currentLap(at date: Date = Date()) -> Double { max(elapsed(at: date) - lapStart, 0) }

    func toggle() {
        if isRunning {
            accumulated = elapsed()
            startDate = nil
        } else {
            startDate = Date()
        }
        isRunning.toggle()
    }

    func lapOrReset() {
        if isRunning {
            let now = elapsed()
            laps.insert(now - lapStart, at: 0)
            lapStart = now
        } else {
            accumulated = 0
            lapStart = 0
            laps = []
        }
    }

    static func format(_ t: Double) -> String {
        let hundredths = Int((t * 100).rounded(.down))
        let h = hundredths / 360_000
        let m = (hundredths / 6000) % 60
        let s = (hundredths / 100) % 60
        let cs = hundredths % 100
        return h > 0 ? String(format: "%d:%02d:%02d,%02d", h, m, s, cs)
                     : String(format: "%02d:%02d,%02d", m, s, cs)
    }
}

struct StopwatchView: View {
    let stopwatch: Stopwatch

    var body: some View {
        // Battery: only ticks while the stopwatch runs.
        TimelineView(.animation(minimumInterval: 0.05, paused: !stopwatch.isRunning)) { context in
            VStack(spacing: 6) {
                Text(Stopwatch.format(stopwatch.elapsed(at: context.date)))
                    .playerFont(36, .bold)
                    .monospacedDigit()
                    .padding(.top, 10)
                Text("Runde \(stopwatch.laps.count + 1): \(Stopwatch.format(stopwatch.currentLap(at: context.date)))")
                    .playerFont(13, .bold)
                    .foregroundStyle(Color(white: 0.35))
                    .monospacedDigit()
                Rectangle().fill(Color(white: 0.8)).frame(height: 1).padding(.horizontal, 10)
                lapList
                Spacer(minLength: 0)
                Text(stopwatch.isRunning ? "Play/Pause: Stopp · Mitte: Runde" : "Play/Pause: Start · Mitte: Zurücksetzen")
                    .playerFont(11, .bold)
                    .foregroundStyle(Color(white: 0.45))
                    .padding(.bottom, 6)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .foregroundStyle(Color.black)
        }
    }

    private var lapList: some View {
        let fastest = stopwatch.laps.min()
        let slowest = stopwatch.laps.max()
        return VStack(spacing: 2) {
            ForEach(Array(stopwatch.laps.prefix(4).enumerated()), id: \.offset) { i, lap in
                HStack {
                    Text("Runde \(stopwatch.laps.count - i)")
                    Spacer()
                    if stopwatch.laps.count > 1, lap == fastest {
                        Text("schnellste").foregroundStyle(Color(red: 0.1, green: 0.55, blue: 0.1))
                    } else if stopwatch.laps.count > 1, lap == slowest {
                        Text("langsamste").foregroundStyle(Color(red: 0.75, green: 0.1, blue: 0.1))
                    }
                    Text(Stopwatch.format(lap)).monospacedDigit()
                }
                .playerFont(13, .bold)
            }
        }
        .padding(.horizontal, 14)
    }
}
