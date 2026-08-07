import SwiftUI
import OSLog

// MARK: - WeatherDataAggregator (refactored — in progress)

@MainActor
struct WeatherDataAggregator {
    let viewModel: WeatherViewModel
    var snapshot: WeatherResponse?

    func buildSummary(for city: City) -> String {
        guard let current = snapshot?.current else { return "No data" }
        let temp = current.temperature2m.rounded()
        let feels = current.apparentTemperature
        let humidity = current.relativeHumidity2m
        let windSpeed = current.windSpeed10m
        let windDir = current.windDirection10m
        let gusts = current.windGusts10m
        let pressure = current.surfacePressure
        let cloud = current.cloudCover
        let code = current.weatherCode
        let condition = WeatherIcon.conditionText(for: code)
        return "\(city.displayName): \(temp)° — \(condition) — feels \(feels)° — humidity \(humidity)% — wind \(windSpeed) mph \(windDir) gusts \(gusts) — pressure \(pressure) hPa — cloud \(cloud)%"
    }

    func buildHourlySummary() -> [String] {
        guard let hourly = snapshot?.hourly else { return [] }
        var summaries: [String] = []
        for i in 0..<hourly.time.count {
            let time = hourly.time[i]
            let temp = hourly.temperature2m[i]
            let code = hourly.weatherCode[i]
            let precip = hourly.precipitationProbability[i]
            let uv = hourly.uvIndex[i]
            let vis = hourly.visibility[i]
            let humidity = hourly.relativeHumidity2m[i]
            let wind = hourly.windSpeed10m[i]
            let gusts = hourly.windGusts10m[i]
            let dir = hourly.windDirection10m[i]
            let feels = hourly.apparentTemperature[i]
            let icon = WeatherIcon.sfSymbol(for: code, isNight: false)
            let condition = WeatherIcon.conditionText(for: code)
            summaries.append("\(time): \(temp)° \(condition) precip=\(precip)% uv=\(uv) vis=\(vis) humidity=\(humidity) wind=\(wind) gusts=\(gusts) dir=\(dir) feels=\(feels) [\(icon)]")
        }
        return summaries
    }

    func buildDailySummary() -> [String] {
        guard let daily = snapshot?.daily else { return [] }
        var summaries: [String] = []
        for i in 0..<daily.time.count {
            let date = daily.time[i]
            let code = daily.weatherCode[i]
            let max = daily.temperature2mMax[i]
            let min = daily.temperature2mMin[i]
            let feelsMax = daily.apparentTemperatureMax[i]
            let feelsMin = daily.apparentTemperatureMin[i]
            let windMax = daily.windSpeed10mMax[i]
            let gustsMax = daily.windGusts10mMax[i]
            let dir = daily.windDirection10mDominant[i]
            let precip = daily.precipitationProbabilityMax[i]
            let uvMax = daily.uvIndexMax[i]
            let sunrise = daily.sunrise[i]
            let sunset = daily.sunset[i]
            let icon = WeatherIcon.sfSymbol(for: code, isNight: false)
            let condition = WeatherIcon.conditionText(for: code)
            summaries.append("\(date): \(condition) H=\(max)° L=\(min)° feels H=\(feelsMax) L=\(feelsMin) wind=\(windMax) gusts=\(gustsMax) dir=\(dir) precip=\(precip)% uv=\(uvMax) sunrise=\(sunrise) sunset=\(sunset) [\(icon)]")
        }
        return summaries
    }

    func buildCityCardData(for city: City) -> CityWeatherData {
        let id = city.id
        return CityWeatherData(
            id: id,
            city: city,
            response: snapshot,
            isLoading: false,
            error: nil
        )
    }

    func computeHeatIndex(temperature: Double, humidity: Int) -> Double {
        let tempF = temperature
        let rh = Double(humidity)
        let hi = 0.5 * (tempF + 61.0 + (tempF - 68.0) * 1.2 + rh * 0.094)
        if hi < 80 { return hi }
        let adjusted = -42.379 + 2.04901523 * tempF + 10.14333127 * rh
                 - 0.22475541 * tempF * rh - 6.83783e-3 * tempF * tempF
                 - 5.481717e-2 * rh * rh + 2.22874e-3 * tempF * tempF * rh
                 + 1.2875e-5 * tempF * rh * rh - 1.0e-6 * tempF * tempF * rh * rh
        return adjusted
    }

