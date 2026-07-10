import SwiftUI

struct PrecipitationView: View {
    let items: [HourlyForecastItem]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Label("PRECIPITATION", systemImage: "drop.fill")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.55))
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 10)
                .accessibilityIdentifier("weather.precipitation.title")

            Rectangle()
                .fill(.white.opacity(0.15))
                .frame(height: 0.5)
                .padding(.horizontal, 16)

            VStack(alignment: .leading, spacing: 12) {
                // Summary
                Text(precipSummary)
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .foregroundStyle(.white)
                    .accessibilityIdentifier("weather.precipitation.summary")

                // Bar chart for next 12 hours
                HStack(alignment: .bottom, spacing: 4) {
                    ForEach(Array(next12Hours.enumerated()), id: \.offset) { index, item in
                        VStack(spacing: 4) {
                            RoundedRectangle(cornerRadius: 3, style: .continuous)
                                .fill(barColor(for: item.precipitationProbability))
                                .frame(width: barWidth, height: barHeight(for: item.precipitationProbability))
                                .accessibilityIdentifier("weather.precipitation.bar.\(index)")

                            Text(item.timeString)
                                .font(.system(size: 9, weight: .medium, design: .rounded))
                                .foregroundStyle(.white.opacity(0.45))
                                .accessibilityIdentifier("weather.precipitation.time.\(index)")
                        }
                        .frame(maxWidth: .infinity)
                        .accessibilityElement(children: .contain)
                        .accessibilityIdentifier("weather.precipitation.item.\(index)")
                        .accessibilityValue("\(item.precipitationProbability)%")
                    }
                }
                .frame(height: 80)
                .accessibilityIdentifier("weather.precipitation.chart")
            }
            .padding(16)
        }
        .background(.ultraThinMaterial.opacity(0.5), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityIdentifier("weather.precipitation.card")
    }

    private var next12Hours: [HourlyForecastItem] {
        Array(items.prefix(12))
    }

    private var precipSummary: String {
        let maxProb = next12Hours.map(\.precipitationProbability).max() ?? 0
        if maxProb == 0 {
            return "No precipitation expected."
        } else if maxProb < 30 {
            return "Slight chance of precipitation."
        } else if maxProb < 60 {
            return "Precipitation is possible."
        } else {
            return "Precipitation is likely."
        }
    }

    private var barWidth: CGFloat { 16 }

    private func barHeight(for probability: Int) -> CGFloat {
        let minHeight: CGFloat = 4
        let maxHeight: CGFloat = 56
        return minHeight + (maxHeight - minHeight) * CGFloat(probability) / 100.0
    }

    private func barColor(for probability: Int) -> Color {
        switch probability {
        case 0..<20: return .white.opacity(0.15)
        case 20..<50: return Color(red: 0.40, green: 0.70, blue: 0.95).opacity(0.6)
        case 50..<75: return Color(red: 0.30, green: 0.60, blue: 0.95).opacity(0.8)
        default: return Color(red: 0.25, green: 0.50, blue: 0.95)
        }
    }
}
