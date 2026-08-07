import SwiftUI

struct DailyForecastCard: View {
    let items: [DailyItem]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("10-DAY FORECAST")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.55))
                .padding(.horizontal, 20)
                .padding(.top, 14)
                .padding(.bottom, 10)

            Rectangle().fill(.white.opacity(0.15)).frame(height: 0.5).padding(.horizontal, 20)

            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                HStack(spacing: 0) {
                    Text(item.dayLabel)
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(width: 60, alignment: .leading)
                    Image(systemName: item.iconName)
                        .font(.system(size: 22))
                        .foregroundStyle(.white)
                        .symbolRenderingMode(.multicolor)
                        .frame(width: 36)
                    Text("\(Int(item.low.rounded()))°")
                        .font(.system(size: 18, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.45))
                        .frame(width: 36, alignment: .trailing)
                    TemperatureBar(low: item.low, high: item.high, overallLow: item.overallLow, overallHigh: item.overallHigh)
                        .frame(height: 5)
                        .padding(.horizontal, 10)
                    Text("\(Int(item.high.rounded()))°")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(width: 36, alignment: .leading)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                if index != items.indices.last {
                    Rectangle().fill(.white.opacity(0.1)).frame(height: 0.5).padding(.horizontal, 20)
                }
            }
        }
        .background(.ultraThinMaterial.opacity(0.5), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

struct DailyItem: Identifiable {
    let id = UUID()
    let dayLabel: String
    let iconName: String
    let low: Double
    let high: Double
    let overallLow: Double
    let overallHigh: Double
}

struct TemperatureBar: View {
    let low: Double
    let high: Double
    let overallLow: Double
    let overallHigh: Double

    var body: some View {
        GeometryReader { geo in
            let range = overallHigh - overallLow
            let start = range > 0 ? (low - overallLow) / range : 0
            let end = range > 0 ? (high - overallLow) / range : 1
            ZStack(alignment: .leading) {
                Capsule().fill(.white.opacity(0.12)).frame(height: 5)
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.35, green: 0.72, blue: 0.95),
                                Color(red: 0.30, green: 0.85, blue: 0.60),
                                Color(red: 0.95, green: 0.85, blue: 0.25),
                                Color(red: 0.95, green: 0.55, blue: 0.20)
                            ],
                            startPoint: .leading, endPoint: .trailing
                        )
                    )
                    .frame(width: max(5, geo.size.width * (end - start)), height: 5)
                    .offset(x: geo.size.width * start)
            }
        }
    }
}