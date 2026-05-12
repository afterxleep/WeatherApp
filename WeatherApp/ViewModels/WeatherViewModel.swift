import Foundation
import OSLog
import SwiftUI

struct CityWeatherData: Identifiable {
    let id: UUID
    let city: City
    var response: WeatherResponse?
    var isLoading: Bool = false
    var error: String?

    // MARK: - Current Weather

    func currentTemp(useCelsius: Bool) -> String {
        guard let temp = response?.current?.temperature2m else { return "--" }
        let value = useCelsius ? (temp - 32) * 5 / 9 : temp
        return "\(Int(value.rounded()))°"
    }

    var currentCondition: String {
        guard let code = response?.current?.weatherCode else { return "" }
        return WeatherIcon.conditionText(for: code)
    }

    func highTemp(useCelsius: Bool) -> String {
        guard let temp = response?.daily?.temperature2mMax.first else { return "--" }
        let value = useCelsius ? (temp - 32) * 5 / 9 : temp
        return "H:\(Int(value.rounded()))°"
    }

    func lowTemp(useCelsius: Bool) -> String {
        guard let temp = response?.daily?.temperature2mMin.first else { return "--" }
        let value = useCelsius ? (temp - 32) * 5 / 9 : temp
        return "L:\(Int(value.rounded()))°"
    }

    func feelsLike(useCelsius: Bool) -> String {
        guard let temp = response?.current?.apparentTemperature else { return "--°" }
        let value = useCelsius ? (temp - 32) * 5 / 9 : temp
        return "\(Int(value.rounded()))°"
    }

    var humidity: Int {
        response?.current?.relativeHumidity2m ?? 0
    }

    func dewPoint(useCelsius: Bool) -> String {
        guard let temp = response?.current?.temperature2m,
              let rh = response?.current?.relativeHumidity2m else { return "--°" }
        let tempC = (temp - 32) * 5 / 9
        let a: Double = 17.27
        let b: Double = 237.7
        let alpha = (a * tempC) / (b + tempC) + log(Double(rh) / 100.0)
        let dewPointC = (b * alpha) / (a - alpha)
        let value = useCelsius ? dewPointC : dewPointC * 9 / 5 + 32
        return "\(Int(value.rounded()))°"
    }

    var windSpeed: String {
        guard let speed = response?.current?.windSpeed10m else { return "--" }
        return "\(Int(speed.rounded())) mph"
    }

    var windDirection: String {
        guard let dir = response?.current?.windDirection10m else { return "--" }
        return WindDirection.from(degrees: dir)
    }

    var windGusts: String {
        guard let gusts = response?.current?.windGusts10m else { return "--" }
        return "\(Int(gusts.rounded())) mph"
    }

    var isDay: Bool {
        response?.current?.isDay == 1
    }

    var weatherCode: Int {
        response?.current?.weatherCode ?? 0
    }

    // MARK: - Extra Features

    var uvIndex: Double {
        guard let hourly = response?.hourly else { return 0 }
        let now = Date()
        var calendar = Calendar.current
        if let tz = TimeZone(identifier: city.timezone) {
            calendar.timeZone = tz
        }
        for i in 0..<hourly.time.count {
            guard let date = parseOpenMeteoDate(hourly.time[i]) else { continue }
            if calendar.isDate(date, equalTo: now, toGranularity: .hour) {
                return hourly.uvIndex[i]
            }
        }
        return response?.daily?.uvIndexMax.first ?? 0
    }

    var visibility: Double {
        guard let hourly = response?.hourly else { return 0 }
        let now = Date()
        var calendar = Calendar.current
        if let tz = TimeZone(identifier: city.timezone) {
            calendar.timeZone = tz
        }
        for i in 0..<hourly.time.count {
            guard let date = parseOpenMeteoDate(hourly.time[i]) else { continue }
            if calendar.isDate(date, equalTo: now, toGranularity: .hour) {
                return hourly.visibility[i]
            }
        }
        return 0
    }

    var pressure: Double {
        response?.current?.surfacePressure ?? 0
    }

    var cloudCover: Int {
        response?.current?.cloudCover ?? 0
    }

    var sunrise: String {
        guard let time = response?.daily?.sunrise.first,
              let date = parseOpenMeteoDate(time) else { return "--:--" }
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        formatter.timeZone = TimeZone(identifier: city.timezone) ?? .current
        return formatter.string(from: date)
    }

    var sunset: String {
        guard let time = response?.daily?.sunset.first,
              let date = parseOpenMeteoDate(time) else { return "--:--" }
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        formatter.timeZone = TimeZone(identifier: city.timezone) ?? .current
        return formatter.string(from: date)
    }

