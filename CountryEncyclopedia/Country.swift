import Foundation

struct Country: Identifiable, Codable, Hashable {
    let id: UUID = UUID()
    let name: CountryName
    let capital: [String]?
    let region: String
    let population: Int
    let area: Double?
    let flags: CountryFlag
    let languages: [String: String]?
    let currencies: [String: Currency]?
    let borders: [String]?
    let cca3: String
    
    enum CodingKeys: String, CodingKey {
        case name, capital, region
        case population, area, flags
        case languages, currencies, borders, cca3
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(cca3)
    }
    
    static func == (lhs: Country, rhs: Country) -> Bool {
        lhs.cca3 == rhs.cca3
    }
}


struct CountryName: Codable, Hashable {
    let common: String
    let official: String
}


struct CountryFlag: Codable, Hashable {
    let png: String
    let svg: String?
    let alt: String?
}


struct Currency: Codable, Hashable {
    let name: String
    let symbol: String?
}


extension Country {
    
    var formattedPopulation: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: population)) ?? "\(population)"
    }
    
    var formattedArea: String {
        guard let area = area else { return "N/A" }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return "\(formatter.string(from: NSNumber(value: area)) ?? "\(area)") km²"
    }
    
    var languageList: String {
        guard let languages = languages, !languages.isEmpty else { return "N/A" }
        return languages.values.sorted().joined(separator: ", ")
    }
    
    var currencyList: String {
        guard let currencies = currencies, !currencies.isEmpty else { return "N/A" }
        return currencies.values.map { currency in
            if let symbol = currency.symbol {
                return "\(currency.name) (\(symbol))"
            }
            return currency.name
        }.sorted().joined(separator: ", ")
    }
    
    var capitalCity: String {
        capital?.first ?? "N/A"
    }
}
