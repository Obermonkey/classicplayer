import AlarmKit
import Foundation
import Observation
import SwiftUI

/// Metadata type AlarmKit needs; MyPod stores nothing extra.
struct MyPodAlarmMetadata: AlarmMetadata {}

/// One alarm (like the original's basic alarm) via AlarmKit, so it rings even when the
/// app is closed or the phone is locked. Plus the sleep timer that pauses the music.
@MainActor
@Observable
final class AlarmController {
    enum Repeat: Int, CaseIterable {
        case never, daily, weekdays

        var label: String {
            switch self {
            case .never: return "Einmal"
            case .daily: return "Täglich"
            case .weekdays: return "Mo–Fr"
            }
        }
    }

    private(set) var isOn: Bool
    var hour: Int
    var minute: Int
    private(set) var repeatMode: Repeat
    /// Last problem (e.g. permission denied), shown as a toast.
    var errorMessage: String?

    /// Sleep timer: when it ends, the music pauses.
    private(set) var sleepEnd: Date?
    private var sleepTask: Task<Void, Never>?

    private let defaults = UserDefaults.standard
    private var alarmID: UUID

    init() {
        isOn = defaults.bool(forKey: "alarmOn")
        hour = defaults.object(forKey: "alarmHour") as? Int ?? 7
        minute = defaults.object(forKey: "alarmMinute") as? Int ?? 0
        repeatMode = Repeat(rawValue: defaults.integer(forKey: "alarmRepeat")) ?? .never
        if let raw = defaults.string(forKey: "alarmID"), let id = UUID(uuidString: raw) {
            alarmID = id
        } else {
            alarmID = UUID()
            defaults.set(alarmID.uuidString, forKey: "alarmID")
        }
    }

    var timeLabel: String { String(format: "%02d:%02d", hour, minute) }

    func toggle() async {
        isOn.toggle()
        await apply()
    }

    func cycleRepeat() async {
        let all = Repeat.allCases
        repeatMode = all[(repeatMode.rawValue + 1) % all.count]
        await apply()
    }

    /// Saves the settings and (re)schedules the system alarm.
    func apply() async {
        defaults.set(isOn, forKey: "alarmOn")
        defaults.set(hour, forKey: "alarmHour")
        defaults.set(minute, forKey: "alarmMinute")
        defaults.set(repeatMode.rawValue, forKey: "alarmRepeat")
        let ringsOnce = isOn && repeatMode == .never
        let time = DateComponents(hour: hour, minute: minute)
        defaults.set(ringsOnce ? Calendar.current.nextDate(after: Date(), matching: time, matchingPolicy: .nextTime) : nil,
                     forKey: "alarmDate")

        let manager = AlarmManager.shared
        try? manager.cancel(id: alarmID)
        guard isOn else { return }
        do {
            if manager.authorizationState == .notDetermined {
                _ = try await manager.requestAuthorization()
            }
            guard manager.authorizationState == .authorized else {
                isOn = false
                defaults.set(false, forKey: "alarmOn")
                errorMessage = "Wecker nicht erlaubt (Einstellungen › MyPod)"
                return
            }
            let stop = AlarmButton(text: "Stopp", textColor: .white, systemImageName: "stop.fill")
            let alert = AlarmPresentation.Alert(title: "MyPod-Wecker", stopButton: stop)
            let attributes = AlarmAttributes<MyPodAlarmMetadata>(
                presentation: AlarmPresentation(alert: alert), tintColor: .blue)
            let alarmTime = Alarm.Schedule.Relative.Time(hour: hour, minute: minute)
            let recurrence: Alarm.Schedule.Relative.Recurrence
            switch repeatMode {
            case .never: recurrence = .never
            case .daily: recurrence = .weekly([.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday])
            case .weekdays: recurrence = .weekly([.monday, .tuesday, .wednesday, .thursday, .friday])
            }
            let schedule = Alarm.Schedule.relative(Alarm.Schedule.Relative(time: alarmTime, repeats: recurrence))
            let configuration = AlarmManager.AlarmConfiguration<MyPodAlarmMetadata>.alarm(
                schedule: schedule, attributes: attributes)
            _ = try await manager.schedule(id: alarmID, configuration: configuration)
        } catch {
            isOn = false
            defaults.set(false, forKey: "alarmOn")
            errorMessage = "Wecker konnte nicht gestellt werden"
        }
    }

    /// A one-time alarm that has rung is off again.
    func checkExpired() {
        guard isOn, repeatMode == .never,
              let date = defaults.object(forKey: "alarmDate") as? Date, date < Date() else { return }
        isOn = false
        defaults.set(false, forKey: "alarmOn")
    }

    // MARK: Sleep timer

    static let sleepOptions = [0, 15, 30, 45, 60, 90, 120]

    func setSleepTimer(minutes: Int, onEnd: @escaping @MainActor () -> Void) {
        sleepTask?.cancel()
        guard minutes > 0 else {
            sleepEnd = nil
            return
        }
        let end = Date().addingTimeInterval(Double(minutes) * 60)
        sleepEnd = end
        sleepTask = Task {
            try? await Task.sleep(for: .seconds(Double(minutes) * 60))
            guard !Task.isCancelled else { return }
            self.sleepEnd = nil
            onEnd()
        }
    }

    var sleepLabel: String {
        guard let end = sleepEnd else { return "Aus" }
        let minutes = Int(ceil(end.timeIntervalSinceNow / 60))
        return "noch \(max(minutes, 0)) Min."
    }
}

/// Setting the alarm time with the wheel: rotate changes the selected part,
/// center switches between hours and minutes, MENU saves.
struct AlarmTimeView: View {
    let alarm: AlarmController
    let editingMinutes: Bool

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 4) {
                part(String(format: "%02d", alarm.hour), selected: !editingMinutes)
                Text(":").playerFont(40, .bold)
                part(String(format: "%02d", alarm.minute), selected: editingMinutes)
            }
            Text("Drehen: ändern · Mitte: Stunde/Minute · MENU: sichern")
                .playerFont(11, .bold)
                .foregroundStyle(Color(white: 0.4))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .foregroundStyle(Color.black)
    }

    private func part(_ text: String, selected: Bool) -> some View {
        Text(text)
            .playerFont(40, .bold)
            .monospacedDigit()
            .padding(.horizontal, 6)
            .foregroundStyle(selected ? Color.white : Color.black)
            .background {
                if selected { Rectangle().fill(PlayerTheme.blueHighlight) }
            }
    }
}
