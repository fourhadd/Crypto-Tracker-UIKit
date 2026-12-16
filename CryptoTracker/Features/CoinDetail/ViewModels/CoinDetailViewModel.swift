import Foundation

final class CoinDetailViewModel {
    struct Row: Equatable {
        let title: String
        let value: String
    }

    private let coin: Coin
    private let favorites: FavoritesStore

    init(coin: Coin, favorites: FavoritesStore) {
        self.coin = coin
        self.favorites = favorites
    }

    var title: String { coin.name }
    var imageURL: URL? { coin.image }
    var price: String { CoinFormatter.price(coin.currentPrice) }
    var changeValue: Double? { coin.priceChangePercentage24h }
    var change: String { CoinFormatter.percent(changeValue) + " (24h)" }
    var isFavorite: Bool { favorites.isFavorite(coin.id) }

    var rows: [Row] {
        [
            Row(title: "Symbol", value: coin.symbol.uppercased()),
            Row(title: "Rank", value: coin.marketCapRank.map { "#\($0)" } ?? "—"),
            Row(title: "Market Cap", value: CoinFormatter.compact(coin.marketCap)),
            Row(title: "24h Volume", value: CoinFormatter.compact(coin.totalVolume)),
            Row(title: "24h High", value: CoinFormatter.price(coin.high24h)),
            Row(title: "24h Low", value: CoinFormatter.price(coin.low24h))
        ]
    }

    func toggleFavorite() {
        favorites.toggle(coin.id)
    }
}
