import Foundation
import Observation


@Observable
final class ExploreViewModel {
    
    var countries: [Country] = []
    var searchText: String = ""
    var selectedRegion: String? = nil
    var favoriteCountryCodes: Set<String> = []
    var isLoading: Bool = false
    var errorMessage: String? = nil
    
    
    var availableRegions: [String] {
        let regions = Set(countries.map { $0.region })
        return regions.sorted()
    }
    
    
    var filteredCountries: [Country] {
        countries.filter { country in
            let matchesSearch = searchText.isEmpty ||
            country.name.common.localizedCaseInsensitiveContains(searchText) ||
            (country.capital?.first?.localizedCaseInsensitiveContains(searchText) ?? false)
            
            let matchesRegion = selectedRegion == nil ||
            country.region == selectedRegion
            
            return matchesSearch && matchesRegion
        }
    }
    
    
    var favoriteCountries: [Country] {
        countries.filter { favoriteCountryCodes.contains($0.cca3) }
    }
    
    
    func fetchCountries() async {
        isLoading = true
        errorMessage = nil
        
        do {
            countries = try await CountryService.shared.fetchAllCountries()
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    
    func toggleFavorite(for country: Country) {
        if favoriteCountryCodes.contains(country.cca3) {
            favoriteCountryCodes.remove(country.cca3)
        } else {
            favoriteCountryCodes.insert(country.cca3)
        }
    }
    
    
    func isFavorite(_ country: Country) -> Bool {
        favoriteCountryCodes.contains(country.cca3)
    }
    
    
    func country(for code: String) -> Country? {
        countries.first { $0.cca3 == code }
    }
    
    func clearFilters() {
        searchText = ""
        selectedRegion = nil
    }
}
