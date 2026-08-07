import Foundation
import SwiftUI

@MainActor
final class DemoWeatherViewModel: ObservableObject {
    @Published var cities: [WeatherKitCity] = WeatherKitCity.defaultCities
    @Published var selectedCityIndex: Int = 0
    @Published var showSearch: Bool = false
    @Published var useCelsius: Bool = false

    func toggleUnit() {
        useCelsius.toggle()
    }

    func addCity(_ city: WeatherKitCity) {
        if let existing = cities.firstIndex(where: { $0.name == city.name && $0.country == city.country }) {
            selectedCityIndex = existing
            return
        }
        cities.append(city)
        selectedCityIndex = cities.count - 1
    }

    func removeCity(at index: Int) {
        guard index < cities.count else { return }
        cities.remove(at: index)
        if selectedCityIndex >= cities.count {
            selectedCityIndex = max(0, cities.count - 1)
        }
    }
}