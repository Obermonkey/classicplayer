import Foundation
import Observation

/// A city for the world clock.
struct City: Hashable {
    let name: String
    let zone: String
}

/// Curated city list, grouped by region (like the original's region → city picker).
enum CityCatalog {
    static let regions: [(name: String, cities: [City])] = [
        ("Europa", [
            City(name: "Amsterdam", zone: "Europe/Amsterdam"),
            City(name: "Athen", zone: "Europe/Athens"),
            City(name: "Berlin", zone: "Europe/Berlin"),
            City(name: "Istanbul", zone: "Europe/Istanbul"),
            City(name: "Lissabon", zone: "Europe/Lisbon"),
            City(name: "London", zone: "Europe/London"),
            City(name: "Madrid", zone: "Europe/Madrid"),
            City(name: "Moskau", zone: "Europe/Moscow"),
            City(name: "Paris", zone: "Europe/Paris"),
            City(name: "Rom", zone: "Europe/Rome"),
            City(name: "Stockholm", zone: "Europe/Stockholm"),
            City(name: "Wien", zone: "Europe/Vienna"),
            City(name: "Zürich", zone: "Europe/Zurich"),
        ]),
        ("Nordamerika", [
            City(name: "Chicago", zone: "America/Chicago"),
            City(name: "Denver", zone: "America/Denver"),
            City(name: "Los Angeles", zone: "America/Los_Angeles"),
            City(name: "Mexiko-Stadt", zone: "America/Mexico_City"),
            // Same time as New York; the alias keeps the two cities apart.
            City(name: "Miami", zone: "US/Eastern"),
            City(name: "New York", zone: "America/New_York"),
            City(name: "Toronto", zone: "America/Toronto"),
            City(name: "Vancouver", zone: "America/Vancouver"),
        ]),
        ("Südamerika", [
            City(name: "Bogotá", zone: "America/Bogota"),
            City(name: "Buenos Aires", zone: "America/Argentina/Buenos_Aires"),
            City(name: "Rio de Janeiro", zone: "America/Sao_Paulo"),
            City(name: "Santiago", zone: "America/Santiago"),
        ]),
        ("Asien", [
            City(name: "Bangkok", zone: "Asia/Bangkok"),
            City(name: "Dubai", zone: "Asia/Dubai"),
            City(name: "Hongkong", zone: "Asia/Hong_Kong"),
            City(name: "Mumbai", zone: "Asia/Kolkata"),
            City(name: "Peking", zone: "Asia/Shanghai"),
            City(name: "Seoul", zone: "Asia/Seoul"),
            City(name: "Singapur", zone: "Asia/Singapore"),
            City(name: "Tokio", zone: "Asia/Tokyo"),
        ]),
        ("Afrika", [
            City(name: "Kairo", zone: "Africa/Cairo"),
            City(name: "Kapstadt", zone: "Africa/Johannesburg"),
            City(name: "Lagos", zone: "Africa/Lagos"),
            City(name: "Nairobi", zone: "Africa/Nairobi"),
        ]),
        ("Ozeanien", [
            City(name: "Auckland", zone: "Pacific/Auckland"),
            City(name: "Honolulu", zone: "Pacific/Honolulu"),
            City(name: "Perth", zone: "Australia/Perth"),
            City(name: "Sydney", zone: "Australia/Sydney"),
        ]),
    ]

    static func name(for zone: String) -> String {
        if zone == TimeZone.current.identifier { return "Ortszeit" }
        for region in regions {
            if let city = region.cities.first(where: { $0.zone == zone }) { return city.name }
        }
        return zone.split(separator: "/").last.map { $0.replacingOccurrences(of: "_", with: " ") } ?? zone
    }
}

/// The clocks the user keeps (local time first), stored in UserDefaults.
@MainActor
@Observable
final class WorldClockStore {
    private(set) var zones: [String]

    init() {
        let saved = UserDefaults.standard.stringArray(forKey: "worldClocks") ?? []
        zones = [TimeZone.current.identifier] + saved.filter { $0 != TimeZone.current.identifier }
    }

    func add(_ zone: String) {
        guard !zones.contains(zone) else { return }
        zones.append(zone)
        save()
    }

    func remove(_ zone: String) {
        guard zone != TimeZone.current.identifier else { return }
        zones.removeAll { $0 == zone }
        save()
    }

    private func save() {
        UserDefaults.standard.set(Array(zones.dropFirst()), forKey: "worldClocks")
    }

    static func timeString(_ date: Date, zone: String) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "de_DE")
        f.timeZone = TimeZone(identifier: zone)
        f.dateFormat = "HH:mm"
        return f.string(from: date)
    }

    static func dateString(_ date: Date, zone: String) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "de_DE")
        f.timeZone = TimeZone(identifier: zone)
        f.dateFormat = "EEE, d. MMM yyyy"
        return f.string(from: date)
    }
}
