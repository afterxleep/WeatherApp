import SwiftUI

struct WeatherBackground: View {
    let weatherCode: Int
    let isNight: Bool

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate

            ZStack {
                // Animated mesh
                MeshGradient(
                    width: 3, height: 3,
                    points: animatedPoints(time: time),
                    colors: meshColors
                )
                .ignoresSafeArea()

                // Atmospheric effects per weather condition
                weatherOverlay(time: time)

                // Floating light orbs
                ForEach(0..<4, id: \.self) { i in
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [orbColor(index: i).opacity(0.2), orbColor(index: i).opacity(0)],
                                center: .center,
                                startRadius: 0,
                                endRadius: 120
                            )
                        )
                        .frame(width: 240, height: 240)
                        .offset(
                            x: sin(time * (0.15 + Double(i) * 0.05) + Double(i) * 1.8) * 130,
                            y: cos(time * (0.12 + Double(i) * 0.04) + Double(i) * 2.3) * 160 - 40
                        )
                        .blur(radius: 40)
                }

                // Particles for rain/snow
                if shouldShowParticles {
                    WeatherParticlesView(weatherCode: weatherCode, time: time)
                        .ignoresSafeArea()
                }
            }
        }
    }

    // MARK: - Weather-specific overlays

    @ViewBuilder
    private func weatherOverlay(time: Double) -> some View {
        switch weatherCode {
        case 45, 48: // Fog — misty layers
            ZStack {
                ForEach(0..<3, id: \.self) { i in
                    Ellipse()
                        .fill(.white.opacity(0.06))
                        .frame(width: 500, height: 100 + CGFloat(i) * 40)
                        .offset(
                            x: sin(time * 0.08 + Double(i) * 2.0) * 60,
                            y: CGFloat(i) * 200 - 50 + sin(time * 0.1 + Double(i)) * 20
                        )
                        .blur(radius: 50)
                }
            }
            .ignoresSafeArea()

        case 3: // Overcast — heavy cloud layer
            Ellipse()
                .fill(.white.opacity(0.04))
                .frame(width: 600, height: 200)
                .offset(y: -200)
                .blur(radius: 60)
                .ignoresSafeArea()

        case 95, 96, 99: // Thunderstorm — lightning flash
            Color.white
                .opacity(lightningFlash(time: time))
                .ignoresSafeArea()

        default:
            EmptyView()
        }
    }

    private func lightningFlash(time: Double) -> Double {
        let cycle = time.truncatingRemainder(dividingBy: 7.0)
        if cycle > 3.0 && cycle < 3.08 { return 0.15 }
        if cycle > 3.1 && cycle < 3.14 { return 0.08 }
        return 0
    }

    private func animatedPoints(time: Double) -> [SIMD2<Float>] {
        let t = Float(time)
        let s: Float = 0.025
        return [
            [0.0, 0.0],
            [0.5 + sin(t * 0.3) * s, 0.0],
            [1.0, 0.0],
            [0.0, 0.5 + cos(t * 0.25) * s],
            [0.5 + sin(t * 0.35) * s, 0.5 + cos(t * 0.3) * s],
            [1.0, 0.5 + sin(t * 0.28) * s],
            [0.0, 1.0],
            [0.5 + cos(t * 0.22) * s, 1.0],
            [1.0, 1.0]
        ]
    }

    private var shouldShowParticles: Bool {
        switch weatherCode {
        case 51...67, 80...82, 71...77, 85, 86: return true
        default: return false
        }
    }

    private func orbColor(index: Int) -> Color {
        if isNight {
            return [Color.indigo, Color.purple, Color(red: 0.3, green: 0.3, blue: 0.8), Color.blue][index]
        }
        switch weatherCode {
        case 0, 1: return [.yellow, .cyan, .white, Color(red: 0.4, green: 0.7, blue: 1.0)][index]
        case 2: return [.white, .cyan, .gray, .blue][index]
        case 3: return [.gray, .white, Color(red: 0.6, green: 0.6, blue: 0.7), .gray][index]
        case 45, 48: return [.white, .gray, .white, Color(red: 0.7, green: 0.7, blue: 0.8)][index]
        case 51...67, 80...82: return [.blue, .indigo, .cyan, .gray][index]
        case 71...77, 85, 86: return [.white, Color(red: 0.8, green: 0.85, blue: 1.0), .cyan, .white][index]
        case 95, 96, 99: return [.purple, .indigo, .yellow, Color(red: 0.4, green: 0.2, blue: 0.6)][index]
        default: return [.cyan, .blue, .white, Color(red: 0.4, green: 0.7, blue: 1.0)][index]
        }
    }

    private var meshColors: [Color] {
        if isNight {
            return [
                Color(red: 0.02, green: 0.02, blue: 0.10),
                Color(red: 0.05, green: 0.03, blue: 0.16),
                Color(red: 0.08, green: 0.04, blue: 0.22),
                Color(red: 0.03, green: 0.03, blue: 0.14),
                Color(red: 0.08, green: 0.05, blue: 0.22),
                Color(red: 0.12, green: 0.07, blue: 0.28),
                Color(red: 0.05, green: 0.04, blue: 0.18),
                Color(red: 0.10, green: 0.07, blue: 0.26),
                Color(red: 0.14, green: 0.09, blue: 0.32)
            ]
        }
        switch weatherCode {
        case 0, 1: // Clear — bright warm sky
            return [
                Color(red: 0.10, green: 0.38, blue: 0.82),
                Color(red: 0.15, green: 0.45, blue: 0.88),
                Color(red: 0.22, green: 0.52, blue: 0.92),
                Color(red: 0.18, green: 0.48, blue: 0.86),
                Color(red: 0.28, green: 0.58, blue: 0.94),
                Color(red: 0.38, green: 0.68, blue: 0.98),
                Color(red: 0.30, green: 0.62, blue: 0.92),
                Color(red: 0.42, green: 0.72, blue: 0.98),
                Color(red: 0.55, green: 0.82, blue: 1.00)
            ]
        case 2: // Partly cloudy
            return [
                Color(red: 0.22, green: 0.42, blue: 0.70),
                Color(red: 0.28, green: 0.48, blue: 0.76),
                Color(red: 0.34, green: 0.54, blue: 0.82),
                Color(red: 0.30, green: 0.50, blue: 0.74),
                Color(red: 0.38, green: 0.58, blue: 0.82),
                Color(red: 0.46, green: 0.66, blue: 0.88),
                Color(red: 0.40, green: 0.60, blue: 0.82),
                Color(red: 0.50, green: 0.70, blue: 0.90),
                Color(red: 0.58, green: 0.76, blue: 0.94)
            ]
        case 3: // Overcast — flat gray
            return [
                Color(red: 0.38, green: 0.42, blue: 0.48),
                Color(red: 0.42, green: 0.46, blue: 0.52),
                Color(red: 0.46, green: 0.50, blue: 0.56),
                Color(red: 0.44, green: 0.48, blue: 0.54),
                Color(red: 0.50, green: 0.54, blue: 0.60),
                Color(red: 0.54, green: 0.58, blue: 0.64),
                Color(red: 0.48, green: 0.52, blue: 0.58),
                Color(red: 0.56, green: 0.60, blue: 0.66),
                Color(red: 0.60, green: 0.64, blue: 0.70)
            ]
        case 45, 48: // FOG — milky white-gray
            return [
                Color(red: 0.50, green: 0.52, blue: 0.58),
                Color(red: 0.55, green: 0.57, blue: 0.62),
                Color(red: 0.58, green: 0.60, blue: 0.66),
                Color(red: 0.54, green: 0.56, blue: 0.62),
                Color(red: 0.60, green: 0.62, blue: 0.68),
                Color(red: 0.64, green: 0.66, blue: 0.72),
                Color(red: 0.58, green: 0.60, blue: 0.66),
                Color(red: 0.64, green: 0.66, blue: 0.72),
                Color(red: 0.68, green: 0.70, blue: 0.76)
            ]
        case 51...57: // Drizzle — muted blue-gray
            return [
                Color(red: 0.25, green: 0.32, blue: 0.45),
                Color(red: 0.30, green: 0.36, blue: 0.50),
                Color(red: 0.34, green: 0.40, blue: 0.54),
                Color(red: 0.28, green: 0.35, blue: 0.48),
                Color(red: 0.35, green: 0.42, blue: 0.56),
                Color(red: 0.40, green: 0.47, blue: 0.60),
                Color(red: 0.34, green: 0.40, blue: 0.54),
                Color(red: 0.42, green: 0.50, blue: 0.62),
                Color(red: 0.48, green: 0.55, blue: 0.66)
            ]
        case 61...67, 80...82: // Rain — dark moody blue
            return [
                Color(red: 0.14, green: 0.20, blue: 0.34),
                Color(red: 0.18, green: 0.24, blue: 0.40),
                Color(red: 0.22, green: 0.28, blue: 0.44),
                Color(red: 0.16, green: 0.22, blue: 0.38),
                Color(red: 0.24, green: 0.30, blue: 0.46),
                Color(red: 0.28, green: 0.34, blue: 0.50),
                Color(red: 0.22, green: 0.28, blue: 0.44),
                Color(red: 0.30, green: 0.38, blue: 0.52),
                Color(red: 0.36, green: 0.44, blue: 0.58)
            ]
        case 71...77, 85, 86: // Snow — bright silvery
            return [
                Color(red: 0.58, green: 0.64, blue: 0.74),
                Color(red: 0.62, green: 0.68, blue: 0.78),
                Color(red: 0.66, green: 0.72, blue: 0.82),
                Color(red: 0.64, green: 0.70, blue: 0.80),
                Color(red: 0.70, green: 0.76, blue: 0.86),
                Color(red: 0.74, green: 0.80, blue: 0.90),
                Color(red: 0.68, green: 0.74, blue: 0.84),
                Color(red: 0.76, green: 0.82, blue: 0.92),
                Color(red: 0.82, green: 0.88, blue: 0.96)
            ]
        case 95, 96, 99: // Thunderstorm — dark purple drama
            return [
                Color(red: 0.10, green: 0.08, blue: 0.22),
                Color(red: 0.14, green: 0.10, blue: 0.28),
                Color(red: 0.18, green: 0.12, blue: 0.34),
                Color(red: 0.12, green: 0.10, blue: 0.26),
                Color(red: 0.18, green: 0.14, blue: 0.34),
                Color(red: 0.24, green: 0.18, blue: 0.40),
                Color(red: 0.16, green: 0.12, blue: 0.30),
                Color(red: 0.22, green: 0.18, blue: 0.38),
                Color(red: 0.28, green: 0.22, blue: 0.44)
            ]
        default:
            return [
                Color(red: 0.10, green: 0.38, blue: 0.82),
                Color(red: 0.15, green: 0.45, blue: 0.88),
                Color(red: 0.22, green: 0.52, blue: 0.92),
                Color(red: 0.18, green: 0.48, blue: 0.86),
                Color(red: 0.28, green: 0.58, blue: 0.94),
                Color(red: 0.38, green: 0.68, blue: 0.98),
                Color(red: 0.30, green: 0.62, blue: 0.92),
                Color(red: 0.42, green: 0.72, blue: 0.98),
                Color(red: 0.55, green: 0.82, blue: 1.00)
            ]
        }
    }
}

