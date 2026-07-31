import Foundation

struct CurrentConditions: Codable {
    let temperature: Double
    let apparentTemperature: Double
    let humidity: Int
    let weatherCode: Int
    let windSpeed: Double
    let windDirection: Double
    let windGusts: Double
    let pressure: Double
    let cloudCover: Int
    let isDay: Bool
}

struct HourlyForecast: Codable {
    let time: [String]
    let temperature: [Double]
    let weatherCode: [Int]
    let precipitationProbability: [Int]
    let uvIndex: [Double]
    let visibility: [Double]
}

struct DailyForecast: Codable {
    let time: [String]
    let weatherCode: [Int]
    let tempMax: [Double]
    let tempMin: [Double]
    let precipitationProbabilityMax: [Int]
    let uvIndexMax: [Double]
    let sunrise: [String]
    let sunset: [String]
}

struct WeatherSnapshot: Codable {
    let latitude: Double
    let longitude: Double
    let current: CurrentConditions?
    let hourly: HourlyForecast?
    let daily: DailyForecast?
}