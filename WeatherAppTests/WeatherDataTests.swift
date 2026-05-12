import XCTest

final class WeatherDataTests: XCTestCase {
    func testHourlyForecastItemReturnsNowForCurrentHour() {
        let item = HourlyForecastItem(
            time: Date(timeIntervalSince1970: 0),
            temperature: 72,
            weatherCode: 1,
            precipitationProbability: 10,
            isNow: true,
            timeZoneIdentifier: "UTC"
        )

        XCTAssertEqual(item.timeString, "Now")
    }

    func testHourlyForecastItemFormatsHourInLowercase() {
        let item = HourlyForecastItem(
            time: Date(timeIntervalSince1970: 13 * 60 * 60),
            temperature: 72,
            weatherCode: 1,
            precipitationProbability: 10,
            isNow: false,
            timeZoneIdentifier: "UTC"
        )

        XCTAssertEqual(item.timeString, "1pm")
    }

    func testDailyForecastItemReturnsTodayForCurrentDay() {
        let item = DailyForecastItem(
            date: Date(),
            weatherCode: 2,
            temperatureMin: 55,
            temperatureMax: 76,
            overallMin: 50,
            overallMax: 80,
            precipitationProbability: 20,
            isToday: true
        )

        XCTAssertEqual(item.dayString, "Today")
    }
}
