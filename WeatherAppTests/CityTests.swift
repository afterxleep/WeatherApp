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

    func testDemoLoginAuthenticatesValidCredentials() {
        var state = DemoLoginState(email: "demo@weather.app", password: "forecast")

        XCTAssertNil(state.submit())
        XCTAssertTrue(state.isAuthenticated)
    }

    func testDemoLoginRejectsInvalidCredentials() {
        var state = DemoLoginState(email: "weather", password: "")

        XCTAssertEqual(state.submit(), .invalidEmail)
        XCTAssertFalse(state.isAuthenticated)
    }
}
