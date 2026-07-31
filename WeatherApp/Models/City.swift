import Foundation

struct City: Identifiable, Codable, Equatable, Hashable {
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

    static let defaultCities: [City] = [
        City(name: "San Francisco", country: "US", latitude: 37.7749, longitude: -122.4194, timezone: "America/Los_Angeles")
    ]
}

// MARK: - Geocoding API Response

struct GeocodingResponse: Codable {
    let results: [GeocodingResult]?
}

struct GeocodingResult: Codable, Identifiable {
    let id: Int
    let name: String
    let latitude: Double
    let longitude: Double
    let country: String?
    let countryCode: String?
    let timezone: String?
    let admin1: String?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case latitude
        case longitude
        case country
        case countryCode = "country_code"
        case timezone
        case admin1
    }

    var displayName: String {
        var parts = [name]
        if let admin1 { parts.append(admin1) }
        if let country { parts.append(country) }
        return parts.joined(separator: ", ")
    }

    func toCity() -> City {
        City(
            name: name,
            country: countryCode ?? country ?? "",
            latitude: latitude,
            longitude: longitude,
            timezone: timezone ?? "auto"
        )
    }
}
