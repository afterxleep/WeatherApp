import SwiftUI

struct DemoMainView: View {
    @StateObject private var viewModel = DemoWeatherViewModel()

    var body: some View {
        ZStack {
            Color(red: 0.1, green: 0.15, blue: 0.3).ignoresSafeArea()

            VStack(spacing: 0) {
                CityPager()
                    .environmentObject(viewModel)

                BottomBar()
                    .environmentObject(viewModel)
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $viewModel.showSearch) {
            CityListSheet()
                .environmentObject(viewModel)
        }
    }
}