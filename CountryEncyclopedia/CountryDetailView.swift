import SwiftUI

struct CountryDetailView: View {
    
    let country: Country
    
    @Environment(ExploreViewModel.self) private var exploreViewModel
    @Environment(CompareViewModel.self) private var compareViewModel
    
    
    @State private var showCompareToast = false
    
    var body: some View {
        ZStack(alignment: .bottom) {
            
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            
            ScrollView {
                VStack(spacing: 20) {
                    flagHeroSection
                    quickStatsRow
                    infoCard(title: "General", rows: generalRows)
                    infoCard(title: "People & Economy", rows: peopleRows)
                    if let borders = country.borders, !borders.isEmpty {
                        bordersSection(borders: borders)
                    }
                }
                .padding(.bottom, 40)
            }
            
            
            if showCompareToast {
                toastView
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(1)
            }
        }
        .navigationTitle(country.name.common)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbarItems }
    }
    
    
    private var flagHeroSection: some View {
        VStack(spacing: 12) {
            AsyncImage(url: URL(string: country.flags.png)) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                case .failure:
                    Image(systemName: "flag.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(.secondary)
                        .frame(height: 180)
                case .empty:
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemFill))
                        .frame(height: 180)
                        .overlay(ProgressView())
                @unknown default:
                    EmptyView()
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 200)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.primary.opacity(0.08), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.1), radius: 12, x: 0, y: 6)
            .padding(.horizontal, 16)
            .padding(.top, 8)
            
            
            if country.name.official != country.name.common {
                Text(country.name.official)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
        }
    }
    
    
    private var quickStatsRow: some View {
        HStack(spacing: 12) {
            quickStatCard(
                icon: "person.3.fill",
                label: "Population",
                value: country.formattedPopulation,
                color: .blue
            )
            quickStatCard(
                icon: "map.fill",
                label: "Area",
                value: country.formattedArea,
                color: .green
            )
            quickStatCard(
                icon: "building.columns.fill",
                label: "Capital",
                value: country.capitalCity,
                color: .orange
            )
        }
        .padding(.horizontal, 16)
    }
    
    private func quickStatCard(
        icon: String,
        label: String,
        value: String,
        color: Color
    ) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundStyle(color)
            
            Text(value)
                .font(.system(.caption, design: .rounded, weight: .bold))
                .foregroundStyle(.primary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
            
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(.background)
                .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 3)
        )
    }
    
    
    private func infoCard(title: String, rows: [(String, String)]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.system(.subheadline, design: .rounded, weight: .bold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 20)
                .padding(.bottom, 10)
            
            VStack(spacing: 0) {
                ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                    HStack(alignment: .top, spacing: 12) {
                        Text(row.0)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .frame(width: 110, alignment: .leading)
                        
                        Text(row.1)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.primary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    
                    
                    if index < rows.count - 1 {
                        Divider()
                            .padding(.leading, 18)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(.background)
                    .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 3)
            )
            .padding(.horizontal, 16)
        }
    }
    
    
    
    private var generalRows: [(String, String)] {
        [
            ("Region", country.region),
            ("Capital", country.capitalCity)
        ]
    }
    
    private var peopleRows: [(String, String)] {
        [
            ("Population", country.formattedPopulation),
            ("Area", country.formattedArea),
            ("Languages", country.languageList),
            ("Currencies", country.currencyList)
        ]
    }
    
    
    private func bordersSection(borders: [String]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Bordering Countries")
                .font(.system(.subheadline, design: .rounded, weight: .bold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 20)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(borders, id: \.self) { code in
                        if let borderCountry = exploreViewModel.country(for: code) {
                            NavigationLink(value: borderCountry) {
                                borderChip(country: borderCountry)
                            }
                            .buttonStyle(.plain)
                        } else {
                            // Show the code as fallback if country not found
                            Text(code)
                                .font(.caption)
                                .fontWeight(.semibold)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color(.systemFill))
                                .clipShape(Capsule())
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }
    
    private func borderChip(country: Country) -> some View {
        HStack(spacing: 6) {
            AsyncImage(url: URL(string: country.flags.png)) { phase in
                if case .success(let image) = phase {
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 22, height: 15)
                        .clipShape(RoundedRectangle(cornerRadius: 3))
                }
            }
            .frame(width: 22, height: 15)
            
            Text(country.name.common)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.background)
                .shadow(color: .black.opacity(0.07), radius: 5, x: 0, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.primary.opacity(0.07), lineWidth: 1)
        )
    }
    
    
    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        
        // Favorite button
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                exploreViewModel.toggleFavorite(for: country)
            } label: {
                Image(
                    systemName: exploreViewModel.isFavorite(country)
                    ? "heart.fill"
                    : "heart"
                )
                .foregroundStyle(
                    exploreViewModel.isFavorite(country) ? .red : .secondary
                )
                .contentTransition(.symbolEffect(.replace))
            }
        }
        
        
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                addToCompare()
            } label: {
                Image(systemName: "arrow.left.arrow.right.circle")
                    .foregroundStyle(.indigo)
            }
        }
    }
    
    
    private func addToCompare() {
        if compareViewModel.firstCountry == nil {
            compareViewModel.firstCountry = country
        } else {
            compareViewModel.secondCountry = country
        }
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            showCompareToast = true
        }
        
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation(.easeOut(duration: 0.3)) {
                showCompareToast = false
            }
        }
    }
    
    private var toastView: some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
            Text("Added to Compare")
                .font(.subheadline)
                .fontWeight(.semibold)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            Capsule()
                .fill(.regularMaterial)
                .shadow(color: .black.opacity(0.15), radius: 12, x: 0, y: 6)
        )
        .padding(.bottom, 24)
    }
}
