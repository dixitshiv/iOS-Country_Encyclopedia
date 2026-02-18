import Foundation
import Observation


@Observable
final class StatsViewModel {
    
    
    var countries: [Country] = []
    
    
    
    
    var mostPopulous: [Country] {
        Array(countries.sorted { $0.population > $1.population }.prefix(5))
    }
    
    
    var largestByArea: [Country] {
        Array(countries
            .filter { $0.area != nil }
            .sorted { ($0.area ?? 0) > ($1.area ?? 0) }
            .prefix(5))
    }
    
    
    var smallestByArea: [Country] {
        Array(countries
            .filter { ($0.area ?? 0) > 1 }
            .sorted { ($0.area ?? 0) < ($1.area ?? 0) }
            .prefix(5))
    }
    
    
    
    
    var totalWorldPopulation: String {
        let total = countries.reduce(0) { $0 + $1.population }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: total)) ?? "\(total)"
    }
    
    
    var totalCountries: Int {
        countries.count
    }
    
    
    var totalUniqueLanguages: Int {
        let allLanguages = countries.compactMap { $0.languages?.values }.flatMap { $0 }
        return Set(allLanguages).count
    }
    
    
    var totalUniqueCurrencies: Int {
        let allCurrencies = countries.compactMap { $0.currencies?.values }.flatMap { $0 }
        return Set(allCurrencies.map { $0.name }).count
    }
    
    
    var countriesByRegion: [RegionStat] {
        var regionCounts: [String: Int] = [:]
        for country in countries {
            regionCounts[country.region, default: 0] += 1
        }
        return regionCounts
            .map { RegionStat(region: $0.key, count: $0.value) }
            .sorted { $0.count > $1.count }
    }
    
    
    var mostSpokenLanguages: [LanguageStat] {
        var languageCounts: [String: Int] = [:]
        for country in countries {
            guard let languages = country.languages else { continue }
            for language in languages.values {
                languageCounts[language, default: 0] += 1
            }
        }
        return languageCounts
            .map { LanguageStat(language: $0.key, countryCount: $0.value) }
            .sorted { $0.countryCount > $1.countryCount }
            .prefix(5)
            .map { $0 }
    }
    
    
    func update(with countries: [Country]) {
        self.countries = countries
    }
}



struct RegionStat: Identifiable {
    let id = UUID()
    let region: String
    let count: Int
}

struct LanguageStat: Identifiable {
    let id = UUID()
    let language: String
    let countryCount: Int
}
