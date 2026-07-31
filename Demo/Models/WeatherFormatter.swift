import Foundation

enum WeatherFormatter {
    static func temperature(_ value: Double, useCelsius: Bool) -> String {
        let converted = useCelsius ? (value - 32) * 5 / 9 : value
        return "\(Int(converted.rounded()))°"
    }

    static func high(_ value: Double, useCelsius: Bool) -> String {
        "H:\(temperature(value, useCelsius: useCelsius))"
    }

    static func low(_ value: Double, useCelsius: Bool) -> String {
        "L:\(temperature(value, useCelsius: useCelsius))"
    }

    static func windDirection(degrees: Double) -> String {
        let dirs = ["N", "NNE", "NE", "ENE", "E", "ESE", "SE", "SSE",
                    "S", "SSW", "SW", "WSW", "W", "WNW", "NW", "NNW"]
        let idx = Int((degrees + 11.25) / 22.5) % 16
        return dirs[idx]
    }

    static func hour(from date: Date, timeZoneIdentifier: String) -> String {
        let f = DateFormatter()
        f.dateFormat = "ha"
        if !timeZoneIdentifier.isEmpty, let tz = TimeZone(identifier: timeZoneIdentifier) {
            f.timeZone = tz
        }
        return f.string(from: date).lowercased()
    }

    static func dayName(from date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "EEE"
        return f.string(from: date)
    }

    static func time(from date: Date, timeZoneIdentifier: String) -> String {
        let f = DateFormatter()
        f.dateFormat = "h:mm a"
        if !timeZoneIdentifier.isEmpty, let tz = TimeZone(identifier: timeZoneIdentifier) {
            f.timeZone = tz
        }
        return f.string(from: date)
    }
}