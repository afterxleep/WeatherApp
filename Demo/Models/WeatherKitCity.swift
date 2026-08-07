import Foundation

struct WeatherKitCity: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    let name: String
    let country: String
    let latitude: Double
    let longitude: Double
    let timezone: String

    init(id: UUID = UUID(), name: String, country: String, latitude: Double, longitude: Double, timezone: String = "auto") {
        self.id = id
        self.name = name
        self.country = country
        self.latitude = latitude
        self.longitude = longitude
        self.timezone = timezone
    }

    var displayName: String {
        "\(name), \(country)"
    }

    static let defaultCities: [WeatherKitCity] = [
        WeatherKitCity(name: "San Francisco", country: "US", latitude: 37.7749, longitude: -122.4194, timezone: "America/Los_Angeles")
    ]
}