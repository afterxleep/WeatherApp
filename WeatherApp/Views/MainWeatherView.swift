import SwiftUI
import OSLog

struct MainWeatherView: View {
    @EnvironmentObject var viewModel: WeatherViewModel
    @Environment(\.horizontalSizeClass) private var hSizeClass

    private let log = AppLogger.ui

    var body: some View {
        GeometryReader { geo in
            let isRegular = hSizeClass == .regular
            let isLandscape = geo.size.width > geo.size.height
            let useSidePanel = isRegular && isLandscape

            Group {
                if useSidePanel {
                    iPadLandscapeLayout
                } else {
                    compactLayout
                }
            }
            .accessibilityIdentifier(useSidePanel ? "main.ipadLandscape" : "main.compact")
            .onAppear {
                log.info("MainWeatherView appeared size=\(Int(geo.size.width), privacy: .public)x\(Int(geo.size.height), privacy: .public) layout=\(useSidePanel ? "iPadLandscape" : "compact", privacy: .public)")
            }
            .onChange(of: useSidePanel) { _, newValue in
                log.info("Layout switched -> \(newValue ? "iPadLandscape" : "compact", privacy: .public)")
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Compact (iPhone / iPad portrait)

    private var compactLayout: some View {
        CompactWeatherLayout()
            .environmentObject(viewModel)
            .accessibilityIdentifier("main.compactLayout")
    }

    // MARK: - iPad Landscape (sidebar + detail)

    private var iPadLandscapeLayout: some View {
        iPadSidePanelLayout()
            .environmentObject(viewModel)
            .accessibilityIdentifier("main.ipadSidePanelLayout")
    }
}

// MARK: - Compact layout (same as the original iPhone layout)

struct CompactWeatherLayout: View {
    @EnvironmentObject var viewModel: WeatherViewModel
    private let log = AppLogger.ui

    private var currentData: CityWeatherData? {
        guard viewModel.selectedCityIndex < viewModel.cities.count else { return nil }
        let city = viewModel.cities[viewModel.selectedCityIndex]
        return viewModel.weatherData[city.id]
    }

    var body: some View {
        cityContent
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                WeatherBackground(
                    weatherCode: currentData?.weatherCode ?? 0,
                    isNight: !(currentData?.isDay ?? true)
                )
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.8), value: viewModel.selectedCityIndex)
            }
            .background {
                WeatherSceneView(
                    weatherCode: currentData?.weatherCode ?? 0,
                    isNight: !(currentData?.isDay ?? true)
                )
                .ignoresSafeArea()
                .allowsHitTesting(false)
            }
            .overlay(alignment: .bottom) {
                toolbar
            }
            .simultaneousGesture(swipeGesture)
            .fullScreenCover(isPresented: $viewModel.showSearch) {
                CitySearchView()
                    .environmentObject(viewModel)
            }
    }

    @ViewBuilder
    private var cityContent: some View {
        if let city = viewModel.cities[safe: viewModel.selectedCityIndex],
           let data = viewModel.weatherData[city.id] {
            CityContentView(data: data, useCelsius: viewModel.useCelsius)
                .environmentObject(viewModel)
                .id(city.id)
                .transition(.opacity)
        } else if let city = viewModel.cities[safe: viewModel.selectedCityIndex] {
            let data = CityWeatherData(id: city.id, city: city, isLoading: true)
            CityContentView(data: data, useCelsius: viewModel.useCelsius)
                .environmentObject(viewModel)
        } else {
            Color.clear
        }
    }