    var sunProgress: Double {
        guard let sunriseStr = response?.daily?.sunrise.first,
              let sunsetStr = response?.daily?.sunset.first,
              let sunriseDate = parseOpenMeteoDate(sunriseStr),
              let sunsetDate = parseOpenMeteoDate(sunsetStr) else { return 0.5 }
        let now = Date()
        let total = sunsetDate.timeIntervalSince(sunriseDate)
        let elapsed = now.timeIntervalSince(sunriseDate)
        return min(max(elapsed / total, 0), 1)
    }

    // MARK: - Forecasts

    func hourlyForecast(useCelsius: Bool) -> [HourlyForecastItem] {
        guard let hourly = response?.hourly else { return [] }
        let now = Date()
        var calendar = Calendar.current
        if let tz = TimeZone(identifier: city.timezone) {
            calendar.timeZone = tz
        }

        var items: [HourlyForecastItem] = []
        for i in 0..<min(hourly.time.count, 48) {
            let timeStr = hourly.time[i]
            guard let date = parseOpenMeteoDate(timeStr) else { continue }
            if date < calendar.date(byAdding: .hour, value: -1, to: now)! { continue }
            if items.count >= 25 { break }

            let isFirstItem = items.isEmpty
            var temp = isFirstItem
                ? (response?.current?.temperature2m ?? hourly.temperature2m[i])
                : hourly.temperature2m[i]
            if useCelsius { temp = (temp - 32) * 5 / 9 }

            items.append(HourlyForecastItem(
                time: date,
                temperature: temp,
                weatherCode: isFirstItem
                    ? (response?.current?.weatherCode ?? hourly.weatherCode[i])
                    : hourly.weatherCode[i],
                precipitationProbability: hourly.precipitationProbability[i],
                isNow: isFirstItem,
                timeZoneIdentifier: city.timezone
            ))
        }
        return items
    }

    func dailyForecast(useCelsius: Bool) -> [DailyForecastItem] {
        guard let daily = response?.daily else { return [] }
        var mins = daily.temperature2mMin
        var maxs = daily.temperature2mMax
        if useCelsius {
            mins = mins.map { ($0 - 32) * 5 / 9 }
            maxs = maxs.map { ($0 - 32) * 5 / 9 }
        }
        let overallMin = mins.min() ?? 0
        let overallMax = maxs.max() ?? 100
        var calendar = Calendar.current
        if let tz = TimeZone(identifier: city.timezone) {
            calendar.timeZone = tz
        }

        var items: [DailyForecastItem] = []
        for i in 0..<daily.time.count {
            guard let date = parseOpenMeteoDate(daily.time[i]) else { continue }
            items.append(DailyForecastItem(
                date: date,
                weatherCode: daily.weatherCode[i],
                temperatureMin: mins[i],
                temperatureMax: maxs[i],
                overallMin: overallMin,
                overallMax: overallMax,
                precipitationProbability: daily.precipitationProbabilityMax[i],
                isToday: calendar.isDateInToday(date)
            ))
        }
        return items
    }

    private func parseOpenMeteoDate(_ string: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: city.timezone) ?? .current
        if let date = formatter.date(from: string) { return date }
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: string)
    }
}

enum WindDirection {
    static func from(degrees: Double) -> String {
        let directions = ["N", "NNE", "NE", "ENE", "E", "ESE", "SE", "SSE",
                          "S", "SSW", "SW", "WSW", "W", "WNW", "NW", "NNW"]
        let index = Int((degrees + 11.25) / 22.5) % 16
        return directions[index]
    }
}

@MainActor
final class WeatherViewModel: ObservableObject {
    @Published var cities: [City] = []
    @Published var weatherData: [UUID: CityWeatherData] = [:]
    @Published var selectedCityIndex: Int = 0
    @Published var showSearch: Bool = false
    @Published var useCelsius: Bool = false

    private let weatherService = WeatherService.shared
    private let storageKey = "savedCities"
    private let unitKey = "useCelsius"
    private let log = AppLogger.viewModel

    init() {
        log.info("WeatherViewModel init")
        useCelsius = UserDefaults.standard.bool(forKey: unitKey)
        log.debug("Loaded unit preference useCelsius=\(self.useCelsius, privacy: .public)")
        loadCities()
        if cities.isEmpty {
            log.info("No saved cities found; seeding defaults (\(City.defaultCities.count, privacy: .public))")
            cities = City.defaultCities
            saveCities()
        }
        log.info("Cities ready count=\(self.cities.count, privacy: .public)")
        Task { await fetchAllWeather() }
    }

