import SwiftUI

struct CityPager: View {
    @EnvironmentObject var viewModel: DemoWeatherViewModel
    var body: some View {
        TabView(selection: $viewModel.selectedCityIndex) {
            ForEach(Array(viewModel.cities.enumerated()), id: \.element.id) { index, city in
                CityPage(city: city)
                    .tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: viewModel.selectedCityIndex)
    }
}