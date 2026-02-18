import Foundation

// MARK: - CountryServiceError
enum CountryServiceError: LocalizedError {
    case invalidURL
    case invalidResponse(statusCode: Int)
    case decodingFailed(Error)
    case networkFailed(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The API URL is invalid."
        case .invalidResponse(let statusCode):
            return "Server responded with status code \(statusCode). Please try again."
        case .decodingFailed(let error):
            return "Failed to decode data: \(error.localizedDescription)"
        case .networkFailed(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}

// MARK: - CountryService
final class CountryService {
    
    
    static let shared = CountryService()
    private init() {}
    
    
    private let baseURL = "https://restcountries.com/v3.1"
    
    
    private let fields = [
        "name", "capital", "region",
        "population", "area", "flags",
        "languages", "currencies", "borders", "cca3"
    ]
    
    
    private lazy var session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        return URLSession(configuration: config)
    }()
    
    
    func fetchAllCountries() async throws -> [Country] {
        
        var components = URLComponents(string: "\(baseURL)/all")
        components?.queryItems = [
            URLQueryItem(name: "fields", value: fields.joined(separator: ","))
        ]
        
        guard let url = components?.url else {
            throw CountryServiceError.invalidURL
        }
        
        print("🌐 CountryService: Requesting \(url.absoluteString)")
        
        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.cachePolicy = .reloadIgnoringLocalCacheData
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw CountryServiceError.invalidResponse(statusCode: -1)
            }
            
            print("🌐 CountryService: HTTP \(httpResponse.statusCode)")
            
            guard (200...299).contains(httpResponse.statusCode) else {
                if let body = String(data: data, encoding: .utf8) {
                    print("❌ Response body: \(body.prefix(300))")
                }
                throw CountryServiceError.invalidResponse(statusCode: httpResponse.statusCode)
            }
            
            do {
                let countries = try JSONDecoder().decode([Country].self, from: data)
                print("✅ CountryService: Decoded \(countries.count) countries")
                return countries.sorted { $0.name.common < $1.name.common }
            } catch {
                print("❌ CountryService: Decoding failed — \(error)")
                throw CountryServiceError.decodingFailed(error)
            }
            
        } catch let error as CountryServiceError {
            throw error
        } catch {
            print("❌ CountryService: Network failed — \(error)")
            throw CountryServiceError.networkFailed(error)
        }
    }
}
