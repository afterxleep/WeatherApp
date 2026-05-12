import SwiftUI
import SpriteKit

/// Professional weather particle effects using SpriteKit
struct WeatherSceneView: View {
    let weatherCode: Int
    let isNight: Bool

    var body: some View {
        Group {
            if shouldShowParticles {
                SpriteView(scene: makeScene(), options: [.allowsTransparency])
                    .allowsHitTesting(false)
            }
        }
    }

    private var shouldShowParticles: Bool {
        switch weatherCode {
        case 51...67, 80...82: return true  // Rain/drizzle
        case 71...77, 85, 86: return true   // Snow
        case 95, 96, 99: return true        // Thunderstorm
        default: return false
        }
    }

    private func makeScene() -> SKScene {
        let scene = WeatherParticleScene(weatherCode: weatherCode)
        scene.backgroundColor = .clear
        scene.scaleMode = .resizeFill
        return scene
    }
}

class WeatherParticleScene: SKScene {
    let weatherCode: Int

    init(weatherCode: Int) {
        self.weatherCode = weatherCode
        super.init(size: CGSize(width: 400, height: 900))
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMove(to view: SKView) {
        view.allowsTransparency = true
        backgroundColor = .clear

        switch weatherCode {
        case 51...57: // Drizzle
            addRain(intensity: 0.3)
        case 61, 80: // Light rain
            addRain(intensity: 0.5)
        case 63, 81: // Moderate rain
            addRain(intensity: 0.8)
        case 65, 82: // Heavy rain
            addRain(intensity: 1.0)
        case 66, 67: // Freezing rain
            addRain(intensity: 0.6)
        case 71: // Light snow
            addSnow(intensity: 0.4)
        case 73, 85: // Moderate snow
            addSnow(intensity: 0.7)
        case 75, 77, 86: // Heavy snow
            addSnow(intensity: 1.0)
        case 95, 96, 99: // Thunderstorm
            addRain(intensity: 1.0)
            addLightning()
        default:
            break
        }
    }

    private func addRain(intensity: CGFloat) {
        let emitter = SKEmitterNode()
        emitter.particleTexture = SKTexture(imageNamed: "spark") // fallback to shape
        emitter.particleBirthRate = 80 * intensity
        emitter.particleLifetime = 1.5
        emitter.particleLifetimeRange = 0.5
        emitter.particleSpeed = 600 * intensity
        emitter.particleSpeedRange = 100
        emitter.emissionAngle = -.pi / 2 - 0.15 // slightly angled
        emitter.emissionAngleRange = 0.05
        emitter.particleScale = 0.02
        emitter.particleScaleRange = 0.01
        emitter.particleAlpha = 0.25 * intensity
        emitter.particleAlphaRange = 0.1
        emitter.particleColor = .white
        emitter.particleColorBlendFactor = 1.0
        emitter.position = CGPoint(x: size.width / 2, y: size.height + 20)
        emitter.particlePositionRange = CGVector(dx: size.width * 1.5, dy: 0)

        // Create a small raindrop shape
        let rainShape = SKShapeNode(rectOf: CGSize(width: 1.5, height: 8 + 4 * intensity), cornerRadius: 0.75)
        rainShape.fillColor = .white
        rainShape.strokeColor = .clear
        let texture = view?.texture(from: rainShape)
        emitter.particleTexture = texture

        addChild(emitter)
    }

    private func addSnow(intensity: CGFloat) {
        let emitter = SKEmitterNode()
        emitter.particleBirthRate = 40 * intensity
        emitter.particleLifetime = 6
        emitter.particleLifetimeRange = 2
        emitter.particleSpeed = 40 + 30 * intensity
        emitter.particleSpeedRange = 20
        emitter.emissionAngle = -.pi / 2
        emitter.emissionAngleRange = 0.3
        emitter.particleScale = 0.04
        emitter.particleScaleRange = 0.03
        emitter.particleAlpha = 0.5
        emitter.particleAlphaRange = 0.2
        emitter.particleAlphaSpeed = -0.05
        emitter.particleColor = .white
        emitter.particleColorBlendFactor = 1.0
        emitter.position = CGPoint(x: size.width / 2, y: size.height + 20)
        emitter.particlePositionRange = CGVector(dx: size.width * 1.5, dy: 0)

        // Snowflake shape
        let snowShape = SKShapeNode(circleOfRadius: 3)
        snowShape.fillColor = .white
        snowShape.strokeColor = .clear
        snowShape.glowWidth = 2
        let texture = view?.texture(from: snowShape)
        emitter.particleTexture = texture

        // Drift
        let driftAction = SKAction.sequence([
            SKAction.moveBy(x: 20, y: 0, duration: 2),
            SKAction.moveBy(x: -20, y: 0, duration: 2)
        ])
        emitter.run(SKAction.repeatForever(driftAction))

        addChild(emitter)
    }

    private func addLightning() {
        let flashAction = SKAction.sequence([
            SKAction.wait(forDuration: 4, withRange: 3),
            SKAction.run { [weak self] in
                guard let self else { return }
                let flash = SKSpriteNode(color: .white, size: self.size)
                flash.position = CGPoint(x: self.size.width / 2, y: self.size.height / 2)
                flash.alpha = 0
                self.addChild(flash)

                let flashSequence = SKAction.sequence([
                    SKAction.fadeAlpha(to: 0.15, duration: 0.05),
                    SKAction.fadeAlpha(to: 0, duration: 0.05),
                    SKAction.wait(forDuration: 0.1),
                    SKAction.fadeAlpha(to: 0.08, duration: 0.03),
                    SKAction.fadeAlpha(to: 0, duration: 0.05),
                    SKAction.removeFromParent()
                ])
                flash.run(flashSequence)
            }
        ])
        run(SKAction.repeatForever(flashAction))
    }
}
