import XCTest
@testable import CryptoTracker

final class CoinGeckoServiceTests: XCTestCase {
    private func response(_ status: Int) -> HTTPURLResponse? {
        HTTPURLResponse(url: URL(fileURLWithPath: "/"), statusCode: status, httpVersion: nil, headerFields: nil)
    }

    func testDecodesCoinWithNullFields() throws {
        let json = Data("""
        [{"id":"bitcoin","symbol":"btc","name":"Bitcoin","image":"https://example.com/b.png",
          "current_price":43454,"price_change_percentage_24h":null,"market_cap_rank":1}]
        """.utf8)
        let coins = try CoinGeckoService.parse(data: json, response: response(200), error: nil).get()
        XCTAssertEqual(coins.first?.currentPrice, 43454)
        XCTAssertNil(coins.first?.priceChangePercentage24h)
    }

    func testMapsErrors() {
        XCTAssertEqual(CoinGeckoService.parse(data: Data(), response: response(429), error: nil), .failure(.rateLimited))
        XCTAssertEqual(CoinGeckoService.parse(data: Data(), response: response(500), error: nil), .failure(.badStatus(500)))
        XCTAssertEqual(CoinGeckoService.parse(data: Data("{}".utf8), response: response(200), error: nil), .failure(.decoding))
        XCTAssertEqual(CoinGeckoService.parse(data: nil, response: nil, error: URLError(.timedOut)), .failure(.noConnection))
    }
}
