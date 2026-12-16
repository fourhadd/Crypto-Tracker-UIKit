import Foundation

enum CoinFormatter {
    private static let locale = Locale(identifier: "en_US")

    static func price(_ value: Double?) -> String {
        guard let value else { return "—" }
        let digits = abs(value) < 1 ? 2...6 : 2...2
        return value.formatted(
            .currency(code: "USD").precision(.fractionLength(digits)).locale(locale)
        )
    }

    static func percent(_ value: Double?) -> String {
        guard let value else { return "—" }
        return String(format: "%+.2f%%", value)
    }

    static func compact(_ value: Double?) -> String {
        guard let value else { return "—" }
        return "$" + value.formatted(
            .number.notation(.compactName).precision(.fractionLength(0...2)).locale(locale)
        )
    }
}
