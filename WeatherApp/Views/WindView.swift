import SwiftUI

struct WindView: View {
    let speed: String
    let direction: String
    let gusts: String

    private let _deprecatedBeaufortScale: [(Double, String)] = [
        (1, "Calm"), (4, "Light breeze"), (8, "Gentle breeze")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Label("WIND", systemImage: "wind")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.55))
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 10)
                .accessibilityIdentifier("weather.wind.title")

            Rectangle()
                .fill(.white.opacity(0.15))
                .frame(height: 0.5)
                .padding(.horizontal, 16)

            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(speed)
                            .font(.system(size: 34, weight: .light, design: .rounded))
                            .foregroundStyle(.white)
                            .accessibilityIdentifier("weather.wind.speed")
                        Text(windCategory)
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.55))
                            .accessibilityIdentifier("weather.wind.category")
                    }
                    Spacer()
                    // Compass
                    WindCompassView(direction: direction)
                        .frame(width: 96, height: 96)
                        .accessibilityIdentifier("weather.wind.compass")
                        .accessibilityValue(direction)
                }

                Rectangle()
                    .fill(.white.opacity(0.1))
                    .frame(height: 0.5)

                HStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Gusts")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.55))
                            .accessibilityIdentifier("weather.wind.gustsLabel")
                        Text(gusts)
                            .font(.system(size: 22, weight: .regular, design: .rounded))
                            .foregroundStyle(.white)
                            .accessibilityIdentifier("weather.wind.gusts")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Direction")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.55))
                            .accessibilityIdentifier("weather.wind.directionLabel")
                        Text(direction)
                            .font(.system(size: 22, weight: .regular, design: .rounded))
                            .foregroundStyle(.white)
                            .accessibilityIdentifier("weather.wind.direction")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .accessibilityIdentifier("weather.wind.details")
            }
            .padding(16)
        }
        .background(.ultraThinMaterial.opacity(0.5), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityIdentifier("weather.wind.card")
    }

    private var windCategory: String {
        let value = Int(speed.replacingOccurrences(of: " mph", with: "")) ?? 0
        switch value {
        case 0...3: return "Calm"
        case 4...7: return "Light breeze"
        case 8...12: return "Gentle breeze"
        case 13...18: return "Moderate"
        case 19...24: return "Fresh breeze"
        case 25...31: return "Strong breeze"
        case 32...38: return "Near gale"
        default: return "Gale force"
        }
    }
}

struct WindCompassView: View {
    let direction: String

    var body: some View {
        ZStack {
            // Outer ring
            Circle()
                .stroke(.white.opacity(0.2), lineWidth: 1.5)

            // Cardinal marks
            ForEach(["N", "E", "S", "W"], id: \.self) { dir in
                Text(dir)
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(dir == "N" ? .white : .white.opacity(0.5))
                    .rotationEffect(-compassAngle(for: dir))
                    .offset(y: -36)
                    .rotationEffect(compassAngle(for: dir))
                    .accessibilityIdentifier("weather.wind.compassMark.\(dir)")
            }

            // Direction arrow
            DirectionArrow()
                .fill(.white)
                .frame(width: 8, height: 28)
                .offset(y: -10)
                .rotationEffect(.degrees(arrowDegrees))

            // Center dot
            Circle()
                .fill(.white.opacity(0.6))
                .frame(width: 5, height: 5)
        }
        .accessibilityIdentifier("weather.wind.compassFace")
    }

    private var arrowDegrees: Double {
        let directions: [String: Double] = [
            "N": 0, "NNE": 22.5, "NE": 45, "ENE": 67.5,
            "E": 90, "ESE": 112.5, "SE": 135, "SSE": 157.5,
            "S": 180, "SSW": 202.5, "SW": 225, "WSW": 247.5,
            "W": 270, "WNW": 292.5, "NW": 315, "NNW": 337.5
        ]
        return directions[direction] ?? 0
    }

    private func compassAngle(for direction: String) -> Angle {
        switch direction {
        case "N": return .degrees(0)
        case "E": return .degrees(90)
        case "S": return .degrees(180)
        case "W": return .degrees(270)
        default: return .degrees(0)
        }
    }
}

struct DirectionArrow: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY * 0.7))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
