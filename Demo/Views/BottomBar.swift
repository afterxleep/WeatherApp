import SwiftUI

struct BottomBar: View {
    @EnvironmentObject var viewModel: DemoWeatherViewModel

    var body: some View {
        HStack(spacing: 16) {
            Button {
                withAnimation(.spring(response: 0.3)) { viewModel.toggleUnit() }
            } label: {
                Text(viewModel.useCelsius ? "°C" : "°F")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(width: 32, height: 32)
                    .background(.ultraThinMaterial.opacity(0.6), in: .circle)
            }

            Spacer()

            HStack(spacing: 8) {
                ForEach(0..<viewModel.cities.count, id: \.self) { index in
                    Circle()
                        .fill(.white.opacity(index == viewModel.selectedCityIndex ? 0.95 : 0.3))
                        .frame(width: index == viewModel.selectedCityIndex ? 8 : 6,
                               height: index == viewModel.selectedCityIndex ? 8 : 6)
                }
            }

            Spacer()

            Button {
                viewModel.showSearch = true
            } label: {
                Image(systemName: "list.bullet")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 32, height: 32)
                    .background(.ultraThinMaterial.opacity(0.6), in: .circle)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial.opacity(0.4), in: .capsule)
        .padding(.horizontal, 24)
        .padding(.bottom, 12)
    }
}