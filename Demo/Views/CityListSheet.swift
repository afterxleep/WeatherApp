import SwiftUI

struct CityListSheet: View {
    @EnvironmentObject var viewModel: DemoWeatherViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color(red: 0.06, green: 0.05, blue: 0.16).ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Text("Weather")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white.opacity(0.6))
                            .frame(width: 30, height: 30)
                            .glassEffect(.regular.interactive(), in: .circle)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 60)
                .padding(.bottom, 16)

                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(Array(viewModel.cities.enumerated()), id: \.element.id) { index, city in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(city.name)
                                        .font(.system(size: 22, weight: .semibold, design: .rounded))
                                        .foregroundStyle(.white)
                                    Text(city.country)
                                        .font(.system(size: 14, weight: .medium, design: .rounded))
                                        .foregroundStyle(.white.opacity(0.45))
                                }
                                Spacer()
                                Text("72°")
                                    .font(.system(size: 40, weight: .thin, design: .rounded))
                                    .foregroundStyle(.white)
                            }
                            .padding(18)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                            .onTapGesture {
                                viewModel.selectedCityIndex = index
                                dismiss()
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
    }
}