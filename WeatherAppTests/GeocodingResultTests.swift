import XCTest

final class GeocodingResultTests: XCTestCase {
    func testDisplayNameIncludesAdminRegionAndCountryWhenPresent() {
        let result = GeocodingResult(
            id: 42,
            name: "Paris",
            latitude: 48.8566,
            longitude: 2.3522,
            country: "France",
            countryCode: "FR",
            timezone: "Europe/Paris",
            admin1: "Ile-de-France"
        )

        XCTAssertEqual(result.displayName, "Paris, Ile-de-France, France")
    }

    func testToCityPrefersCountryCodeAndTimezone() {
        let result = GeocodingResult(
            id: 7,
            name: "Tokyo",
            latitude: 35.6762,
            longitude: 139.6503,
            country: "Japan",
            countryCode: "JP",
            timezone: "Asia/Tokyo",
            admin1: nil
        )

        let city = result.toCity()

        XCTAssertEqual(city.name, "Tokyo")
        XCTAssertEqual(city.country, "JP")
        XCTAssertEqual(city.timezone, "Asia/Tokyo")
        XCTAssertEqual(city.latitude, 35.6762)
        XCTAssertEqual(city.longitude, 139.6503)
    }

    func testToCityFallsBackToCountryAndAutoTimezone() {
        let result = GeocodingResult(
            id: 8,
            name: "Reykjavik",
            latitude: 64.1466,
            longitude: -21.9426,
            country: "Iceland",
            countryCode: nil,
            timezone: nil,
            admin1: nil
        )

        let city = result.toCity()

        XCTAssertEqual(city.country, "Iceland")
        XCTAssertEqual(city.timezone, "auto")
    }
}
