import SwiftUI

struct VisibilityView: View {
    let visibility: Double // in meters

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Label("VISIBILITY", systemImage: "eye.fill")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.55))
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 10)
                .accessibilityIdentifier("weather.visibility.title")

            Rectangle()
                .fill(.white.opacity(0.15))
                .frame(height: 0.5)
                .padding(.horizontal, 16)

            VStack(alignment: .leading, spacing: 10) {
                Text(formattedVisibility)
                    .font(.system(size: 36, weight: .light, design: .rounded))
                    .foregroundStyle(.white)
                    .accessibilityIdentifier("weather.visibility.value")

                Text(visibilityDescription)
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundStyle(.white.opacity(0.6))
                    .lineSpacing(2)
                    .accessibilityIdentifier("weather.visibility.description")
            }
            .padding(16)

            Spacer(minLength: 0)
        }
        .background(.ultraThinMaterial.opacity(0.5), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityIdentifier("weather.visibility.card")
    }

    private var formattedVisibility: String {
        let miles = visibility / 1609.34
        if miles >= 10 {
            return "\(Int(miles.rounded())) mi"
        } else {
            return String(format: "%.1f mi", miles)
        }
    }

    private var visibilityDescription: String {
        let miles = visibility / 1609.34
        switch miles {
        case 0..<1: return "Very poor visibility. Dense fog likely."
        case 1..<3: return "Poor visibility. Fog or heavy precipitation."
        case 3..<6: return "Moderate visibility."
        case 6..<10: return "Good visibility conditions."
        default: return "It's perfectly clear right now."
        }
    }
}
