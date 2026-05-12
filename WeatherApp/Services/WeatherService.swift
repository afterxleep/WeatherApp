import Foundation
import OSLog

enum WeatherServiceError: LocalizedError {
    case invalidURL
    case networkError(Error)
    case decodingError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .networkError(let error): return "Network error: \(error.localizedDescription)"
        case .decodingError(let error): return "Data error: \(error.localizedDescription)"
        }
    }
}

final class WeatherService {
    static let shared = WeatherService()
    private let baseURL = "https://api.open-meteo.com/v1/forecast"
    private let session: URLSession
    private let log = AppLogger.weatherAPI

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 15
        self.session = URLSession(configuration: config)
        log.info("WeatherService initialized (timeout=15s, baseURL=\(self.baseURL, privacy: .public))")
    }

    func fetchWeather(latitude: Double, longitude: Double, timezone: String = "auto") async throws -> WeatherResponse {
        log.info("fetchWeather requested lat=\(latitude, privacy: .public) lon=\(longitude, privacy: .public) tz=\(timezone, privacy: .public)")

        var components = URLComponents(string: baseURL)!
        components.queryItems = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "current", value: "temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m,wind_direction_10m,wind_gusts_10m,surface_pressure,cloud_cover,is_day"),
            URLQueryItem(name: "hourly", value: "temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m,wind_direction_10m,wind_gusts_10m,precipitation_probability,uv_index,visibility"),
            URLQueryItem(name: "daily", value: "weather_code,temperature_2m_max,temperature_2m_min,apparent_temperature_max,apparent_temperature_min,wind_speed_10m_max,wind_gusts_10m_max,wind_direction_10m_dominant,precipitation_probability_max,uv_index_max,sunrise,sunset"),
            URLQueryItem(name: "timezone", value: timezone),
            URLQueryItem(name: "forecast_days", value: "10"),
            URLQueryItem(name: "temperature_unit", value: "fahrenheit"),
            URLQueryItem(name: "wind_speed_unit", value: "mph")
        ]

        guard let url = components.url else {
            log.error("Invalid URL for fetchWeather")
            throw WeatherServiceError.invalidURL
        }

        log.debug("GET \(url.absoluteString, privacy: .public)")
        let start = Date()

        do {
            let (data, response) = try await session.data(from: url)
            let elapsedMs = Int(Date().timeIntervalSince(start) * 1000)
            let status = (response as? HTTPURLResponse)?.statusCode ?? -1
            log.info("fetchWeather response status=\(status, privacy: .public) bytes=\(data.count, privacy: .public) elapsed=\(elapsedMs, privacy: .public)ms")
            let decoder = JSONDecoder()
            let decoded = try decoder.decode(WeatherResponse.self, from: data)
            log.info("fetchWeather decoded OK for lat=\(latitude, privacy: .public) lon=\(longitude, privacy: .public)")
            return decoded
        } catch let error as DecodingError {
            log.error("Decoding error: \(String(describing: error), privacy: .public)")
            throw WeatherServiceError.decodingError(error)
        } catch {
            log.error("Network error: \(error.localizedDescription, privacy: .public)")
            throw WeatherServiceError.networkError(error)
        }
    }
}
