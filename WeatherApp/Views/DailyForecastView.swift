import SwiftUI

struct DailyForecastView: View {
    let items: [DailyForecastItem]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("10-DAY FORECAST")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.55))
                .padding(.horizontal, 20)
                .padding(.top, 14)
                .padding(.bottom, 10)
                .accessibilityIdentifier("weather.daily.title")

            Rectangle()
                .fill(.white.opacity(0.15))
                .frame(height: 0.5)
                .padding(.horizontal, 20)

            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                VStack(spacing: 0) {
                    HStack(spacing: 0) {
                        Text(item.dayString)
                            .font(.system(size: 20, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(width: 60, alignment: .leading)
                            .accessibilityIdentifier("weather.daily.day.\(index)")

                        Image(systemName: item.iconName)
                            .font(.system(size: 22))
                            .foregroundStyle(.white)
                            .symbolRenderingMode(.multicolor)
                            .frame(width: 36)
                            .accessibilityIdentifier("weather.daily.icon.\(index)")

                        Text("\(Int(item.temperatureMin.rounded()))°")
                            .font(.system(size: 18, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.45))
                            .frame(width: 36, alignment: .trailing)
                            .accessibilityIdentifier("weather.daily.low.\(index)")

                        TemperatureBarView(
                            low: item.temperatureMin,
                            high: item.temperatureMax,
                            overallLow: item.overallMin,
                            overallHigh: item.overallMax
                        )
                        .frame(height: 5)
                        .padding(.horizontal, 10)
                        .accessibilityIdentifier("weather.daily.temperatureBar.\(index)")

                        Text("\(Int(item.temperatureMax.rounded()))°")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(width: 36, alignment: .leading)
                            .accessibilityIdentifier("weather.daily.high.\(index)")
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .accessibilityElement(children: .contain)
                    .accessibilityIdentifier("weather.daily.item.\(index)")

                    if index != items.indices.last {
                        Rectangle()
                            .fill(.white.opacity(0.1))
                            .frame(height: 0.5)
                            .padding(.horizontal, 20)
                    }
                }
            }
        }
        .background(.ultraThinMaterial.opacity(0.5), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityIdentifier("weather.daily.card")
    }
}

struct TemperatureBarView: View {
    let low: Double
    let high: Double
    let overallLow: Double
    let overallHigh: Double

    var body: some View {
        GeometryReader { geometry in
            let range = overallHigh - overallLow
            let startFraction = range > 0 ? (low - overallLow) / range : 0
            let endFraction = range > 0 ? (high - overallLow) / range : 1

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(.white.opacity(0.12))
                    .frame(height: 5)

                Capsule()
                    .fill(temperatureGradient)
                    .frame(
                        width: max(5, geometry.size.width * (endFraction - startFraction)),
                        height: 5
                    )
                    .offset(x: geometry.size.width * startFraction)
            }
        }
    }

    private var temperatureGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.35, green: 0.72, blue: 0.95),
                Color(red: 0.30, green: 0.85, blue: 0.60),
                Color(red: 0.95, green: 0.85, blue: 0.25),
                Color(red: 0.95, green: 0.55, blue: 0.20)
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}
