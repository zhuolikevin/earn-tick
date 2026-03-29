import Foundation

struct VestingEvent: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var date: Date = Date()
    var shares: Double = 0
}

struct RSUGrant: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String = "RSU Grant"
    var pricePerShare: Double = 0
    var vestingEvents: [VestingEvent] = []

    var totalShares: Double {
        vestingEvents.reduce(0) { $0 + $1.shares }
    }

    var totalValue: Double {
        totalShares * pricePerShare
    }

    /// Value already fully vested (past vesting dates)
    func vestedValue(asOf now: Date) -> Double {
        let vestedShares = vestingEvents
            .filter { $0.date <= now }
            .reduce(0.0) { $0 + $1.shares }
        return vestedShares * pricePerShare
    }

    /// Real-time value including pro-rata of current vesting period.
    /// Between two vesting dates, we linearly interpolate the next tranche.
    func liveValue(asOf now: Date) -> Double {
        let sorted = vestingEvents.sorted { $0.date < $1.date }
        guard !sorted.isEmpty else { return 0 }

        var total: Double = 0

        // Add fully vested tranches
        for event in sorted where event.date <= now {
            total += event.shares * pricePerShare
        }

        // Find the next upcoming vesting event and pro-rate it
        if let nextIndex = sorted.firstIndex(where: { $0.date > now }) {
            let next = sorted[nextIndex]
            let prevDate: Date
            if nextIndex > 0 {
                prevDate = sorted[nextIndex - 1].date
            } else {
                // Before first vest — use 1 year before first vest as start
                prevDate = Calendar.current.date(byAdding: .year, value: -1, to: next.date) ?? next.date
            }

            let totalInterval = next.date.timeIntervalSince(prevDate)
            let elapsed = now.timeIntervalSince(prevDate)
            if totalInterval > 0 && elapsed > 0 {
                let fraction = min(elapsed / totalInterval, 1.0)
                total += next.shares * pricePerShare * fraction
            }
        }

        return total
    }

    /// Annualized value based on the vesting schedule span
    var annualValue: Double {
        let sorted = vestingEvents.sorted { $0.date < $1.date }
        guard sorted.count >= 2,
              let first = sorted.first?.date,
              let last = sorted.last?.date else {
            return totalValue // If only one event, treat total as annual
        }
        let years = last.timeIntervalSince(first) / (365.2425 * 86400)
        guard years > 0 else { return totalValue }
        return totalValue * pricePerShare > 0 ? (totalShares * pricePerShare) / years : 0
    }
}
