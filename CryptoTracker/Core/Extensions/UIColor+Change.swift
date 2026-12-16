import UIKit

extension UIColor {
    static func forChange(_ value: Double?) -> UIColor {
        guard let value else { return .secondaryLabel }
        return value >= 0 ? .systemGreen : .systemRed
    }
}
