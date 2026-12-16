import XCTest
@testable import CryptoTracker

final class CoinListViewModelTests: XCTestCase {
    private let bitcoin = makeCoin("bitcoin", symbol: "btc")
    private let ethereum = makeCoin("ethereum", symbol: "eth")
    private var service: MockCoinService!
    private var viewModel: CoinListViewModel!

    override func setUp() {
        service = MockCoinService()
        service.result = .success([bitcoin, ethereum])
        viewModel = CoinListViewModel(service: service, favorites: InMemoryFavorites())
    }

    func testLoadPublishesLoadingThenLoaded() {
        var states: [CoinListViewModel.State] = []
        viewModel.onStateChange = { states.append($0) }
        viewModel.load()
        XCTAssertEqual(states, [.loading, .loaded])
        XCTAssertEqual(viewModel.visibleCoins, [bitcoin, ethereum])
    }

    func testFailedRefreshKeepsOldCoins() {
        viewModel.load()
        service.result = .failure(.rateLimited)
        var last: CoinListViewModel.State?
        viewModel.onStateChange = { last = $0 }
        viewModel.load()
        XCTAssertEqual(last, .failed(APIError.rateLimited.message))
        XCTAssertEqual(viewModel.visibleCoins.count, 2)
    }

    func testSearchMatchesSymbolIgnoringCase() {
        viewModel.load()
        viewModel.searchText = "ETH"
        XCTAssertEqual(viewModel.visibleCoins, [ethereum])
    }

    func testFavoritesFilter() {
        viewModel.load()
        viewModel.toggleFavorite(bitcoin)
        viewModel.showsFavoritesOnly = true
        XCTAssertEqual(viewModel.visibleCoins, [bitcoin])
        viewModel.toggleFavorite(bitcoin)
        XCTAssertTrue(viewModel.visibleCoins.isEmpty)
    }
}
