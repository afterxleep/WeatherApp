import SwiftUI

struct HourlyForecastView: View {
    let items: [HourlyForecastItem]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("HOURLY FORECAST")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.55))
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 10)
                .accessibilityIdentifier("weather.hourly.title")

            Rectangle()
                .fill(.white.opacity(0.15))
                .frame(height: 0.5)
                .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                        VStack(spacing: 6) {
                            Text(item.timeString)
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                                .foregroundStyle(.white.opacity(item.isNow ? 1.0 : 0.85))
                                .accessibilityIdentifier("weather.hourly.time.\(index)")

                            Image(systemName: item.iconName)
                                .font(.system(size: 24))
                                .foregroundStyle(.white)
                                .symbolRenderingMode(.multicolor)
                                .frame(height: 30)
                                .accessibilityIdentifier("weather.hourly.icon.\(index)")

                            if item.precipitationProbability > 0 {
                                Text("\(item.precipitationProbability)%")
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                                    .foregroundStyle(Color(red: 0.40, green: 0.75, blue: 1.0))
                                    .accessibilityIdentifier("weather.hourly.precipitation.\(index)")
                            } else {
                                Text(" ")
                                    .font(.system(size: 12, design: .rounded))
                                    .accessibilityIdentifier("weather.hourly.precipitation.\(index)")
                            }

                            Text("\(Int(item.temperature.rounded()))°")
                                .font(.system(size: 20, weight: .semibold, design: .rounded))
                                .foregroundStyle(.white)
                                .accessibilityIdentifier("weather.hourly.temperature.\(index)")
                        }
                        .frame(width: 64)
                        .padding(.vertical, 12)
                        .accessibilityElement(children: .contain)
                        .accessibilityIdentifier("weather.hourly.item.\(index)")
                    }
                }
                .padding(.horizontal, 16)
            }
            .accessibilityIdentifier("weather.hourly.scrollView")
        }
        .background(.ultraThinMaterial.opacity(0.5), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityIdentifier("weather.hourly.card")
    }
}
