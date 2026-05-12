import Foundation
import OSLog

final class GeocodingService {
    static let shared = GeocodingService()
    private let baseURL = "https://geocoding-api.open-meteo.com/v1/search"
    private let session: URLSession
    private let log = AppLogger.geocodingAPI

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 10
        self.session = URLSession(configuration: config)
        log.info("GeocodingService initialized (timeout=10s, baseURL=\(self.baseURL, privacy: .public))")
    }

    func searchCities(query: String) async throws -> [GeocodingResult] {
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        log.info("searchCities query='\(trimmed, privacy: .public)'")

        guard !trimmed.isEmpty else {
            log.debug("searchCities aborted: empty query")
            return []
        }

        var components = URLComponents(string: baseURL)!
        components.queryItems = [
            URLQueryItem(name: "name", value: query),
            URLQueryItem(name: "count", value: "10"),
            URLQueryItem(name: "language", value: "en"),
            URLQueryItem(name: "format", value: "json")
        ]

        guard let url = components.url else {
            log.error("Invalid URL for searchCities")
            return []
        }

        log.debug("GET \(url.absoluteString, privacy: .public)")
        let start = Date()

        do {
            let (data, response) = try await session.data(from: url)
            let elapsedMs = Int(Date().timeIntervalSince(start) * 1000)
            let status = (response as? HTTPURLResponse)?.statusCode ?? -1
            log.info("searchCities response status=\(status, privacy: .public) bytes=\(data.count, privacy: .public) elapsed=\(elapsedMs, privacy: .public)ms")
            let decoded = try JSONDecoder().decode(GeocodingResponse.self, from: data)
            let count = decoded.results?.count ?? 0
            log.info("searchCities returned \(count, privacy: .public) result(s) for '\(trimmed, privacy: .public)'")
            return decoded.results ?? []
        } catch {
            log.error("searchCities failed: \(error.localizedDescription, privacy: .public)")
            throw error
        }
    }
}