    private var toolbar: some View {
        HStack(spacing: 16) {
            Button {
                log.info("Tap: unit toggle (compact toolbar)")
                withAnimation(.spring(response: 0.3)) {
                    viewModel.toggleUnit()
                }
            } label: {
                Text(viewModel.useCelsius ? "°C" : "°F")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(width: 32, height: 32)
                    .background(.ultraThinMaterial.opacity(0.6), in: .circle)
            }
            .accessibilityIdentifier("main.compact.unitToggle")
            .accessibilityLabel("Temperature unit")
            .accessibilityValue(viewModel.useCelsius ? "Celsius" : "Fahrenheit")

            Spacer()

            HStack(spacing: 8) {
                ForEach(0..<viewModel.cities.count, id: \.self) { index in
                    Circle()
                        .fill(.white.opacity(index == viewModel.selectedCityIndex ? 0.95 : 0.3))
                        .frame(
                            width: index == viewModel.selectedCityIndex ? 8 : 6,
                            height: index == viewModel.selectedCityIndex ? 8 : 6
                        )
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: viewModel.selectedCityIndex)
                        .accessibilityIdentifier("main.compact.pageIndicator.\(index)")
                        .accessibilityLabel("City page \(index + 1)")
                        .accessibilityValue(index == viewModel.selectedCityIndex ? "Selected" : "Not selected")
                }
            }
            .accessibilityIdentifier("main.compact.pageIndicators")

            Spacer()

            Button {
                log.info("Tap: open search (compact toolbar)")
                viewModel.setShowSearch(true, source: "compactToolbar")
            } label: {
                Image(systemName: "list.bullet")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 32, height: 32)
                    .background(.ultraThinMaterial.opacity(0.6), in: .circle)
            }
            .accessibilityIdentifier("main.compact.openCitySearch")
            .accessibilityLabel("Open city search")
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial.opacity(0.4), in: .capsule)
        .padding(.horizontal, 24)
        .padding(.bottom, 12)
        .accessibilityIdentifier("main.compact.toolbar")
    }

    private var swipeGesture: some Gesture {
        DragGesture(minimumDistance: 30)
            .onEnded { value in
                AppLogger.gesture.debug("Swipe ended dx=\(Int(value.translation.width), privacy: .public) dy=\(Int(value.translation.height), privacy: .public)")
                guard abs(value.translation.width) > abs(value.translation.height) else { return }
                let threshold: CGFloat = 50
                withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                    if value.translation.width < -threshold && viewModel.selectedCityIndex < viewModel.cities.count - 1 {
                        AppLogger.gesture.info("Swipe: next city")
                        viewModel.setSelectedCityIndex(viewModel.selectedCityIndex + 1, source: "swipe")
                    } else if value.translation.width > threshold && viewModel.selectedCityIndex > 0 {
                        AppLogger.gesture.info("Swipe: previous city")
                        viewModel.setSelectedCityIndex(viewModel.selectedCityIndex - 1, source: "swipe")
                    }
                }
            }
    }
}

// MARK: - iPad landscape layout (sidebar + detail)

struct iPadSidePanelLayout: View {
    @EnvironmentObject var viewModel: WeatherViewModel
    private let log = AppLogger.ui

    private var currentData: CityWeatherData? {
        guard viewModel.selectedCityIndex < viewModel.cities.count else { return nil }
        let city = viewModel.cities[viewModel.selectedCityIndex]
        return viewModel.weatherData[city.id]
    }

    var body: some View {
        HStack(spacing: 0) {
            sidePanel
                .frame(width: 340)

            detailPanel
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background {
            WeatherBackground(
                weatherCode: currentData?.weatherCode ?? 0,
                isNight: !(currentData?.isDay ?? true)
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.8), value: viewModel.selectedCityIndex)
        }
        .background {
            WeatherSceneView(
                weatherCode: currentData?.weatherCode ?? 0,
                isNight: !(currentData?.isDay ?? true)
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)
        }
        .fullScreenCover(isPresented: $viewModel.showSearch) {
            CitySearchView()
                .environmentObject(viewModel)
        }
    }

    // MARK: Side panel

