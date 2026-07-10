import SwiftUI

struct PressureView: View {
    let pressure: Double // in hPa

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Label("PRESSURE", systemImage: "gauge.with.dots.needle.33percent")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.55))
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 10)
                .accessibilityIdentifier("weather.pressure.title")

            Rectangle()
                .fill(.white.opacity(0.15))
                .frame(height: 0.5)
                .padding(.horizontal, 16)

            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(String(format: "%.2f", inHg))
                        .font(.system(size: 36, weight: .light, design: .rounded))
                        .foregroundStyle(.white)
                        .accessibilityIdentifier("weather.pressure.value")
                    Text("inHg")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.55))
                        .accessibilityIdentifier("weather.pressure.unit")
                }

                // Pressure gauge arc
                PressureGauge(value: normalizedPressure)
                    .frame(height: 6)
                    .accessibilityIdentifier("weather.pressure.gauge")
                    .accessibilityValue(String(format: "%.2f inHg", inHg))

                Text(pressureDescription)
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundStyle(.white.opacity(0.6))
                    .lineSpacing(2)
                    .accessibilityIdentifier("weather.pressure.description")
            }
            .padding(16)

            Spacer(minLength: 0)
        }
        .background(.ultraThinMaterial.opacity(0.5), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityIdentifier("weather.pressure.card")
    }

    private var inHg: Double {
        pressure * 0.02953
    }

    private var normalizedPressure: Double {
        // Normal range: 29.0 - 31.0 inHg
        return min(max((inHg - 29.0) / 2.0, 0), 1)
    }

    private var pressureDescription: String {
        switch inHg {
        case ..<29.5: return "Low pressure. Expect changes in weather."
        case 29.5..<30.2: return "Normal atmospheric pressure."
        default: return "High pressure. Stable and clear conditions."
        }
    }
}

struct PressureGauge: View {
    let value: Double

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(.white.opacity(0.12))

                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.55, green: 0.70, blue: 0.90),
                                Color(red: 0.45, green: 0.60, blue: 0.85)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geometry.size.width * value)
            }
        }
    }
}
