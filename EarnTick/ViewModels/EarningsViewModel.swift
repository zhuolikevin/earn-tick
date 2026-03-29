import Foundation
import SwiftUI

@Observable
class EarningsViewModel {
    var annualSalary: Double {
        didSet { UserDefaults.standard.set(annualSalary, forKey: "annualSalary") }
    }

    var annualBonus: Double {
        didSet { UserDefaults.standard.set(annualBonus, forKey: "annualBonus") }
    }

    var rsuGrants: [RSUGrant] {
        didSet {
            if let data = try? JSONEncoder().encode(rsuGrants) {
                UserDefaults.standard.set(data, forKey: "rsuGrants")
            }
        }
    }

    var selectedCurrency: Currency {
        didSet { UserDefaults.standard.set(selectedCurrency.rawValue, forKey: "selectedCurrency") }
    }

    var selectedTimeView: TimeViewMode {
        didSet { UserDefaults.standard.set(selectedTimeView.rawValue, forKey: "selectedTimeView") }
    }

    var privateMode: Bool = false

    // Incremented by timer to trigger UI updates
    private(set) var tick: Int = 0

    private var timer: Timer?

    init() {
        self.annualSalary = UserDefaults.standard.double(forKey: "annualSalary")
        self.annualBonus = UserDefaults.standard.double(forKey: "annualBonus")

        if let data = UserDefaults.standard.data(forKey: "rsuGrants"),
           let grants = try? JSONDecoder().decode([RSUGrant].self, from: data) {
            self.rsuGrants = grants
        } else {
            self.rsuGrants = []
        }

        if let currencyRaw = UserDefaults.standard.string(forKey: "selectedCurrency"),
           let currency = Currency(rawValue: currencyRaw) {
            self.selectedCurrency = currency
        } else {
            self.selectedCurrency = .usd
        }

        if let modeRaw = UserDefaults.standard.string(forKey: "selectedTimeView"),
           let mode = TimeViewMode(rawValue: modeRaw) {
            self.selectedTimeView = mode
        } else {
            self.selectedTimeView = .thisMonth
        }

        startTimer()
    }

    func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.tick += 1
        }
    }

    // MARK: - Weekend Detection

    var isWeekend: Bool {
        _ = tick
        let weekday = Calendar.current.component(.weekday, from: Date())
        return weekday == 1 || weekday == 7
    }

    // MARK: - RSU Live Value

    /// Total live RSU value (vested + pro-rata of current period)
    var liveRSUValue: Double {
        _ = tick
        let now = Date()
        return rsuGrants.reduce(0) { $0 + $1.liveValue(asOf: now) }
    }

    /// RSU value earned within a specific time period
    func rsuEarnings(from start: Date, to end: Date) -> Double {
        let startValue = rsuGrants.reduce(0.0) { $0 + $1.liveValue(asOf: start) }
        let endValue = rsuGrants.reduce(0.0) { $0 + $1.liveValue(asOf: end) }
        return max(0, endValue - startValue)
    }

    // MARK: - Compensation Totals

    /// Total annual compensation for display (salary + bonus + RSU annual estimate)
    var totalAnnualCompensation: Double {
        annualSalary + annualBonus + rsuGrants.reduce(0) { $0 + $1.annualValue }
    }

    // MARK: - Calculations

    /// Per-second rate for salary + bonus based on workdays (~261/year)
    var salaryPerSecondRate: Double {
        (annualSalary + annualBonus) / 261.0 / 24.0 / 3600.0
    }

    func earnings(for mode: TimeViewMode) -> Double {
        _ = tick
        let now = Date()
        let calendar = Calendar.current

        let startOfPeriod: Date
        switch mode {
        case .today:
            startOfPeriod = calendar.startOfDay(for: now)
        case .thisMonth:
            startOfPeriod = calendar.date(from: calendar.dateComponents([.year, .month], from: now))!
        case .thisYear:
            startOfPeriod = calendar.date(from: calendar.dateComponents([.year], from: now))!
        }

        // Salary + bonus: workday-based
        let salaryEarned = workdaySeconds(from: startOfPeriod, to: now) * salaryPerSecondRate

        // RSU: date-based (vests on calendar dates, not workdays)
        let rsuEarned = rsuEarnings(from: startOfPeriod, to: now)

        return salaryEarned + rsuEarned
    }

    /// Count seconds that fall on workdays (Mon-Fri) between two dates
    private func workdaySeconds(from start: Date, to end: Date) -> Double {
        let calendar = Calendar.current
        let startDay = calendar.startOfDay(for: start)
        let endDay = calendar.startOfDay(for: end)

        if startDay == endDay {
            let weekday = calendar.component(.weekday, from: start)
            if weekday == 1 || weekday == 7 { return 0 }
            return end.timeIntervalSince(start)
        }

        var totalSeconds: Double = 0
        var current = startDay

        while current <= endDay {
            let weekday = calendar.component(.weekday, from: current)
            let isWorkday = weekday != 1 && weekday != 7

            if isWorkday {
                if current == startDay {
                    let endOfDay = calendar.date(byAdding: .day, value: 1, to: current)!
                    totalSeconds += endOfDay.timeIntervalSince(start)
                } else if current == endDay {
                    totalSeconds += end.timeIntervalSince(current)
                } else {
                    totalSeconds += 86400
                }
            }

            current = calendar.date(byAdding: .day, value: 1, to: current)!
        }

        return totalSeconds
    }

    var currentEarnings: Double {
        earnings(for: selectedTimeView)
    }

    var menuBarDisplayText: String {
        if privateMode { return "EarnTick" }
        guard totalAnnualCompensation > 0 else { return "EarnTick" }
        if isWeekend { return "EarnTick" }
        return CurrencyFormatter.formatCompact(currentEarnings, currency: selectedCurrency)
    }

    var formattedCurrentEarnings: String {
        CurrencyFormatter.format(currentEarnings, currency: selectedCurrency)
    }

    // MARK: - RSU Management

    func addRSUGrant() {
        var grant = RSUGrant()
        grant.name = "RSU Grant \(rsuGrants.count + 1)"
        // Add 4 quarterly vesting events as a starting template
        let calendar = Calendar.current
        let now = Date()
        for i in 0..<4 {
            let date = calendar.date(byAdding: .month, value: (i + 1) * 3, to: now) ?? now
            grant.vestingEvents.append(VestingEvent(date: date, shares: 0))
        }
        rsuGrants.append(grant)
    }

    func removeRSUGrant(_ grant: RSUGrant) {
        rsuGrants.removeAll { $0.id == grant.id }
    }
}
