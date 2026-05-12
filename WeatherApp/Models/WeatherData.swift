import Foundation

// MARK: - Open-Meteo API Response

struct WeatherResponse: Codable {
    let latitude: Double
    let longitude: Double
    let current: CurrentWeather?
    let hourly: HourlyWeather?
    let daily: DailyWeather?
}

struct CurrentWeather: Codable {
    let time: String
    let temperature2m: Double
    let relativeHumidity2m: Int
    let apparentTemperature: Double
    let weatherCode: Int
    let windSpeed10m: Double
    let windDirection10m: Double
    let windGusts10m: Double
    let surfacePressure: Double
    let cloudCover: Int
    let isDay: Int

    enum CodingKeys: String, CodingKey {
        case time
        case temperature2m = "temperature_2m"
        case relativeHumidity2m = "relative_humidity_2m"
        case apparentTemperature = "apparent_temperature"
        case weatherCode = "weather_code"
        case windSpeed10m = "wind_speed_10m"
        case windDirection10m = "wind_direction_10m"
        case windGusts10m = "wind_gusts_10m"
        case surfacePressure = "surface_pressure"
        case cloudCover = "cloud_cover"
        case isDay = "is_day"
    }
}

struct HourlyWeather: Codable {
    let time: [String]
    let temperature2m: [Double]
    let relativeHumidity2m: [Int]
    let apparentTemperature: [Double]
    let weatherCode: [Int]
    let windSpeed10m: [Double]
    let windDirection10m: [Double]
    let windGusts10m: [Double]
    let precipitationProbability: [Int]
    let uvIndex: [Double]
    let visibility: [Double]

    enum CodingKeys: String, CodingKey {
        case time
        case temperature2m = "temperature_2m"
        case relativeHumidity2m = "relative_humidity_2m"
        case apparentTemperature = "apparent_temperature"
        case weatherCode = "weather_code"
        case windSpeed10m = "wind_speed_10m"
        case windDirection10m = "wind_direction_10m"
        case windGusts10m = "wind_gusts_10m"
        case precipitationProbability = "precipitation_probability"
        case uvIndex = "uv_index"
        case visibility
    }
}

struct DailyWeather: Codable {
    let time: [String]
    let weatherCode: [Int]
    let temperature2mMax: [Double]
    let temperature2mMin: [Double]
    let apparentTemperatureMax: [Double]
    let apparentTemperatureMin: [Double]
    let windSpeed10mMax: [Double]
    let windGusts10mMax: [Double]
    let windDirection10mDominant: [Double]
    let precipitationProbabilityMax: [Int]
    let uvIndexMax: [Double]
    let sunrise: [String]
    let sunset: [String]

    enum CodingKeys: String, CodingKey {
        case time
        case weatherCode = "weather_code"
        case temperature2mMax = "temperature_2m_max"
        case temperature2mMin = "temperature_2m_min"
        case apparentTemperatureMax = "apparent_temperature_max"
        case apparentTemperatureMin = "apparent_temperature_min"
        case windSpeed10mMax = "wind_speed_10m_max"
        case windGusts10mMax = "wind_gusts_10m_max"
        case windDirection10mDominant = "wind_direction_10m_dominant"
        case precipitationProbabilityMax = "precipitation_probability_max"
        case uvIndexMax = "uv_index_max"
        case sunrise
        case sunset
    }
}

// MARK: - Display Models

struct HourlyForecastItem: Identifiable {
    let id = UUID()
    let time: Date
    let temperature: Double
    let weatherCode: Int
    let precipitationProbability: Int
    let isNow: Bool
    var timeZoneIdentifier: String = ""

    var timeString: String {
        if isNow { return "Now" }
        let formatter = DateFormatter()
        formatter.dateFormat = "ha"
        if !timeZoneIdentifier.isEmpty, let tz = TimeZone(identifier: timeZoneIdentifier) {
            formatter.timeZone = tz
        }
        return formatter.string(from: time).lowercased()
    }

    var iconName: String {
        WeatherIcon.sfSymbol(for: weatherCode, isNight: isNightTime)
    }

    private var isNightTime: Bool {
        var calendar = Calendar.current
        if !timeZoneIdentifier.isEmpty, let tz = TimeZone(identifier: timeZoneIdentifier) {
            calendar.timeZone = tz
        }
        let hour = calendar.component(.hour, from: time)
        return hour < 6 || hour >= 20
    }
}

struct DailyForecastItem: Identifiable {
    let id = UUID()
    let date: Date
    let weatherCode: Int
    let temperatureMin: Double
    let temperatureMax: Double
    let overallMin: Double
    let overallMax: Double
    let precipitationProbability: Int
    let isToday: Bool

    var dayString: String {
        if isToday { return "Today" }
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }

    var iconName: String {
        WeatherIcon.sfSymbol(for: weatherCode, isNight: false)
    }
}