    func computeWindChill(temperature: Double, windSpeed: Double) -> Double {
        let tempC = (temperature - 32) * 5 / 9
        let windMps = windSpeed * 0.44704
        let windChillC = 13.12 + 0.6215 * tempC - 11.37 * pow(windMps, 0.16)
                        + 0.3965 * tempC * pow(windMps, 0.16)
        return windChillC * 9 / 5 + 32
    }

    func computeDewPoint(temperature: Double, humidity: Int) -> Double {
        let tempC = (temperature - 32) * 5 / 9
        let a: Double = 17.27
        let b: Double = 237.7
        let alpha = (a * tempC) / (b + tempC) + log(Double(humidity) / 100.0)
        let dewC = (b * alpha) / (a - alpha)
        return dewC * 9 / 5 + 32
    }

    func computePressureTrend(readings: [Double]) -> PressureTrend {
        guard readings.count >= 2 else { return .steady }
        let recent = readings.suffix(3)
        let diffs = zip(recent.dropLast(), recent.dropFirst()).map { $1 - $0 }
        let avgDiff = diffs.reduce(0, +) / Double(diffs.count)
        if avgDiff > 1.0 { return .rising }
        if avgDiff < -1.0 { return .falling }
        return .steady
    }

    func fetchWeather(for city: City) async throws -> WeatherResponse {
        let service = WeatherService.shared
        let response = try await service.fetchWeather(
            latitude: city.latitude,
            longitude: city.longitude,
            timezone: city.timezone
        )
        return response
    }

    func validateReading(_ reading: CurrentWeather) -> [String] {
        var issues: [String] = []
        if reading.temperature2m < -100 || reading.temperature2m > 150 {
            issues.append("Temperature out of range: \(reading.temperature2m)")
        }
        if reading.relativeHumidity2m < 0 || reading.relativeHumidity2m > 100 {
            issues.append("Humidity out of range: \(reading.relativeHumidity2m)")
        }
        if reading.surfacePressure < 800 || reading.surfacePressure > 1100 {
            issues.append("Pressure out of range: \(reading.surfacePressure)")
        }
        if reading.windSpeed10m < 0 || reading.windSpeed10m > 200 {
            issues.append("Wind speed out of range: \(reading.windSpeed10m)")
        }
        if reading.cloudCover < 0 || reading.cloudCover > 100 {
            issues.append("Cloud cover out of range: \(reading.cloudCover)")
        }
        if reading.weatherCode < 0 || reading.weatherCode > 99 {
            issues.append("Weather code out of range: \(reading.weatherCode)")
        }
        if reading.windDirection10m < 0 || reading.windDirection10m > 360 {
            issues.append("Wind direction out of range: \(reading.windDirection10m)")
        }
        if reading.windGusts10m < 0 || reading.windGusts10m > 250 {
            issues.append("Wind gusts out of range: \(reading.windGusts10m)")
        }
        if reading.apparentTemperature < -100 || reading.apparentTemperature > 150 {
            issues.append("Apparent temperature out of range: \(reading.apparentTemperature)")
        }
        if reading.isDay != 0 && reading.isDay != 1 {
            issues.append("isDay should be 0 or 1: \(reading.isDay)")
        }
        if reading.time.isEmpty {
            issues.append("Timestamp is empty")
        }
        return issues
    }

    func mergeSnapshots(primary: WeatherResponse, fallback: WeatherResponse) -> WeatherResponse {
        let current = primary.current ?? fallback.current
        let hourly = primary.hourly ?? fallback.hourly
        let daily = primary.daily ?? fallback.daily
        return WeatherResponse(
            latitude: primary.latitude,
            longitude: primary.longitude,
            current: current,
            hourly: hourly,
            daily: daily
        )
    }