// MARK: - Weather Particles

struct WeatherParticlesView: View {
    let weatherCode: Int
    let time: Double

    var body: some View {
        Canvas { context, size in
            let isSnow = (71...77).contains(weatherCode) || weatherCode == 85 || weatherCode == 86
            let count = isSnow ? 50 : 70

            for i in 0..<count {
                let seed = Double(i)
                let speed = isSnow ? 0.12 : 0.55
                let x = (sin(seed * 47.3 + time * 0.08) * 0.5 + 0.5) * size.width
                    + (isSnow ? sin(time * 0.4 + seed) * 25 : sin(time * 0.2 + seed * 3.1) * 4)
                let y = ((time * speed + seed * 7.13).truncatingRemainder(dividingBy: 1.3)) * size.height - size.height * 0.15

                if isSnow {
                    let sz = 2.0 + sin(seed * 3.7) * 2.0
                    let op = 0.25 + sin(seed * 2.1 + time * 0.5) * 0.15
                    context.fill(
                        Circle().path(in: CGRect(x: x, y: y, width: sz, height: sz)),
                        with: .color(.white.opacity(op))
                    )
                } else {
                    let len = 10.0 + sin(seed * 5.3) * 5.0
                    let op = 0.12 + sin(seed * 1.7) * 0.08
                    var path = Path()
                    path.move(to: CGPoint(x: x, y: y))
                    path.addLine(to: CGPoint(x: x - 0.5, y: y + len))
                    context.stroke(path, with: .color(.white.opacity(op)), lineWidth: 0.8)
                }
            }
        }
    }
}
