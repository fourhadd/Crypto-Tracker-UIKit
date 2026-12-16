@testable import CryptoTracker

final class InMemoryFavorites: FavoritesStore {
    private var ids: Set<String> = []
    func isFavorite(_ coinID: String) -> Bool { ids.contains(coinID) }
    func toggle(_ coinID: String) { ids.formSymmetricDifference([coinID]) }
}
