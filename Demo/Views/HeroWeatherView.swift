import SwiftUI

struct HeroWeatherView: View {
    let cityName: String
    let temperature: String
    let condition: String
    let high: String
    let low: String
    let weatherCode: Int
    let isNight: Bool

    var body: some View {
        VStack(spacing: 0) {
            Image(systemName: WeatherCodeMapper.sfSymbol(for: weatherCode, isNight: isNight))
                .font(.system(size: 64))
                .symbolRenderingMode(.multicolor)
                .padding(.bottom, 8)

            Text(cityName)
                .font(.system(size: 32, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.9))

            Text(temperature)
                .font(.system(size: 120, weight: .thin, design: .rounded))
                .foregroundStyle(.white)
                .padding(.vertical, -12)

            Text(condition)
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.7))

            HStack(spacing: 12) {
                Label(high, systemImage: "arrow.up")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.6))
                Label(low, systemImage: "arrow.down")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.45))
            }
            .labelStyle(.titleAndIcon)
        }
    }
}