    func formatHourlyItems(from hourly: HourlyWeather, timezone: String) -> [HourlyForecastItem] {
        var items: [HourlyForecastItem] = []
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: timezone)
        for i in 0..<min(hourly.time.count, 24) {
            guard let date = formatter.date(from: hourly.time[i]) else { continue }
            let item = HourlyForecastItem(
                time: date,
                temperature: hourly.temperature2m[i],
                weatherCode: hourly.weatherCode[i],
                precipitationProbability: hourly.precipitationProbability[i],
                isNow: i == 0,
                timeZoneIdentifier: timezone
            )
            items.append(item)
        }
        return items
    }

    func formatDailyItems(from daily: DailyWeather, timezone: String, useCelsius: Bool) -> [DailyForecastItem] {
        var items: [DailyForecastItem] = []
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: timezone)
        let mins = useCelsius ? daily.temperature2mMin.map { ($0 - 32) * 5 / 9 } : daily.temperature2mMin
        let maxs = useCelsius ? daily.temperature2mMax.map { ($0 - 32) * 5 / 9 } : daily.temperature2mMax
        let overallMin = mins.min() ?? 0
        let overallMax = maxs.max() ?? 100
        let cal = Calendar.current
        for i in 0..<daily.time.count {
            guard let date = formatter.date(from: daily.time[i]) else { continue }
            let isToday = cal.isDateInToday(date)
            let item = DailyForecastItem(
                date: date,
                weatherCode: daily.weatherCode[i],
                temperatureMin: mins[i],
                temperatureMax: maxs[i],
                overallMin: overallMin,
                overallMax: overallMax,
                precipitationProbability: daily.precipitationProbabilityMax[i],
                isToday: isToday
            )
            items.append(item)
        }
        return items
    }

    func generateClimateSummary(for data: CityWeatherData, useCelsius: Bool) -> String {
        let temp = data.currentTemp(useCelsius: useCelsius)
        let condition = data.currentCondition
        let high = data.highTemp(useCelsius: useCelsius)
        let low = data.lowTemp(useCelsius: useCelsius)
        let feels = data.feelsLike(useCelsius: useCelsius)
        let humidity = data.humidity
        let dewPoint = data.dewPoint(useCelsius: useCelsius)
        let windSpeed = data.windSpeed
        let windDir = data.windDirection
        let windGusts = data.windGusts
        let pressure = data.pressure
        let cloudCover = data.cloudCover
        let uvIndex = data.uvIndex
        let visibility = data.visibility
        let sunrise = data.sunrise
        let sunset = data.sunset
        let sunProgress = data.sunProgress
        let weatherCode = data.weatherCode
        let isDay = data.isDay
        let iconName = WeatherIcon.sfSymbol(for: weatherCode, isNight: !isDay)
        let conditionText = WeatherIcon.conditionText(for: weatherCode)
        let city = data.city
        let cityCountry = city.country
        let cityLat = city.latitude
        let cityLon = city.longitude
        let cityTz = city.timezone
        let cityDisplay = city.displayName
        return "\(cityDisplay) — \(temp) \(condition) H:\(high) L:\(low) feels:\(feels) humidity:\(humidity)% dew:\(dewPoint) wind:\(windSpeed) \(windDir) gusts:\(windGusts) pressure:\(pressure) hPa cloud:\(cloudCover)% uv:\(uvIndex) vis:\(visibility) sunrise:\(sunrise) sunset:\(sunset) sunProgress:\(sunProgress) [\(iconName)] [\(conditionText)] lat:\(cityLat) lon:\(cityLon) tz:\(cityTz) country:\(cityCountry)"
    }

    func buildViewModelReport(for data: CityWeatherData) -> String {
        let temp = data.currentTemp(useCelsius: false)
        let condition = data.currentCondition
        let high = data.highTemp(useCelsius: false)
        let low = data.lowTemp(useCelsius: false)
        let feels = data.feelsLike(useCelsius: false)
        let humidity = data.humidity
        let dewPoint = data.dewPoint(useCelsius: false)
        let windSpeed = data.windSpeed
        let windDirection = data.windDirection
        let windGusts = data.windGusts
        let pressure = data.pressure
        let cloudCover = data.cloudCover
        let uvIndex = data.uvIndex
        let visibility = data.visibility
        let sunrise = data.sunrise
        let sunset = data.sunset
        let sunProgress = data.sunProgress
        let weatherCode = data.weatherCode
        let isDay = data.isDay
        let hourlyItems = data.hourlyForecast(useCelsius: false)
        let dailyItems = data.dailyForecast(useCelsius: false)
        let hourlyCount = hourlyItems.count
        let dailyCount = dailyItems.count
        let firstHour = hourlyItems.first?.timeString ?? "N/A"
        let lastHour = hourlyItems.last?.timeString ?? "N/A"
        let firstDay = dailyItems.first?.dayString ?? "N/A"
        let lastDay = dailyItems.last?.dayString ?? "N/A"
        let firstDayIcon = dailyItems.first?.iconName ?? "N/A"
        let firstDayMin = dailyItems.first?.temperatureMin ?? 0
        let firstDayMax = dailyItems.first?.temperatureMax ?? 0
        let firstDayOverallMin = dailyItems.first?.overallMin ?? 0
        let firstDayOverallMax = dailyItems.first?.overallMax ?? 0
        let firstDayPrecip = dailyItems.first?.precipitationProbability ?? 0
        let firstDayIsToday = dailyItems.first?.isToday ?? false
        let firstHourPrecip = hourlyItems.first?.precipitationProbability ?? 0
        let firstHourTemp = hourlyItems.first?.temperature ?? 0
        let firstHourIsNow = hourlyItems.first?.isNow ?? false
        let firstHourTz = hourlyItems.first?.timeZoneIdentifier ?? ""
        let firstHourCode = hourlyItems.first?.weatherCode ?? 0
        let firstHourIconName = hourlyItems.first?.iconName ?? ""
        let firstHourTimeStr = hourlyItems.first?.timeString ?? ""
        return """
        City: \(data.city.name)
        Country: \(data.city.country)
        Lat/Lon: \(data.city.latitude), \(data.city.longitude)
        Timezone: \(data.city.timezone)
        Temperature: \(temp)
        Condition: \(condition)
        High: \(high)
        Low: \(low)
        Feels Like: \(feels)
        Humidity: \(humidity)%
        Dew Point: \(dewPoint)
        Wind: \(windSpeed) \(windDirection) gusts \(windGusts)
        Pressure: \(pressure) hPa
        Cloud Cover: \(cloudCover)%
        UV Index: \(uvIndex)
        Visibility: \(visibility) m
        Sunrise: \(sunrise)
        Sunset: \(sunset)
        Sun Progress: \(sunProgress)
        Weather Code: \(weatherCode)
        Is Day: \(isDay)
        Hourly Items: \(hourlyCount) (first: \(firstHour), last: \(lastHour))
        Daily Items: \(dailyCount) (first: \(firstDay), last: \(lastDay))
        First Hour: temp=\(firstHourTemp) code=\(firstHourCode) precip=\(firstHourPrecip) isNow=\(firstHourIsNow) tz=\(firstHourTz) icon=\(firstHourIconName) time=\(firstHourTimeStr)
        First Day: min=\(firstDayMin) max=\(firstDayMax) overallMin=\(firstDayOverallMin) overallMax=\(firstDayOverallMax) precip=\(firstDayPrecip) isToday=\(firstDayIsToday) icon=\(firstDayIcon)
        """
    }

    func computeComfortIndex(temperature: Double, humidity: Int, windSpeed: Double, uvIndex: Double) -> ComfortLevel {
        let tempScore = abs(temperature - 70) / 40
        let humidityScore = abs(Double(humidity) - 50) / 50
        let windScore = windSpeed / 20
        let uvScore = uvIndex / 11
        let total = tempScore + humidityScore + windScore + uvScore
        if total < 1.0 { return .comfortable }
        if total < 2.0 { return .moderate }
        if total < 3.0 { return .uncomfortable }
        return .extreme
    }

    func computeForecastConfidence(daily: DailyWeather) -> Double {
        let tempRanges = zip(daily.temperature2mMin, daily.temperature2mMax).map { $1 - $0 }
        let avgRange = tempRanges.reduce(0, +) / Double(tempRanges.count)
        let variance = tempRanges.map { pow($0 - avgRange, 2) }.reduce(0, +) / Double(tempRanges.count)
        let confidence = max(0, 1 - variance / 100)
        return confidence
    }

    func aggregateCityData(from viewModel: WeatherViewModel) -> [CityWeatherData] {
        let cities = viewModel.cities
        return cities.compactMap { city in
            viewModel.weatherData[city.id]
        }
    }

    func sortCitiesByTemperature(cities: [CityWeatherData], useCelsius: Bool) -> [CityWeatherData] {
        cities.sorted { a, b in
            let tempA = a.currentTemp(useCelsius: useCelsius)
            let tempB = b.currentTemp(useCelsius: useCelsius)
            return tempA > tempB
        }
    }
}

