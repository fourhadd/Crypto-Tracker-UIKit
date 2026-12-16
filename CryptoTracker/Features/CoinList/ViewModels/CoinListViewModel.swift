import Foundation

final class CoinListViewModel {
    enum State: Equatable {
        case loading
        case loaded
        case failed(String)
    }

    var onStateChange: ((State) -> Void)?

    private(set) var visibleCoins: [Coin] = []
    var hasData: Bool { !allCoins.isEmpty }

    var searchText = "" {
        didSet { applyFilters() }
    }
    var showsFavoritesOnly = false {
        didSet { applyFilters() }
    }

    private let service: CoinService
    private let favorites: FavoritesStore
    private var allCoins: [Coin] = []
    private var isLoading = false

    init(service: CoinService, favorites: FavoritesStore) {
        self.service = service
        self.favorites = favorites
    }

    func load() {
        guard !isLoading else { return }
        isLoading = true
        onStateChange?(.loading)

        service.fetchTopCoins { [weak self] result in
            guard let self else { return }
            self.isLoading = false
            switch result {
            case .success(let coins):
                self.allCoins = coins
                self.applyFilters()
                self.onStateChange?(.loaded)
            case .failure(let error):
                self.onStateChange?(.failed(error.message))
            }
        }
    }

    func isFavorite(_ coin: Coin) -> Bool {
        favorites.isFavorite(coin.id)
    }

    func toggleFavorite(_ coin: Coin) {
        favorites.toggle(coin.id)
        applyFilters()
    }

    func refreshFavorites() {
        applyFilters()
    }

    func makeDetailViewModel(for coin: Coin) -> CoinDetailViewModel {
        CoinDetailViewModel(coin: coin, favorites: favorites)
    }

    private func applyFilters() {
        let query = searchText.trimmingCharacters(in: .whitespaces)
        visibleCoins = allCoins.filter { coin in
            let matchesFavorite = !showsFavoritesOnly || favorites.isFavorite(coin.id)
            let matchesSearch = query.isEmpty
                || coin.name.localizedCaseInsensitiveContains(query)
                || coin.symbol.localizedCaseInsensitiveContains(query)
            return matchesFavorite && matchesSearch
        }
    }
}
