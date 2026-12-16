import Foundation

protocol CoinService {
    func fetchTopCoins(completion: @escaping (Result<[Coin], APIError>) -> Void)
}
