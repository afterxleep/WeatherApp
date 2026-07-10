import SwiftUI

struct SunriseSunsetView: View {
    let sunrise: String
    let sunset: String
    let sunProgress: Double
    let isDay: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Label(isDay ? "SUNSET" : "SUNRISE", systemImage: isDay ? "sunset.fill" : "sunrise.fill")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.55))
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 10)
                .accessibilityIdentifier("weather.sun.title")

            Rectangle()
                .fill(.white.opacity(0.15))
                .frame(height: 0.5)
                .padding(.horizontal, 16)

            VStack(alignment: .leading, spacing: 12) {
                Text(isDay ? sunset : sunrise)
                    .font(.system(size: 36, weight: .light, design: .rounded))
                    .foregroundStyle(.white)
                    .accessibilityIdentifier(isDay ? "weather.sun.nextSunset" : "weather.sun.nextSunrise")

                // Sun arc
                SunArcView(progress: sunProgress)
                    .frame(height: 60)
                    .accessibilityIdentifier("weather.sun.arc")
                    .accessibilityValue("\(Int((sunProgress * 100).rounded()))%")

                HStack {
                    Text("Sunrise")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.55))
                        .accessibilityIdentifier("weather.sun.sunriseLabel")
                    Spacer()
                    Text("Sunset")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.55))
                        .accessibilityIdentifier("weather.sun.sunsetLabel")
                }

                HStack {
                    Text(sunrise)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.8))
                        .accessibilityIdentifier("weather.sun.sunrise")
                    Spacer()
                    Text(sunset)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.8))
                        .accessibilityIdentifier("weather.sun.sunset")
                }
            }
            .padding(16)
        }
        .background(.ultraThinMaterial.opacity(0.5), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityIdentifier("weather.sun.card")
    }
}

struct SunArcView: View {
    let progress: Double

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height

            ZStack {
                // Dashed arc (full path)
                SunArcShape()
                    .stroke(.white.opacity(0.2), style: StrokeStyle(lineWidth: 2, dash: [4, 4]))
                    .frame(width: width, height: height)

                // Solid arc (progress)
                SunArcShape()
                    .trim(from: 0, to: min(max(progress, 0), 1))
                    .stroke(
                        LinearGradient(
                            colors: [.yellow.opacity(0.6), .orange.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        style: StrokeStyle(lineWidth: 3, lineCap: .round)
                    )
                    .frame(width: width, height: height)

                // Sun dot
                if progress > 0 && progress < 1 {
                    Circle()
                        .fill(.yellow)
                        .frame(width: 12, height: 12)
                        .shadow(color: .yellow.opacity(0.6), radius: 6)
                        .position(sunPosition(in: CGSize(width: width, height: height)))
                }

                // Horizon line
                Rectangle()
                    .fill(.white.opacity(0.15))
                    .frame(height: 1)
                    .offset(y: height * 0.4)
            }
        }
    }

    private func sunPosition(in size: CGSize) -> CGPoint {
        let angle = Double.pi * (1 - progress)
        let radiusX = size.width / 2
        let radiusY = size.height * 0.8
        let x = size.width / 2 + radiusX * cos(angle)
        let y = size.height * 0.85 - radiusY * sin(angle)
        return CGPoint(x: x, y: y)
    }
}

struct SunArcShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.height * 0.85)
        let radiusX = rect.width / 2
        let radiusY = rect.height * 0.8

        let steps = 50
        for i in 0...steps {
            let angle = Double.pi * Double(steps - i) / Double(steps)
            let x = center.x + radiusX * cos(angle)
            let y = center.y - radiusY * sin(angle)
            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        return path
    }
}
