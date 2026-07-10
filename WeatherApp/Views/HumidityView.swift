import SwiftUI

struct HumidityView: View {
    let humidity: Int
    let dewPoint: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Label("HUMIDITY", systemImage: "humidity.fill")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.55))
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 10)
                .accessibilityIdentifier("weather.humidity.title")

            Rectangle()
                .fill(.white.opacity(0.15))
                .frame(height: 0.5)
                .padding(.horizontal, 16)

            VStack(alignment: .leading, spacing: 10) {
                Text("\(humidity)%")
                    .font(.system(size: 36, weight: .light, design: .rounded))
                    .foregroundStyle(.white)
                    .accessibilityIdentifier("weather.humidity.value")

                // Humidity arc gauge
                HumidityGauge(value: Double(humidity) / 100.0)
                    .frame(height: 6)
                    .accessibilityIdentifier("weather.humidity.gauge")
                    .accessibilityValue("\(humidity)%")

                Text("The dew point is \(dewPoint) right now.")
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundStyle(.white.opacity(0.6))
                    .lineSpacing(2)
                    .accessibilityIdentifier("weather.humidity.description")
            }
            .padding(16)

            Spacer(minLength: 0)
        }
        .background(.ultraThinMaterial.opacity(0.5), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityIdentifier("weather.humidity.card")
    }
}

struct HumidityGauge: View {
    let value: Double

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(.white.opacity(0.12))

                Capsule()
                    .fill(gaugeGradient)
                    .frame(width: geometry.size.width * value)
            }
        }
    }

    private var gaugeGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.35, green: 0.72, blue: 0.95),
                Color(red: 0.25, green: 0.60, blue: 0.90)
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}
