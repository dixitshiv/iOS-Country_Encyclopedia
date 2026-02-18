import SwiftUI

struct ExploreView: View {
    
    @Environment(ExploreViewModel.self) private var viewModel
    
    
    @State private var showRegionFilter = false
    
    var body: some View {
        
        @Bindable var vm = viewModel
        
        NavigationStack {
            ZStack {
                
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                
                Group {
                    if viewModel.isLoading {
                        loadingView
                    } else if let error = viewModel.errorMessage {
                        errorView(message: error)
                    } else {
                        countryList
                    }
                }
            }
            .navigationTitle("Explore")
            .navigationBarTitleDisplayMode(.large)
            .searchable(
                text: $vm.searchText,
                prompt: "Search countries or capitals..."
            )
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    filterButton
                }
            }
            .confirmationDialog(
                "Filter by Region",
                isPresented: $showRegionFilter,
                titleVisibility: .visible
            ) {
                
                Button("All Regions") {
                    viewModel.selectedRegion = nil
                }
                
                ForEach(viewModel.availableRegions, id: \.self) { region in
                    Button(region) {
                        viewModel.selectedRegion = region
                    }
                }
                Button("Cancel", role: .cancel) {}
            }
            .task {
                
                if viewModel.countries.isEmpty {
                    await viewModel.fetchCountries()
                }
            }
        }
    }
    
    
    private var countryList: some View {
        ScrollView {
            LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                
                
                if !viewModel.favoriteCountries.isEmpty && viewModel.searchText.isEmpty {
                    Section {
                        ForEach(viewModel.favoriteCountries) { country in
                            NavigationLink(value: country) {
                                CountryRowView(
                                    country: country,
                                    isFavorite: true,
                                    onFavoriteTap: {
                                        viewModel.toggleFavorite(for: country)
                                    }
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    } header: {
                        sectionHeader(title: "❤️ Favorites", count: viewModel.favoriteCountries.count)
                    }
                }
                
                
                Section {
                    ForEach(viewModel.filteredCountries) { country in
                        NavigationLink(value: country) {
                            CountryRowView(
                                country: country,
                                isFavorite: viewModel.isFavorite(country),
                                onFavoriteTap: {
                                    viewModel.toggleFavorite(for: country)
                                }
                            )
                        }
                        .buttonStyle(.plain)
                    }
                } header: {
                    sectionHeader(
                        title: viewModel.selectedRegion ?? "🌍 All Countries",
                        count: viewModel.filteredCountries.count
                    )
                }
            }
            .padding(.bottom, 20)
        }
        .navigationDestination(for: Country.self) { country in
            CountryDetailView(country: country)
        }
    }
    
    
    private func sectionHeader(title: String, count: Int) -> some View {
        HStack {
            Text(title)
                .font(.system(.subheadline, design: .rounded, weight: .bold))
                .foregroundStyle(.secondary)
            Spacer()
            Text("\(count)")
                .font(.caption)
                .fontWeight(.semibold)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(Color.secondary.opacity(0.15))
                .clipShape(Capsule())
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background(Color(.systemGroupedBackground))
    }
    
    
    private var filterButton: some View {
        Button {
            showRegionFilter = true
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "line.3.horizontal.decrease.circle.fill")
                if let region = viewModel.selectedRegion {
                    Text(region)
                        .font(.caption)
                        .fontWeight(.semibold)
                }
            }
            .foregroundStyle(viewModel.selectedRegion != nil ? .indigo : .secondary)
        }
    }
    
    
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.3)
            Text("Loading countries...")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
    
    
    private func errorView(message: String) -> some View {
        VStack(spacing: 20) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 50))
                .foregroundStyle(.secondary)
            
            Text("Something went wrong")
                .font(.title3)
                .fontWeight(.semibold)
            
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button("Try Again") {
                Task { await viewModel.fetchCountries() }
            }
            .buttonStyle(.borderedProminent)
            .tint(.indigo)
        }
    }
}