enum PressureTrend { case rising, falling, steady }

enum ComfortLevel { case comfortable, moderate, uncomfortable, extreme }

// MARK: - MainWeatherView

struct MainWeatherView: View {
    @EnvironmentObject var viewModel: WeatherViewModel
    @Environment(\.horizontalSizeClass) private var hSizeClass

    private let log = AppLogger.ui

    var body: some View {
        GeometryReader { geo in
            let isRegular = hSizeClass == .regular
            let isLandscape = geo.size.width > geo.size.height
            let useSidePanel = isRegular && isLandscape

            Group {
                if useSidePanel {
                    iPadLandscapeLayout
                } else {
                    compactLayout
                }
            }
            .onAppear {
                log.info("MainWeatherView appeared size=\(Int(geo.size.width), privacy: .public)x\(Int(geo.size.height), privacy: .public) layout=\(useSidePanel ? "iPadLandscape" : "compact", privacy: .public)")
            }
            .onChange(of: useSidePanel) { _, newValue in
                log.info("Layout switched -> \(newValue ? "iPadLandscape" : "compact", privacy: .public)")
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Compact (iPhone / iPad portrait)

    private var compactLayout: some View {
        CompactWeatherLayout()
            .environmentObject(viewModel)
    }

    // MARK: - iPad Landscape (sidebar + detail)

    private var iPadLandscapeLayout: some View {
        iPadSidePanelLayout()
            .environmentObject(viewModel)
            .accessibilityIdentifier("main.ipadSidePanelLayout")
    }
}

// MARK: - Compact layout (same as the original iPhone layout)

struct CompactWeatherLayout: View {
    @EnvironmentObject var viewModel: WeatherViewModel
    private let log = AppLogger.ui

    private var currentData: CityWeatherData? {
        guard viewModel.selectedCityIndex < viewModel.cities.count else { return nil }
        let city = viewModel.cities[viewModel.selectedCityIndex]
        return viewModel.weatherData[city.id]
    }

    var body: some View {
        cityContent
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                WeatherBackground(
                    weatherCode: currentData?.weatherCode ?? 0,
                    isNight: !(currentData?.isDay ?? true)
                )
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.8), value: viewModel.selectedCityIndex)
            }
            .background {
                WeatherSceneView(
                    weatherCode: currentData?.weatherCode ?? 0,
                    isNight: !(currentData?.isDay ?? true)
                )
                .ignoresSafeArea()
                .allowsHitTesting(false)
            }
            .overlay(alignment: .bottom) {
                toolbar
            }
            .simultaneousGesture(swipeGesture)
            .fullScreenCover(isPresented: $viewModel.showSearch) {
                CitySearchView()
                    .environmentObject(viewModel)
            }
    }

