import Foundation

final class CoinGeckoService: CoinService {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchTopCoins(completion: @escaping (Result<[Coin], APIError>) -> Void) {
        var components = URLComponents(string: "https://api.coingecko.com/api/v3/coins/markets")
        components?.queryItems = [
            URLQueryItem(name: "vs_currency", value: "usd"),
            URLQueryItem(name: "order", value: "market_cap_desc"),
            URLQueryItem(name: "per_page", value: "100"),
            URLQueryItem(name: "page", value: "1")
        ]
        guard let url = components?.url else {
            DispatchQueue.main.async { completion(.failure(.invalidURL)) }
            return
        }

        session.dataTask(with: url) { data, response, error in
            let result = Self.parse(data: data, response: response, error: error)
            DispatchQueue.main.async { completion(result) }
        }.resume()
    }

    static func parse(data: Data?, response: URLResponse?, error: Error?) -> Result<[Coin], APIError> {
        guard error == nil, let data, let http = response as? HTTPURLResponse else {
            return .failure(.noConnection)
        }
        switch http.statusCode {
        case 200...299: break
        case 429: return .failure(.rateLimited)
        default: return .failure(.badStatus(http.statusCode))
        }
        do {
            return .success(try JSONDecoder().decode([Coin].self, from: data))
        } catch {
            return .failure(.decoding)
        }
    }
}
