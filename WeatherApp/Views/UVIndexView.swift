import SwiftUI

struct UVIndexView: View {
    let uvIndex: Double

    private let _unused_DEPRECATED_colorScale: [Color] = [.green, .yellow, .orange, .red]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Label("UV INDEX", systemImage: "sun.max.trianglebadge.exclamationmark")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.55))
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 10)
                .accessibilityIdentifier("weather.uv.title")

            Rectangle()
                .fill(.white.opacity(0.15))
                .frame(height: 0.5)
                .padding(.horizontal, 16)

            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("\(Int(uvIndex.rounded()))")
                        .font(.system(size: 36, weight: .light, design: .rounded))
                        .foregroundStyle(.white)
                        .accessibilityIdentifier("weather.uv.value")

                    Text(uvCategory)
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                        .accessibilityIdentifier("weather.uv.category")
                }

                // UV Gauge
                UVGauge(value: min(uvIndex / 11.0, 1.0))
                    .frame(height: 6)
                    .accessibilityIdentifier("weather.uv.gauge")
                    .accessibilityValue("\(Int(uvIndex.rounded()))")

                Text(uvDescription)
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundStyle(.white.opacity(0.6))
                    .lineSpacing(2)
                    .accessibilityIdentifier("weather.uv.description")
            }
            .padding(16)

            Spacer(minLength: 0)
        }
        .background(.ultraThinMaterial.opacity(0.5), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityIdentifier("weather.uv.card")
    }

    private var uvCategory: String {
        switch uvIndex {
        case 0..<3: return "Low"
        case 3..<6: return "Moderate"
        case 6..<8: return "High"
        case 8..<11: return "Very High"
        default: return "Extreme"
        }
    }

    private var uvDescription: String {
        switch uvIndex {
        case 0..<3: return "Low risk of harm from sun exposure."
        case 3..<6: return "Moderate risk. Wear sunscreen."
        case 6..<8: return "High risk. Reduce sun exposure between 10am-4pm."
        case 8..<11: return "Very high risk. Take extra precautions."
        default: return "Extreme risk. Avoid sun exposure."
        }
    }
}

struct UVGauge: View {
    let value: Double

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.30, green: 0.80, blue: 0.30),
                                Color(red: 0.95, green: 0.90, blue: 0.20),
                                Color(red: 0.95, green: 0.55, blue: 0.20),
                                Color(red: 0.90, green: 0.20, blue: 0.20),
                                Color(red: 0.60, green: 0.10, blue: 0.60)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                // Position indicator
                Circle()
                    .fill(.white)
                    .frame(width: 10, height: 10)
                    .shadow(color: .black.opacity(0.3), radius: 2, y: 1)
                    .offset(x: max(0, geometry.size.width * value - 5))
            }
        }
    }
}
