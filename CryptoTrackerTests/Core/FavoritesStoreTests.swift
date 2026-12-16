import XCTest
@testable import CryptoTracker

final class FavoritesStoreTests: XCTestCase {
    func testFavoritesPersist() throws {
        let suite = "CryptoTrackerTests"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        defer { defaults.removePersistentDomain(forName: suite) }
        UserDefaultsFavoritesStore(defaults: defaults).toggle("bitcoin")
        XCTAssertTrue(UserDefaultsFavoritesStore(defaults: defaults).isFavorite("bitcoin"))
    }
}
