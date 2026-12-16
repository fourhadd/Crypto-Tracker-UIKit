import XCTest
@testable import CryptoTracker

final class CoinFormatterTests: XCTestCase {
    func testFormatting() {
        XCTAssertEqual(CoinFormatter.price(43454), "$43,454.00")
        XCTAssertEqual(CoinFormatter.price(0.00012), "$0.00012")
        XCTAssertEqual(CoinFormatter.price(nil), "—")
        XCTAssertEqual(CoinFormatter.percent(-3.63511), "-3.64%")
        XCTAssertEqual(CoinFormatter.compact(874_484_244_164), "$874.48B")
    }
}
