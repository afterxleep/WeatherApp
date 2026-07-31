import Testing
import Foundation

@Suite("WeatherCodeMapper")
struct WeatherCodeMapperTests {

    @Test func clearDay() {
        #expect(WeatherCodeMapper.sfSymbol(for: 0, isNight: false) == "sun.max.fill")
    }

    @Test func clearNight() {
        #expect(WeatherCodeMapper.sfSymbol(for: 0, isNight: true) == "moon.stars.fill")
    }

    @Test func thunderstormText() {
        #expect(WeatherCodeMapper.conditionText(for: 95) == "Thunderstorm")
    }

    @Test func snowGrainsText() {
        #expect(WeatherCodeMapper.conditionText(for: 77) == "Snow Grains")
    }
}

@Suite("WeatherFormatter")
struct WeatherFormatterTests {

    @Test func fahrenheitRounds() {
        #expect(WeatherFormatter.temperature(72.4, useCelsius: false) == "72°")
    }

    @Test func celsiusConverts() {
        #expect(WeatherFormatter.temperature(72.0, useCelsius: true) == "22°")
    }

    @Test func windDirectionNorth() {
        #expect(WeatherFormatter.windDirection(degrees: 0) == "N")
    }

    @Test func windDirectionEast() {
        #expect(WeatherFormatter.windDirection(degrees: 90) == "E")
    }
}