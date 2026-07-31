import SwiftUI

struct UVIndexCard: View {
    let uvIndex: Double
    var body: some View {
        DetailCard(title: "UV INDEX", value: "\(Int(uvIndex))") {
            Text(uvIndex > 7 ? "Very High" : uvIndex > 5 ? "High" : uvIndex > 2 ? "Moderate" : "Low")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.5))
        }
    }
}

struct HumidityCard: View {
    let humidity: Int
    let dewPoint: String
    var body: some View {
        DetailCard(title: "HUMIDITY", value: "\(humidity)%") {
            Text("Dew point: \(dewPoint)")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.5))
        }
    }
}

struct WindCard: View {
    let speed: String
    let direction: String
    let gusts: String
    var body: some View {
        DetailCard(title: "WIND", value: speed) {
            HStack(spacing: 8) {
                Text(direction)
                Text("Gusts \(gusts)")
            }
            .font(.system(size: 14, weight: .medium, design: .rounded))
            .foregroundStyle(.white.opacity(0.5))
        }
    }
}

struct VisibilityCard: View {
    let visibility: Double
    var body: some View {
        let miles = visibility / 1609.34
        return DetailCard(title: "VISIBILITY", value: String(format: "%.1f mi", miles)) {
            Text(miles > 10 ? "Clear" : "Hazy")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.5))
        }
    }
}

struct PressureCard: View {
    let pressure: Double
    var body: some View {
        DetailCard(title: "PRESSURE", value: "\(Int(pressure)) hPa") {
            Text(pressure > 1013 ? "High" : "Low")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.5))
        }
    }
}

struct PrecipitationCard: View {
    let probability: Int
    var body: some View {
        DetailCard(title: "PRECIPITATION", value: "\(probability)%") {
            Text(probability > 50 ? "Likely" : "Unlikely")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.5))
        }
    }
}

struct SunriseSunsetCard: View {
    let sunrise: String
    let sunset: String
    var body: some View {
        DetailCard(title: "SUNRISE & SUNSET", value: sunrise) {
            Text("Sunset \(sunset)")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.5))
        }
    }
}

struct DetailCard<Content: View>: View {
    let title: String
    let value: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.5))
            Text(value)
                .font(.system(size: 28, weight: .medium, design: .rounded))
                .foregroundStyle(.white)
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.ultraThinMaterial.opacity(0.5), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

struct AttributionText: View {
    var body: some View {
        Text("Data from Open-Meteo")
            .font(.system(size: 12, weight: .medium, design: .rounded))
            .foregroundStyle(.white.opacity(0.25))
            .padding(.top, 12)
    }
}