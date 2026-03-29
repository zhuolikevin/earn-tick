import Foundation

enum TimeViewMode: String, CaseIterable, Identifiable {
    case today = "Today"
    case thisMonth = "This Month"
    case thisYear = "This Year"

    var id: String { rawValue }
}
