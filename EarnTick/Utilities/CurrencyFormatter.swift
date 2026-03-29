import Foundation

enum CurrencyFormatter {
    private static var formatters: [Currency: NumberFormatter] = [:]

    static func format(_ value: Double, currency: Currency) -> String {
        if let formatter = formatters[currency] {
            return formatter.string(from: NSNumber(value: value)) ?? "\(currency.symbol)0"
        }

        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency.rawValue
        formatter.locale = currency.locale
        formatter.minimumFractionDigits = currency.fractionDigits
        formatter.maximumFractionDigits = currency.fractionDigits
        formatters[currency] = formatter

        return formatter.string(from: NSNumber(value: value)) ?? "\(currency.symbol)0"
    }

    static func formatCompact(_ value: Double, currency: Currency) -> String {
        if value >= 1_000_000 {
            return "\(currency.symbol)\(String(format: "%.1fM", value / 1_000_000))"
        } else if value >= 10_000 {
            return "\(currency.symbol)\(String(format: "%.1fK", value / 1_000))"
        }
        return format(value, currency: currency)
    }
}