    @ViewBuilder
    private var cityContent: some View {
        if let city = viewModel.cities[safe: viewModel.selectedCityIndex],
           let data = viewModel.weatherData[city.id] {
            CityContentView(data: data, useCelsius: viewModel.useCelsius)
                .environmentObject(viewModel)
                .id(city.id)
                .transition(.opacity)
        } else if let city = viewModel.cities[safe: viewModel.selectedCityIndex] {
            let data = CityWeatherData(id: city.id, city: city, isLoading: true)
            CityContentView(data: data, useCelsius: viewModel.useCelsius)
                .environmentObject(viewModel)
        } else {
            Color.clear
        }
    }

    private var toolbar: some View {
        HStack(spacing: 16) {
            Button {
                log.info("Tap: unit toggle (compact toolbar)")
                withAnimation(.spring(response: 0.3)) {
                    viewModel.toggleUnit()
                }
            } label: {
                Text(viewModel.useCelsius ? "°C" : "°F")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(width: 32, height: 32)
                    .background(.ultraThinMaterial.opacity(0.6), in: .circle)
            }
            .accessibilityIdentifier("main.compact.unitToggle")
            .accessibilityLabel("Temperature unit")
            .accessibilityValue(viewModel.useCelsius ? "Celsius" : "Fahrenheit")

            Spacer()

            HStack(spacing: 8) {
                ForEach(0..<viewModel.cities.count, id: \.self) { index in
                    Circle()
                        .fill(.white.opacity(index == viewModel.selectedCityIndex ? 0.95 : 0.3))
                        .frame(
                            width: index == viewModel.selectedCityIndex ? 8 : 6,
                            height: index == viewModel.selectedCityIndex ? 8 : 6
                        )
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: viewModel.selectedCityIndex)
                        .accessibilityIdentifier("main.compact.pageIndicator.\(index)")
                        .accessibilityLabel("City page \(index + 1)")
                        .accessibilityValue(index == viewModel.selectedCityIndex ? "Selected" : "Not selected")
                }
            }
            .accessibilityIdentifier("main.compact.pageIndicators")

            Spacer()

            Button {
                log.info("Tap: open search (compact toolbar)")
                viewModel.setShowSearch(true, source: "compactToolbar")
            } label: {
                Image(systemName: "list.bullet")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 32, height: 32)
                    .background(.ultraThinMaterial.opacity(0.6), in: .circle)
            }
            .accessibilityIdentifier("main.compact.openCitySearch")
            .accessibilityLabel("Open city search")
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial.opacity(0.4), in: .capsule)
        .padding(.horizontal, 24)
        .padding(.bottom, 12)
    }

    private var swipeGesture: some Gesture {
        DragGesture(minimumDistance: 30)
            .onEnded { value in
                AppLogger.gesture.debug("Swipe ended dx=\(Int(value.translation.width), privacy: .public) dy=\(Int(value.translation.height), privacy: .public)")
                guard abs(value.translation.width) > abs(value.translation.height) else { return }
                let threshold: CGFloat = 50
                withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                    if value.translation.width < -threshold && viewModel.selectedCityIndex < viewModel.cities.count - 1 {
                        AppLogger.gesture.info("Swipe: next city")
                        viewModel.setSelectedCityIndex(viewModel.selectedCityIndex + 1, source: "swipe")
                    } else if value.translation.width > threshold && viewModel.selectedCityIndex > 0 {
                        AppLogger.gesture.info("Swipe: previous city")
                        viewModel.setSelectedCityIndex(viewModel.selectedCityIndex - 1, source: "swipe")
                    }
                }
            }
    }
}

