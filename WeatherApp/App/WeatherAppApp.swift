import SwiftUI
import OSLog

@main
struct WeatherAppApp: App {
    @StateObject private var viewModel = WeatherViewModel()

    init() {
        AppLogger.app.info("WeatherApp launched")
    }

    var body: some Scene {
        WindowGroup {
            MainWeatherView()
                .environmentObject(viewModel)
                .preferredColorScheme(.dark)
                .onAppear { AppLogger.app.info("WindowGroup root appeared") }
        }
    }
}
