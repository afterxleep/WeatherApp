import SwiftUI
import OSLog

struct CitySearchView: View {
    @EnvironmentObject var weatherVM: WeatherViewModel
    @StateObject private var searchVM = CitySearchViewModel()
    @Environment(\.dismiss) private var dismiss

    private let log = AppLogger.ui

    var body: some View {
        ZStack {
            // Animated background
            MeshGradient(
                width: 3, height: 3,
                points: [
                    [0.0, 0.0], [0.5, 0.0], [1.0, 0.0],
                    [0.0, 0.5], [0.5, 0.5], [1.0, 0.5],
                    [0.0, 1.0], [0.5, 1.0], [1.0, 1.0]
                ],
                colors: [
                    Color(red: 0.04, green: 0.04, blue: 0.12),
                    Color(red: 0.06, green: 0.05, blue: 0.16),
                    Color(red: 0.08, green: 0.06, blue: 0.20),
                    Color(red: 0.05, green: 0.04, blue: 0.14),
                    Color(red: 0.08, green: 0.06, blue: 0.20),
                    Color(red: 0.12, green: 0.08, blue: 0.26),
                    Color(red: 0.06, green: 0.05, blue: 0.16),
                    Color(red: 0.10, green: 0.08, blue: 0.24),
                    Color(red: 0.14, green: 0.10, blue: 0.30)
                ]
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Weather")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .accessibilityIdentifier("citySearch.title")
                    Spacer()
                    Button {
                        log.info("Tap: close search")
                        weatherVM.setShowSearch(false, source: "searchCloseButton")
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white.opacity(0.6))
                            .frame(width: 30, height: 30)
                            .glassEffect(.regular.interactive(), in: .circle)
                    }
                    .accessibilityIdentifier("citySearch.closeButton")
                    .accessibilityLabel("Close city search")
                }
                .padding(.horizontal, 20)
                .padding(.top, 60)
                .padding(.bottom, 16)

                // Search bar
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(.white.opacity(0.4))
                    TextField("Search for a city", text: $searchVM.searchText)
                        .font(.system(size: 17, weight: .regular, design: .rounded))
                        .foregroundStyle(.white)
                        .autocorrectionDisabled()
                        .onChange(of: searchVM.searchText) {
                            searchVM.search()
                        }
                        .accessibilityIdentifier("citySearch.searchField")
                    if !searchVM.searchText.isEmpty {
                        Button {
                            log.info("Tap: clear search text")
                            searchVM.clear()
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 18))
                                .foregroundStyle(.white.opacity(0.35))
                        }
                        .accessibilityIdentifier("citySearch.clearSearchButton")
                        .accessibilityLabel("Clear search")
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .padding(.horizontal, 20)
                .padding(.bottom, 16)

                if searchVM.isSearching {
                    Spacer()
                    ProgressView()
                        .tint(.white)
                        .accessibilityIdentifier("citySearch.loadingIndicator")
                    Spacer()
                } else if !searchVM.results.isEmpty {
                    ScrollView {
                        LazyVStack(spacing: 10) {
                            ForEach(searchVM.results) { result in
                                let alreadyAdded = weatherVM.cities.contains(where: {
                                    $0.name == result.name && $0.country == (result.countryCode ?? result.country ?? "")
                                })
                                Button {
                                    log.info("Tap: add search result '\(result.name, privacy: .public)' country=\(result.countryCode ?? result.country ?? "-", privacy: .public)")
                                    withAnimation(.spring(response: 0.35)) {
                                        weatherVM.addCity(result.toCity())
                                        weatherVM.setShowSearch(false, source: "searchResultTap")
                                        dismiss()
                                    }
                                } label: {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(result.name)
                                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                                .foregroundStyle(.white)
                                                .accessibilityIdentifier("citySearch.result.name.\(result.id)")
                                            Text(result.displayName)
                                                .font(.system(size: 13, weight: .regular, design: .rounded))
                                                .foregroundStyle(.white.opacity(0.45))
                                                .accessibilityIdentifier("citySearch.result.displayName.\(result.id)")
                                        }
                                        Spacer()
                                        if alreadyAdded {
                                            Image(systemName: "checkmark.circle.fill")
                                                .font(.system(size: 22))
                                                .foregroundStyle(.green.opacity(0.6))
                                                .accessibilityIdentifier("citySearch.result.status.\(result.id)")
                                        } else {
                                            Image(systemName: "plus.circle.fill")
                                                .font(.system(size: 22))
                                                .foregroundStyle(.white.opacity(0.3))
                                                .accessibilityIdentifier("citySearch.result.status.\(result.id)")
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 14)
                                    .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                }
                                .accessibilityIdentifier("citySearch.resultRow.\(result.id)")
                                .accessibilityLabel(result.displayName)
                                .accessibilityValue(alreadyAdded ? "Already added" : "Not added")
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .accessibilityIdentifier("citySearch.resultsList")
                } else if searchVM.searchText.count >= 2 {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 36, weight: .light))
                            .foregroundStyle(.white.opacity(0.2))
                        Text("No results found")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.3))
                            .accessibilityIdentifier("citySearch.noResultsText")
                    }
                    .accessibilityIdentifier("citySearch.noResultsState")
                    Spacer()
                } else {
                    // Saved cities
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(Array(weatherVM.cities.enumerated()), id: \.element.id) { index, city in
                                ZStack(alignment: .topTrailing) {
                                    SavedCityCard(
                                        city: city,
                                        data: weatherVM.weatherData[city.id],
                                        useCelsius: weatherVM.useCelsius
                                    )
                                    .onTapGesture {
                                        log.info("Tap: saved city '\(city.name, privacy: .public)' index=\(index, privacy: .public)")
                                        weatherVM.setSelectedCityIndex(index, source: "savedList")
                                        weatherVM.setShowSearch(false, source: "savedListTap")
                                        dismiss()
                                    }

                                    if weatherVM.cities.count > 1 {
                                        Button(role: .destructive) {
                                            log.info("Tap: delete city '\(city.name, privacy: .public)' index=\(index, privacy: .public)")
                                            withAnimation { weatherVM.removeCity(at: index) }
                                        } label: {
                                            Image(systemName: "trash")
                                                .font(.system(size: 15, weight: .semibold))
                                                .foregroundStyle(.white.opacity(0.75))
                                                .frame(width: 44, height: 44)
                                                .glassEffect(.regular.interactive(), in: .circle)
                                        }
                                        .buttonStyle(.plain)
                                        .padding(.top, 12)
                                        .padding(.trailing, 12)
                                        .accessibilityIdentifier("citySearch.savedCity.deleteButton.\(city.id.uuidString)")
                                        .accessibilityLabel("Remove \(city.name)")
                                    }
                                }
                                .contextMenu {
                                    if weatherVM.cities.count > 1 {
                                        Button(role: .destructive) {
                                            log.info("Tap: delete city '\(city.name, privacy: .public)' index=\(index, privacy: .public)")
                                            withAnimation { weatherVM.removeCity(at: index) }
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                        .accessibilityIdentifier("citySearch.savedCity.delete.\(city.id.uuidString)")
                                    }
                                }
                                .accessibilityIdentifier("citySearch.savedCityRow.\(city.id.uuidString)")
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .accessibilityIdentifier("citySearch.savedCitiesList")
                }

                Spacer(minLength: 0)
            }
        }
    }
}

