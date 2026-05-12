import XCTest

final class CityTests: XCTestCase {
    func testDisplayNameReturnsNameAndCountry() {
        let city = City(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
            name: "Madrid",
            country: "ES",
            latitude: 40.4168,
            longitude: -3.7038,
            timezone: "Europe/Madrid"
        )

        XCTAssertEqual(city.displayName, "Madrid, ES")
    }

    func testDefaultCitiesContainsSanFrancisco() {
        XCTAssertEqual(City.defaultCities.count, 1)
        XCTAssertEqual(City.defaultCities.first?.name, "San Francisco")
        XCTAssertEqual(City.defaultCities.first?.timezone, "America/Los_Angeles")
    }
}