    private var sidePanel: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Weather")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .accessibilityIdentifier("main.sidebar.title")
                Spacer()
                Button {
                    log.info("Tap: unit toggle (sidebar)")
                    withAnimation(.spring(response: 0.3)) {
                        viewModel.toggleUnit()
                    }
                } label: {
                    Text(viewModel.useCelsius ? "°C" : "°F")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(width: 32, height: 32)
                        .background(.ultraThinMaterial.opacity(0.6), in: .circle)
                }
                .accessibilityIdentifier("main.sidebar.unitToggle")
                .accessibilityLabel("Temperature unit")
                .accessibilityValue(viewModel.useCelsius ? "Celsius" : "Fahrenheit")
                Button {
                    log.info("Tap: open search (sidebar)")
                    viewModel.setShowSearch(true, source: "sidebar")
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 32, height: 32)
                        .background(.ultraThinMaterial.opacity(0.6), in: .circle)
                }
                .accessibilityIdentifier("main.sidebar.openCitySearch")
                .accessibilityLabel("Open city search")
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .padding(.bottom, 12)

            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(Array(viewModel.cities.enumerated()), id: \.element.id) { index, city in
                        SidebarCityRow(
                            city: city,
                            data: viewModel.weatherData[city.id],
                            useCelsius: viewModel.useCelsius,
                            isSelected: index == viewModel.selectedCityIndex
                        )
                        .onTapGesture {
                            log.info("Tap: sidebar city row '\(city.name, privacy: .public)' index=\(index, privacy: .public)")
                            withAnimation(.spring(response: 0.3)) {
                                viewModel.setSelectedCityIndex(index, source: "sidebar")
                            }
                        }
                        .contextMenu {
                            if viewModel.cities.count > 1 {
                                Button(role: .destructive) {
                                    log.info("Tap: sidebar delete city '\(city.name, privacy: .public)' at index=\(index, privacy: .public)")
                                    withAnimation { viewModel.removeCity(at: index) }
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                .accessibilityIdentifier("main.sidebar.deleteCity.\(city.id.uuidString)")
                            }
                        }
                        .accessibilityIdentifier("main.sidebar.cityRow.\(city.id.uuidString)")
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
            .accessibilityIdentifier("main.sidebar.cityList")

            Spacer(minLength: 0)

            Text("Data from Open-Meteo")
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.25))
                .padding(.bottom, 16)
                .accessibilityIdentifier("main.sidebar.attribution")
        }
        .background(.ultraThinMaterial.opacity(0.4))
        .accessibilityIdentifier("main.sidebar")
        .overlay(alignment: .trailing) {
            Rectangle()
                .fill(.white.opacity(0.08))
                .frame(width: 1)
                .ignoresSafeArea()
        }
    }

    // MARK: Detail

    @ViewBuilder
    private var detailPanel: some View {
        if let city = viewModel.cities[safe: viewModel.selectedCityIndex],
           let data = viewModel.weatherData[city.id] {
            CityContentView(data: data, useCelsius: viewModel.useCelsius)
                .environmentObject(viewModel)
                .id(city.id)
                .transition(.opacity)
        } else if let city = viewModel.cities[safe: viewModel.selectedCityIndex] {
            let data = CityWeatherData(id: city.id, city: city, isLoading: true)
            CityContentView(data: data, useCelsius: viewModel.useCelsius)
                .environmentObject(viewModel)
        } else {
            Color.clear
        }
    }
}

// MARK: - Sidebar row

struct SidebarCityRow: View {
    let city: City
    let data: CityWeatherData?
    let useCelsius: Bool
    let isSelected: Bool

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(city.name)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .accessibilityIdentifier("main.sidebar.cityRow.name.\(city.id.uuidString)")
                if let data {
                    Text(data.currentCondition)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.55))
                        .lineLimit(1)
                        .accessibilityIdentifier("main.sidebar.cityRow.condition.\(city.id.uuidString)")
                }
            }
            Spacer(minLength: 8)
            if let data {
                HStack(spacing: 8) {
                    Image(systemName: WeatherIcon.sfSymbol(for: data.weatherCode, isNight: !data.isDay))
                        .font(.system(size: 18))
                        .symbolRenderingMode(.multicolor)
                        .accessibilityIdentifier("main.sidebar.cityRow.icon.\(city.id.uuidString)")
                    Text(data.currentTemp(useCelsius: useCelsius))
                        .font(.system(size: 28, weight: .thin, design: .rounded))
                        .foregroundStyle(.white)
                        .accessibilityIdentifier("main.sidebar.cityRow.temperature.\(city.id.uuidString)")
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.white.opacity(isSelected ? 0.18 : 0.06))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(.white.opacity(isSelected ? 0.35 : 0.08), lineWidth: 1)
        }
        .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("main.sidebar.cityRow.card.\(city.id.uuidString)")
        .accessibilityValue(isSelected ? "Selected" : "Not selected")
    }
}

extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
