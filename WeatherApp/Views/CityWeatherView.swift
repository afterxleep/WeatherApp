import SwiftUI
import OSLog

/// Content-only view for a single city (no background — background is shared in MainWeatherView)
struct CityContentView: View {
    let data: CityWeatherData
    let useCelsius: Bool
    @EnvironmentObject var viewModel: WeatherViewModel

    private let log = AppLogger.ui

    var body: some View {
        if data.isLoading {
            VStack(spacing: 16) {
                ProgressView()
                    .tint(.white)
                    .scaleEffect(1.5)
                    .accessibilityIdentifier("weather.loading.indicator.\(data.city.id.uuidString)")
                Text("Loading weather...")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.6))
                    .accessibilityIdentifier("weather.loading.text.\(data.city.id.uuidString)")
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .accessibilityIdentifier("weather.loadingState.\(data.city.id.uuidString)")
        } else if data.error != nil {
            VStack(spacing: 20) {
                Image(systemName: "cloud.bolt")
                    .font(.system(size: 56, weight: .light))
                    .foregroundStyle(.white.opacity(0.5))
                    .symbolEffect(.pulse)
                    .accessibilityIdentifier("weather.error.icon.\(data.city.id.uuidString)")
                Text("Unable to load weather")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.8))
                    .accessibilityIdentifier("weather.error.title.\(data.city.id.uuidString)")
                Button {
                    log.info("Tap: retry fetch for \(data.city.name, privacy: .public)")
                    Task { await viewModel.fetchWeather(for: data.city) }
                } label: {
                    Text("Try Again")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 10)
                        .glassEffect(.regular.interactive(), in: .capsule)
                }
                .accessibilityIdentifier("weather.error.retryButton.\(data.city.id.uuidString)")
            }
            .padding(32)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .accessibilityIdentifier("weather.errorState.\(data.city.id.uuidString)")
        } else {
            contentView
        }
    }

    private var contentView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                CurrentTemperatureView(
                    cityName: data.city.name,
                    temperature: data.currentTemp(useCelsius: useCelsius),
                    condition: data.currentCondition,
                    high: data.highTemp(useCelsius: useCelsius),
                    low: data.lowTemp(useCelsius: useCelsius),
                    weatherCode: data.weatherCode,
                    isNight: !data.isDay,
                    useCelsius: useCelsius
                )
                .padding(.top, 40)
                .padding(.bottom, 16)

                VStack(spacing: 12) {
                    HourlyForecastView(items: data.hourlyForecast(useCelsius: useCelsius))

                    DailyForecastView(items: data.dailyForecast(useCelsius: useCelsius))

                    PrecipitationView(items: data.hourlyForecast(useCelsius: useCelsius))

                    WindView(
                        speed: data.windSpeed,
                        direction: data.windDirection,
                        gusts: data.windGusts
                    )

                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 12),
                        GridItem(.flexible(), spacing: 12)
                    ], spacing: 12) {
                        UVIndexView(uvIndex: data.uvIndex)
                            .frame(minHeight: 190)

                        SunriseSunsetView(
                            sunrise: data.sunrise,
                            sunset: data.sunset,
                            sunProgress: data.sunProgress,
                            isDay: data.isDay
                        )
                        .frame(minHeight: 190)

                        TemperatureRangeView(
                            feelsLike: data.feelsLike(useCelsius: useCelsius),
                            currentTemp: data.currentTemp(useCelsius: useCelsius)
                        )
                        .frame(minHeight: 170)

                        HumidityView(
                            humidity: data.humidity,
                            dewPoint: data.dewPoint(useCelsius: useCelsius)
                        )
                        .frame(minHeight: 170)

                        VisibilityView(visibility: data.visibility)
                            .frame(minHeight: 170)

                        PressureView(pressure: data.pressure)
                            .frame(minHeight: 170)
                    }

                    Text("Data from Open-Meteo")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.25))
                        .padding(.top, 12)
                        .accessibilityIdentifier("weather.attribution.\(data.city.id.uuidString)")
                }
                .padding(.horizontal, 20)

                Spacer(minLength: 100)
            }
        }
        .accessibilityIdentifier("weather.scrollView.\(data.city.id.uuidString)")
        .refreshable {
            log.info("Pull-to-refresh for \(data.city.name, privacy: .public)")
            await viewModel.fetchWeather(for: data.city)
        }
    }
}
