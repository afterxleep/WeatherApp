import SwiftUI

struct TemperatureRangeView: View {
    let feelsLike: String
    let currentTemp: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Label("FEELS LIKE", systemImage: "thermometer.medium")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.55))
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 10)
                .accessibilityIdentifier("weather.feelsLike.title")

            Rectangle()
                .fill(.white.opacity(0.15))
                .frame(height: 0.5)
                .padding(.horizontal, 16)

            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(feelsLike)
                        .font(.system(size: 36, weight: .light, design: .rounded))
                        .foregroundStyle(.white)
                        .accessibilityIdentifier("weather.feelsLike.value")

                    // Delta indicator
                    if let delta = temperatureDelta {
                        Text(delta > 0 ? "↑\(abs(delta))°" : "↓\(abs(delta))°")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundStyle(delta > 0 ? Color(red: 1.0, green: 0.6, blue: 0.3) : Color(red: 0.4, green: 0.75, blue: 1.0))
                            .accessibilityIdentifier("weather.feelsLike.delta")
                    }
                }

                Text(feelsLikeDescription)
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundStyle(.white.opacity(0.6))
                    .lineSpacing(2)
                    .accessibilityIdentifier("weather.feelsLike.description")
            }
            .padding(16)

            Spacer(minLength: 0)
        }
        .background(.ultraThinMaterial.opacity(0.5), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityIdentifier("weather.feelsLike.card")
    }

    private var temperatureDelta: Int? {
        let feelsTemp = Int(feelsLike.replacingOccurrences(of: "°", with: "")) ?? 0
        let actualTemp = Int(currentTemp.replacingOccurrences(of: "°", with: "")) ?? 0
        let delta = feelsTemp - actualTemp
        return delta == 0 ? nil : delta
    }

    private var feelsLikeDescription: String {
        let feelsTemp = Int(feelsLike.replacingOccurrences(of: "°", with: "")) ?? 0
        let actualTemp = Int(currentTemp.replacingOccurrences(of: "°", with: "")) ?? 0
        let delta = feelsTemp - actualTemp

        if delta < -3 {
            return "Wind is making it feel significantly cooler."
        } else if delta < 0 {
            return "Wind is making it feel cooler."
        } else if delta > 3 {
            return "Humidity is making it feel much warmer."
        } else if delta > 0 {
            return "Humidity is making it feel warmer."
        } else {
            return "Similar to the actual temperature."
        }
    }
}
