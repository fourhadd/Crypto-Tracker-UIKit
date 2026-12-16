@testable import CryptoTracker

func makeCoin(_ id: String, symbol: String) -> Coin {
    Coin(id: id, symbol: symbol, name: id.capitalized, image: nil, currentPrice: 1,
         priceChangePercentage24h: nil, marketCap: nil, marketCapRank: nil,
         totalVolume: nil, high24h: nil, low24h: nil)
}
