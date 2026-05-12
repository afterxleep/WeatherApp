import Foundation
import OSLog

@MainActor
final class CitySearchViewModel: ObservableObject {
    @Published var searchText: String = ""
    @Published var results: [GeocodingResult] = []
    @Published var isSearching: Bool = false

    private let geocodingService = GeocodingService.shared
    private var searchTask: Task<Void, Never>?
    private let log = AppLogger.search

    init() {
        log.info("CitySearchViewModel init")
    }

    func search() {
        searchTask?.cancel()
        let query = searchText.trimmingCharacters(in: .whitespaces)
        log.debug("search() invoked query='\(query, privacy: .public)'")

        guard query.count >= 2 else {
            log.debug("search() skipped: query length < 2")
            results = []
            isSearching = false
            return
        }

        isSearching = true
        log.info("search() debouncing for '\(query, privacy: .public)'")
        searchTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 300_000_000) // debounce 300ms
            guard let self else { return }
            guard !Task.isCancelled else {
                self.log.debug("search() cancelled during debounce '\(query, privacy: .public)'")
                self.isSearching = false
                return
            }
            do {
                let searchResults = try await self.geocodingService.searchCities(query: query)
                if !Task.isCancelled {
                    self.results = searchResults
                    self.log.info("search() applied \(searchResults.count, privacy: .public) results for '\(query, privacy: .public)'")
                } else {
                    self.log.debug("search() cancelled before applying results")
                }
            } catch {
                if !Task.isCancelled {
                    self.results = []
                    self.log.error("search() error for '\(query, privacy: .public)': \(error.localizedDescription, privacy: .public)")
                }
            }
            self.isSearching = false
        }
    }

    func clear() {
        log.info("search cleared")
        searchText = ""
        results = []
        isSearching = false
        searchTask?.cancel()
    }
}
