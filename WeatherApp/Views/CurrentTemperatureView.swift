import SwiftUI

struct CurrentTemperatureView: View {
    let cityName: String
    let temperature: String
    let condition: String
    let high: String
    let low: String
    let weatherCode: Int
    var isNight: Bool = false
    var useCelsius: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            // Large weather icon
            Image(systemName: WeatherIcon.sfSymbol(for: weatherCode, isNight: isNight))
                .font(.system(size: 64))
                .symbolRenderingMode(.multicolor)
                .shadow(color: iconGlow.opacity(0.6), radius: 20)
                .shadow(color: iconGlow.opacity(0.3), radius: 40)
                .padding(.bottom, 8)
                .accessibilityIdentifier("weather.current.icon")

            Text(cityName)
                .font(.system(size: 32, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.9))
                .padding(.bottom, 2)
                .accessibilityIdentifier("weather.current.cityName")

            // Giant gradient temperature
            Text(temperature)
                .font(.system(size: 120, weight: .thin, design: .rounded))
                .foregroundStyle(temperatureGradient)
                .shadow(color: tempGlow.opacity(0.4), radius: 30)
                .padding(.vertical, -12)
                .accessibilityIdentifier("weather.current.temperature")

            Text(condition)
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.7))
                .padding(.bottom, 4)
                .accessibilityIdentifier("weather.current.condition")

            HStack(spacing: 12) {
                Label(high, systemImage: "arrow.up")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.6))
                    .accessibilityIdentifier("weather.current.high")
                Label(low, systemImage: "arrow.down")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.45))
                    .accessibilityIdentifier("weather.current.low")
            }
            .labelStyle(.titleAndIcon)
            .accessibilityIdentifier("weather.current.highLow")
        }
        .padding(.top, 24)
        .padding(.bottom, 8)
        .accessibilityIdentifier("weather.current.card")
    }

    /// Normalize displayed temp to Fahrenheit for consistent color mapping
    private var tempF: Int {
        let raw = Int(temperature.replacingOccurrences(of: "°", with: "")) ?? 0
        if useCelsius {
            return Int((Double(raw) * 9.0 / 5.0 + 32).rounded())
        }
        return raw
    }

    private var temperatureGradient: LinearGradient {
        let t = tempF
        if t > 90 { // Scorching
            return LinearGradient(colors: [Color(red: 1.0, green: 0.4, blue: 0.1), Color(red: 0.9, green: 0.15, blue: 0.15)], startPoint: .top, endPoint: .bottom)
        } else if t > 75 { // Hot
            return LinearGradient(colors: [Color(red: 1.0, green: 0.65, blue: 0.2), Color(red: 1.0, green: 0.35, blue: 0.2)], startPoint: .top, endPoint: .bottom)
        } else if t > 60 { // Warm
            return LinearGradient(colors: [Color(red: 1.0, green: 0.88, blue: 0.4), Color(red: 1.0, green: 0.6, blue: 0.25)], startPoint: .top, endPoint: .bottom)
        } else if t > 45 { // Mild
            return LinearGradient(colors: [.white, Color(red: 0.8, green: 0.9, blue: 1.0)], startPoint: .top, endPoint: .bottom)
        } else if t > 32 { // Cool
            return LinearGradient(colors: [Color(red: 0.7, green: 0.88, blue: 1.0), Color(red: 0.4, green: 0.65, blue: 1.0)], startPoint: .top, endPoint: .bottom)
        } else if t > 15 { // Cold
            return LinearGradient(colors: [Color(red: 0.55, green: 0.75, blue: 1.0), Color(red: 0.3, green: 0.5, blue: 0.9)], startPoint: .top, endPoint: .bottom)
        } else { // Freezing
            return LinearGradient(colors: [Color(red: 0.5, green: 0.7, blue: 1.0), Color(red: 0.2, green: 0.35, blue: 0.85)], startPoint: .top, endPoint: .bottom)
        }
    }

    private var tempGlow: Color {
        let t = tempF
        if t > 90 { return Color(red: 1.0, green: 0.3, blue: 0.1) }
        if t > 75 { return .orange }
        if t > 60 { return .yellow }
        if t > 45 { return .white }
        return .cyan
    }

    private var iconGlow: Color {
        switch weatherCode {
        case 0, 1: return .yellow
        case 2: return .white
        case 3: return .gray
        case 45, 48: return .gray
        case 51...67, 80...82: return .blue
        case 71...77, 85, 86: return .white
        case 95, 96, 99: return .purple
        default: return .cyan
        }
    }
}
