import SwiftUI

struct CityPage: View {
    let city: WeatherKitCity

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                HeroWeatherView(
                    cityName: city.name,
                    temperature: "72°",
                    condition: "Clear",
                    high: "H:75°",
                    low: "L:58°",
                    weatherCode: 0,
                    isNight: false
                )
                .padding(.top, 40)

                HourlyForecastCard(items: [])
                DailyForecastCard(items: [])

                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12)
                ], spacing: 12) {
                    UVIndexCard(uvIndex: 5).frame(minHeight: 170)
                    SunriseSunsetCard(sunrise: "6:15 AM", sunset: "8:30 PM").frame(minHeight: 170)
                    HumidityCard(humidity: 60, dewPoint: "55°").frame(minHeight: 170)
                    WindCard(speed: "8 mph", direction: "W", gusts: "12 mph").frame(minHeight: 170)
                    VisibilityCard(visibility: 16093).frame(minHeight: 170)
                    PressureCard(pressure: 1015).frame(minHeight: 170)
                }

                AttributionText()
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 100)
        }
    }
}