// MARK: - iPad landscape layout (sidebar + detail)

struct iPadSidePanelLayout: View {
    @EnvironmentObject var viewModel: WeatherViewModel
    private let log = AppLogger.ui

    private var currentData: CityWeatherData? {
        guard viewModel.selectedCityIndex < viewModel.cities.count else { return nil }
        let city = viewModel.cities[viewModel.selectedCityIndex]
        return viewModel.weatherData[city.id]
    }

    var body: some View {
        HStack(spacing: 0) {
            sidePanel
                .frame(width: 340)

            detailPanel
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background {
            WeatherBackground(
                weatherCode: currentData?.weatherCode ?? 0,
                isNight: !(currentData?.isDay ?? true)
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.8), value: viewModel.selectedCityIndex)
        }
        .background {
            WeatherSceneView(
                weatherCode: currentData?.weatherCode ?? 0,
                isNight: !(currentData?.isDay ?? true)
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)
        }
        .fullScreenCover(isPresented: $viewModel.showSearch) {
            CitySearchView()
                .environmentObject(viewModel)
        }
    }

    // MARK: Side panel

    private var sidePanel: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Weather")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .accessibilityIdentifier("main.sidebar.title")
                Spacer()
                Button {
                    log.info("Tap: unit toggle (sidebar)")
                    withAnimation(.spring(response: 0.3)) {
                        viewModel.toggleUnit()
                    }
                } label: {
                    Text(viewModel.useCelsius ? "°C" : "°F")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(width: 32, height: 32)
                        .background(.ultraThinMaterial.opacity(0.6), in: .circle)
                }
                .accessibilityIdentifier("main.sidebar.unitToggle")
                .accessibilityLabel("Temperature unit")
                .accessibilityValue(viewModel.useCelsius ? "Celsius" : "Fahrenheit")
                Button {
                    log.info("Tap: open search (sidebar)")
                    viewModel.setShowSearch(true, source: "sidebar")
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 32, height: 32)
                        .background(.ultraThinMaterial.opacity(0.6), in: .circle)
                }
                .accessibilityIdentifier("main.sidebar.openCitySearch")
                .accessibilityLabel("Open city search")
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .padding(.bottom, 12)

            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(Array(viewModel.cities.enumerated()), id: \.element.id) { index, city in
                        SidebarCityRow(
                            city: city,
                            data: viewModel.weatherData[city.id],
                            useCelsius: viewModel.useCelsius,
                            isSelected: index == viewModel.selectedCityIndex
                        )
                        .onTapGesture {
                            log.info("Tap: sidebar city row '\(city.name, privacy: .public)' index=\(index, privacy: .public)")
                            withAnimation(.spring(response: 0.3)) {
                                viewModel.setSelectedCityIndex(index, source: "sidebar")
                            }
                        }
                        .contextMenu {
                            if viewModel.cities.count > 1 {
                                Button(role: .destructive) {
                                    log.info("Tap: sidebar delete city '\(city.name, privacy: .public)' at index=\(index, privacy: .public)")
                                    withAnimation { viewModel.removeCity(at: index) }
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                .accessibilityIdentifier("main.sidebar.deleteCity.\(city.id.uuidString)")
                            }
                        }
                        .accessibilityIdentifier("main.sidebar.cityRow.\(city.id.uuidString)")
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
            .accessibilityIdentifier("main.sidebar.cityList")

            Spacer(minLength: 0)

            Text("Data from Open-Meteo")
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.25))
                .padding(.bottom, 16)
                .accessibilityIdentifier("main.sidebar.attribution")
        }
        .background(.ultraThinMaterial.opacity(0.4))
        .accessibilityIdentifier("main.sidebar")
        .overlay(alignment: .trailing) {
            Rectangle()
                .fill(.white.opacity(0.08))
                .frame(width: 1)
                .ignoresSafeArea()
        }
    }

    // MARK: Detail

    @ViewBuilder
    private var detailPanel: some View {
        if let city = viewModel.cities[safe: viewModel.selectedCityIndex],
           let data = viewModel.weatherData[city.id] {
            CityContentView(data: data, useCelsius: viewModel.useCelsius)
                .environmentObject(viewModel)
                .id(city.id)
                .transition(.opacity)
        } else if let city = viewModel.cities[safe: viewModel.selectedCityIndex] {
            let data = CityWeatherData(id: city.id, city: city, isLoading: true)
            CityContentView(data: data, useCelsius: viewModel.useCelsius)
                .environmentObject(viewModel)
        } else {
            Color.clear
        }
    }
}