    func setSelectedCityIndex(_ index: Int, source: String = "unknown") {
        guard index != selectedCityIndex else { return }
        log.info("selectedCityIndex \(self.selectedCityIndex, privacy: .public) -> \(index, privacy: .public) (source=\(source, privacy: .public))")
        selectedCityIndex = index
    }

    func setShowSearch(_ show: Bool, source: String = "unknown") {
        guard show != showSearch else { return }
        log.info("showSearch -> \(show, privacy: .public) (source=\(source, privacy: .public))")
        showSearch = show
    }

    func toggleUnit() {
        useCelsius.toggle()
        UserDefaults.standard.set(useCelsius, forKey: unitKey)
        log.info("Unit toggled -> \(self.useCelsius ? "°C" : "°F", privacy: .public)")
    }

    func fetchAllWeather() async {
        log.info("fetchAllWeather starting for \(self.cities.count, privacy: .public) cities")
        let start = Date()
        for city in cities {
            await fetchWeather(for: city)
        }
        let elapsedMs = Int(Date().timeIntervalSince(start) * 1000)
        log.info("fetchAllWeather complete elapsed=\(elapsedMs, privacy: .public)ms")
    }

    func fetchWeather(for city: City) async {
        log.info("fetchWeather for \(city.name, privacy: .public) (\(city.country, privacy: .public))")
        weatherData[city.id] = CityWeatherData(id: city.id, city: city, isLoading: true)
        do {
            let response = try await weatherService.fetchWeather(
                latitude: city.latitude,
                longitude: city.longitude,
                timezone: city.timezone
            )
            weatherData[city.id] = CityWeatherData(id: city.id, city: city, response: response)
            log.info("fetchWeather OK for \(city.name, privacy: .public)")
        } catch {
            weatherData[city.id] = CityWeatherData(id: city.id, city: city, error: error.localizedDescription)
            log.error("fetchWeather FAILED for \(city.name, privacy: .public): \(error.localizedDescription, privacy: .public)")
        }
    }

    /// Adds a city to the list and selects it. Returns `true` if the city was
    /// newly added, `false` if it already existed (in which case we navigate
    /// to the existing entry instead).
    @discardableResult
    func addCity(_ city: City) -> Bool {
        log.info("addCity requested \(city.name, privacy: .public), \(city.country, privacy: .public)")
        if let existingIndex = cities.firstIndex(where: { $0.name == city.name && $0.country == city.country }) {
            log.info("addCity duplicate; navigating to existing index=\(existingIndex, privacy: .public)")
            selectedCityIndex = existingIndex
            return false
        }
        cities.append(city)
        saveCities()
        selectedCityIndex = cities.count - 1
        log.info("addCity appended; selectedIndex=\(self.selectedCityIndex, privacy: .public) totalCities=\(self.cities.count, privacy: .public)")
        Task { await fetchWeather(for: city) }
        return true
    }

    func removeCity(at index: Int) {
        guard index < cities.count else {
            log.error("removeCity: index \(index, privacy: .public) out of bounds (count=\(self.cities.count, privacy: .public))")
            return
        }
        let city = cities[index]
        log.info("removeCity \(city.name, privacy: .public) at index=\(index, privacy: .public)")
        weatherData.removeValue(forKey: city.id)
        cities.remove(at: index)
        saveCities()
        if selectedCityIndex > index {
            selectedCityIndex -= 1
        } else if selectedCityIndex >= cities.count {
            selectedCityIndex = max(0, cities.count - 1)
        }
        log.debug("removeCity done; selectedIndex=\(self.selectedCityIndex, privacy: .public) totalCities=\(self.cities.count, privacy: .public)")
    }

    private func saveCities() {
        let storage = AppLogger.storage
        if let data = try? JSONEncoder().encode(cities) {
            UserDefaults.standard.set(data, forKey: storageKey)
            storage.debug("saveCities wrote \(data.count, privacy: .public) bytes for \(self.cities.count, privacy: .public) cities")
        } else {
            storage.error("saveCities failed to encode \(self.cities.count, privacy: .public) cities")
        }
    }

    private func loadCities() {
        let storage = AppLogger.storage
        guard let data = UserDefaults.standard.data(forKey: storageKey) else {
            storage.debug("loadCities: no saved data")
            return
        }
        guard let saved = try? JSONDecoder().decode([City].self, from: data) else {
            storage.error("loadCities failed to decode \(data.count, privacy: .public) bytes")
            return
        }
        cities = saved
        storage.info("loadCities loaded \(saved.count, privacy: .public) cities from UserDefaults")
    }
}
