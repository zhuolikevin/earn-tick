import Foundation

enum Currency: String, CaseIterable, Identifiable {
    case usd = "USD"
    case eur = "EUR"
    case gbp = "GBP"
    case cad = "CAD"
    case jpy = "JPY"
    case cny = "CNY"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .usd: return "$"
        case .eur: return "€"
        case .gbp: return "£"
        case .cad: return "CA$"
        case .jpy: return "¥"
        case .cny: return "¥"
        }
    }

    var displayName: String {
        switch self {
        case .usd: return "US Dollar"
        case .eur: return "Euro"
        case .gbp: return "British Pound"
        case .cad: return "Canadian Dollar"
        case .jpy: return "Japanese Yen"
        case .cny: return "Chinese Yuan"
        }
    }

    var fractionDigits: Int {
        switch self {
        case .jpy: return 0
        default: return 2
        }
    }

    var locale: Locale {
        switch self {
        case .usd: return Locale(identifier: "en_US")
        case .eur: return Locale(identifier: "de_DE")
        case .gbp: return Locale(identifier: "en_GB")
        case .cad: return Locale(identifier: "en_CA")
        case .jpy: return Locale(identifier: "ja_JP")
        case .cny: return Locale(identifier: "zh_CN")
        }
    }
}
