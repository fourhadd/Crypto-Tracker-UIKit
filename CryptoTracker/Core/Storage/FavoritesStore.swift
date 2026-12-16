import Foundation

protocol FavoritesStore: AnyObject {
    func isFavorite(_ coinID: String) -> Bool
    func toggle(_ coinID: String)
}

final class UserDefaultsFavoritesStore: FavoritesStore {
    private let defaults: UserDefaults
    private let key = "favoriteCoinIDs"
    private var ids: Set<String>

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        ids = Set(defaults.stringArray(forKey: key) ?? [])
    }

    func isFavorite(_ coinID: String) -> Bool {
        ids.contains(coinID)
    }

    func toggle(_ coinID: String) {
        if ids.contains(coinID) {
            ids.remove(coinID)
        } else {
            ids.insert(coinID)
        }
        defaults.set(ids.sorted(), forKey: key)
    }
}
