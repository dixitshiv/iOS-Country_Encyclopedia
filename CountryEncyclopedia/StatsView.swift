import SwiftUI

struct StatsView: View {
    
    @Environment(StatsViewModel.self) private var viewModel
    @Environment(ExploreViewModel.self) private var exploreViewModel
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                if exploreViewModel.isLoading {
                    loadingView
                } else if viewModel.countries.isEmpty {
                    emptyView
                } else {
                    statsList
                }
            }
            .navigationTitle("World Stats")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    
    private var statsList: some View {
        ScrollView {
            VStack(spacing: 20) {
                globalSummarySection
                regionBreakdownSection
                mostPopulousSection
                largestByAreaSection
                smallestByAreaSection
                mostSpokenLanguagesSection
            }
            .padding(.top, 8)
            .padding(.bottom, 40)
        }
    }
    
    
    private var globalSummarySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader("🌐 Global Overview")
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                summaryCard(
                    value: "\(viewModel.totalCountries)",
                    label: "Countries",
                    icon: "flag.fill",
                    color: .indigo
                )
                summaryCard(
                    value: viewModel.totalWorldPopulation,
                    label: "World Population",
                    icon: "person.3.fill",
                    color: .blue
                )
                summaryCard(
                    value: "\(viewModel.totalUniqueLanguages)",
                    label: "Languages",
                    icon: "text.bubble.fill",
                    color: .orange
                )
                summaryCard(
                    value: "\(viewModel.totalUniqueCurrencies)",
                    label: "Currencies",
                    icon: "dollarsign.circle.fill",
                    color: .green
                )
            }
            .padding(.horizontal, 16)
        }
    }
    
    private func summaryCard(
        value: String,
        label: String,
        icon: String,
        color: Color
    ) -> some View {
        VStack(spacing: 10) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundStyle(color)
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.system(.title2, design: .rounded, weight: .black))
                    .foregroundStyle(.primary)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.background)
                .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 3)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(color.opacity(0.15), lineWidth: 1)
        )
    }
    
    
    private var regionBreakdownSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader("🗺️ Countries by Region")
            
            VStack(spacing: 0) {
                ForEach(Array(viewModel.countriesByRegion.enumerated()), id: \.element.id) { index, stat in
                    regionRow(stat: stat, total: viewModel.totalCountries)
                    
                    if index < viewModel.countriesByRegion.count - 1 {
                        Divider().padding(.leading, 18)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.background)
                    .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 3)
            )
            .padding(.horizontal, 16)
        }
    }
    
    private func regionRow(stat: RegionStat, total: Int) -> some View {
        let percentage = total > 0 ? Double(stat.count) / Double(total) : 0
        
        return VStack(spacing: 6) {
            HStack {
                Circle()
                    .fill(regionColor(for: stat.region))
                    .frame(width: 10, height: 10)
                
                Text(stat.region)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Text("\(stat.count) countries")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                Text(String(format: "%.0f%%", percentage * 100))
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(regionColor(for: stat.region))
                    .frame(width: 36, alignment: .trailing)
            }
            
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(regionColor(for: stat.region).opacity(0.12))
                        .frame(height: 6)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(regionColor(for: stat.region))
                        .frame(width: geo.size.width * percentage, height: 6)
                }
            }
            .frame(height: 6)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
    }
    
    
    private var mostPopulousSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader("👥 Most Populous Countries")
            
            rankedCountryList(
                countries: viewModel.mostPopulous,
                valueKeyPath: \.formattedPopulation,
                color: .blue
            )
        }
    }
    
    
    private var largestByAreaSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader("📐 Largest by Area")
            
            rankedCountryList(
                countries: viewModel.largestByArea,
                valueKeyPath: \.formattedArea,
                color: .green
            )
        }
    }
    
    
    private var smallestByAreaSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader("🔬 Smallest Nations")
            
            rankedCountryList(
                countries: viewModel.smallestByArea,
                valueKeyPath: \.formattedArea,
                color: .orange
            )
        }
    }
    
    
    private func rankedCountryList(
        countries: [Country],
        valueKeyPath: KeyPath<Country, String>,
        color: Color
    ) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(countries.enumerated()), id: \.element.id) { index, country in
                NavigationLink(value: country) {
                    HStack(spacing: 14) {
                        
                        
                        ZStack {
                            Circle()
                                .fill(index == 0 ? color : color.opacity(0.12))
                                .frame(width: 32, height: 32)
                            Text("\(index + 1)")
                                .font(.system(.caption, design: .rounded, weight: .black))
                                .foregroundStyle(index == 0 ? .white : color)
                        }
                        
                        
                        AsyncImage(url: URL(string: country.flags.png)) { phase in
                            if case .success(let image) = phase {
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            } else {
                                Color(.systemFill)
                            }
                        }
                        .frame(width: 36, height: 24)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                        
                        
                        Text(country.name.common)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                        
                        Spacer()
                        
                        
                        Text(country[keyPath: valueKeyPath])
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
                .buttonStyle(.plain)
                
                if index < countries.count - 1 {
                    Divider().padding(.leading, 62)
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.background)
                .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 3)
        )
        .padding(.horizontal, 16)
        
        .navigationDestination(for: Country.self) { country in
            CountryDetailView(country: country)
        }
    }
    
    
    private var mostSpokenLanguagesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader("🗣️ Most Widely Spoken Languages")
            
            VStack(spacing: 0) {
                ForEach(Array(viewModel.mostSpokenLanguages.enumerated()), id: \.element.id) { index, stat in
                    languageRow(stat: stat, index: index)
                    
                    if index < viewModel.mostSpokenLanguages.count - 1 {
                        Divider().padding(.leading, 18)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.background)
                    .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 3)
            )
            .padding(.horizontal, 16)
        }
    }
    
    private func languageRow(stat: LanguageStat, index: Int) -> some View {
        let maxCount = viewModel.mostSpokenLanguages.first?.countryCount ?? 1
        let percentage = Double(stat.countryCount) / Double(maxCount)
        let colors: [Color] = [.indigo, .purple, .pink, .orange, .teal]
        let color = colors[index % colors.count]
        
        return VStack(spacing: 6) {
            HStack {
                Text(stat.language)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text("\(stat.countryCount) countries")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color.opacity(0.12))
                        .frame(height: 6)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: geo.size.width * percentage, height: 6)
                }
            }
            .frame(height: 6)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
    }
    
    
    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(.subheadline, design: .rounded, weight: .bold))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 20)
    }
    
    
    private func regionColor(for region: String) -> Color {
        switch region {
        case "Africa":   return .orange
        case "Americas": return .green
        case "Asia":     return .red
        case "Europe":   return .blue
        case "Oceania":  return .purple
        default:         return .gray
        }
    }
    
    
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.3)
            Text("Crunching the numbers...")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
    
    
    private var emptyView: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 56))
                .foregroundStyle(.indigo.opacity(0.4))
            
            Text("No Data Yet")
                .font(.title3)
                .fontWeight(.semibold)
            
            Text("Head to the Explore tab to load countries first.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}