struct SavedCityCard: View {
    let city: City
    let data: CityWeatherData?
    let useCelsius: Bool

    var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 6) {
                Text(city.name)
                    .font(.system(size: 26, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .accessibilityIdentifier("citySearch.savedCity.name.\(city.id.uuidString)")

                if let data {
                    Text(data.currentCondition)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.55))
                        .accessibilityIdentifier("citySearch.savedCity.condition.\(city.id.uuidString)")
                }

                if let data {
                    HStack(spacing: 8) {
                        Label(data.highTemp(useCelsius: useCelsius), systemImage: "arrow.up")
                        Label(data.lowTemp(useCelsius: useCelsius), systemImage: "arrow.down")
                    }
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.4))
                    .labelStyle(.titleAndIcon)
                    .accessibilityIdentifier("citySearch.savedCity.highLow.\(city.id.uuidString)")
                }
            }

            Spacer()

            if let data {
                VStack(alignment: .trailing, spacing: 4) {
                    // Weather icon
                    Image(systemName: WeatherIcon.sfSymbol(for: data.weatherCode, isNight: !data.isDay))
                        .font(.system(size: 28))
                        .symbolRenderingMode(.multicolor)
                        .accessibilityIdentifier("citySearch.savedCity.icon.\(city.id.uuidString)")

                    Text(data.currentTemp(useCelsius: useCelsius))
                        .font(.system(size: 48, weight: .thin, design: .rounded))
                        .foregroundStyle(.white)
                        .accessibilityIdentifier("citySearch.savedCity.temperature.\(city.id.uuidString)")
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 18)
        .background {
            ZStack {
                // Weather-matched gradient per city
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: cardGradient,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                // Subtle inner glow
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [.white.opacity(0.15), .white.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("citySearch.savedCity.card.\(city.id.uuidString)")
    }

    private var cardGradient: [Color] {
        let code = data?.weatherCode ?? 0
        let night = !(data?.isDay ?? true)

        if night {
            return [Color(red: 0.08, green: 0.08, blue: 0.22), Color(red: 0.14, green: 0.12, blue: 0.32)]
        }

        switch code {
        case 0, 1: // Clear
            return [Color(red: 0.15, green: 0.42, blue: 0.85), Color(red: 0.35, green: 0.62, blue: 0.96)]
        case 2: // Partly cloudy
            return [Color(red: 0.28, green: 0.48, blue: 0.76), Color(red: 0.46, green: 0.64, blue: 0.88)]
        case 3: // Overcast
            return [Color(red: 0.38, green: 0.42, blue: 0.50), Color(red: 0.50, green: 0.54, blue: 0.62)]
        case 45, 48: // Fog
            return [Color(red: 0.48, green: 0.52, blue: 0.58), Color(red: 0.60, green: 0.64, blue: 0.70)]
        case 51...67, 80...82: // Rain
            return [Color(red: 0.18, green: 0.26, blue: 0.42), Color(red: 0.30, green: 0.38, blue: 0.54)]
        case 71...77, 85, 86: // Snow
            return [Color(red: 0.54, green: 0.60, blue: 0.72), Color(red: 0.68, green: 0.74, blue: 0.86)]
        case 95, 96, 99: // Storm
            return [Color(red: 0.14, green: 0.12, blue: 0.28), Color(red: 0.24, green: 0.20, blue: 0.40)]
        default:
            return [Color(red: 0.15, green: 0.42, blue: 0.85), Color(red: 0.35, green: 0.62, blue: 0.96)]
        }
    }
}
