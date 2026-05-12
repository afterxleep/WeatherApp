import Foundation
import OSLog

/// Centralized OSLog loggers for the WeatherApp. Each category groups a
/// distinct area of the app so output can be filtered in Console.app or with
/// `log stream --predicate 'subsystem == "co.danielbernal.WeatherApp"'`.
enum AppLogger {
    static let subsystem = Bundle.main.bundleIdentifier ?? "co.danielbernal.WeatherApp"

    static let app = Logger(subsystem: subsystem, category: "App")
    static let ui = Logger(subsystem: subsystem, category: "UI")
    static let viewModel = Logger(subsystem: subsystem, category: "ViewModel")
    static let search = Logger(subsystem: subsystem, category: "Search")
    static let weatherAPI = Logger(subsystem: subsystem, category: "WeatherAPI")
    static let geocodingAPI = Logger(subsystem: subsystem, category: "GeocodingAPI")
    static let storage = Logger(subsystem: subsystem, category: "Storage")
    static let gesture = Logger(subsystem: subsystem, category: "Gesture")
}
