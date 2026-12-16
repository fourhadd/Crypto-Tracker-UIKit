@testable import CryptoTracker

final class MockCoinService: CoinService {
    var result: Result<[Coin], APIError> = .success([])

    func fetchTopCoins(completion: @escaping (Result<[Coin], APIError>) -> Void) {
        completion(result)
    }
}
