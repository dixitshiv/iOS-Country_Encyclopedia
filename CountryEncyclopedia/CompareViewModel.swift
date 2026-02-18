import Foundation
import Observation


@Observable
final class CompareViewModel {
    
    
    var firstCountry: Country? = nil
    var secondCountry: Country? = nil
    var isSelectingFirst: Bool = false
    var isSelectingSecond: Bool = false
    
    
    var isReadyToCompare: Bool {
        firstCountry != nil && secondCountry != nil
    }
    
    
    var comparisonRows: [ComparisonRow] {
        guard let first = firstCountry, let second = secondCountry else { return [] }
        
        return [
            ComparisonRow(
                label: "Capital",
                firstValue: first.capitalCity,
                secondValue: second.capitalCity
            ),
            ComparisonRow(
                label: "Region",
                firstValue: first.region,
                secondValue: second.region
            ),
            ComparisonRow(
                label: "Population",
                firstValue: first.formattedPopulation,
                secondValue: second.formattedPopulation,
                firstNumeric: Double(first.population),
                secondNumeric: Double(second.population)
            ),
            ComparisonRow(
                label: "Area",
                firstValue: first.formattedArea,
                secondValue: second.formattedArea,
                firstNumeric: first.area,
                secondNumeric: second.area
            ),
            ComparisonRow(
                label: "Languages",
                firstValue: first.languageList,
                secondValue: second.languageList
            ),
            ComparisonRow(
                label: "Currency",
                firstValue: first.currencyList,
                secondValue: second.currencyList
            )
        ]
    }
    
    
    func select(country: Country, asFirst: Bool) {
        if asFirst {
            firstCountry = country
            isSelectingFirst = false
        } else {
            secondCountry = country
            isSelectingSecond = false
        }
    }
    
    
    func reset() {
        firstCountry = nil
        secondCountry = nil
    }
    
    
    func swap() {
        let temp = firstCountry
        firstCountry = secondCountry
        secondCountry = temp
    }
}


struct ComparisonRow: Identifiable {
    let id = UUID()
    let label: String
    let firstValue: String
    let secondValue: String
    var firstNumeric: Double? = nil
    var secondNumeric: Double? = nil
    
    
    var winner: ComparisonWinner {
        guard let first = firstNumeric, let second = secondNumeric else {
            return .neither
        }
        if first > second { return .first }
        if second > first { return .second }
        return .neither
    }
}


enum ComparisonWinner {
    case first, second, neither
}