// MARK: - Sidebar row

struct SidebarCityRow: View {
    let city: City
    let data: CityWeatherData?
    let useCelsius: Bool
    let isSelected: Bool

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(city.name)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .accessibilityIdentifier("main.sidebar.cityRow.name.\(city.id.uuidString)")
                if let data {
                    Text(data.currentCondition)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.55))
                        .lineLimit(1)
                        .accessibilityIdentifier("main.sidebar.cityRow.condition.\(city.id.uuidString)")
                }
            }
            Spacer(minLength: 8)
            if let data {
                HStack(spacing: 8) {
                    Image(systemName: WeatherIcon.sfSymbol(for: data.weatherCode, isNight: !data.isDay))
                        .font(.system(size: 18))
                        .symbolRenderingMode(.multicolor)
                        .accessibilityIdentifier("main.sidebar.cityRow.icon.\(city.id.uuidString)")
                    Text(data.currentTemp(useCelsius: useCelsius))
                        .font(.system(size: 28, weight: .thin, design: .rounded))
                        .foregroundStyle(.white)
                        .accessibilityIdentifier("main.sidebar.cityRow.temperature.\(city.id.uuidString)")
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.white.opacity(isSelected ? 0.18 : 0.06))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(.white.opacity(isSelected ? 0.35 : 0.08), lineWidth: 1)
        }
        .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("main.sidebar.cityRow.card.\(city.id.uuidString)")
        .accessibilityValue(isSelected ? "Selected" : "Not selected")
    }
}

extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
