import Foundation

struct LifeWeeks {
    let birthday: Date
    let today: Date
    let calendar: Calendar

    init(birthday: Date, today: Date = .now, timeZone: TimeZone = .current) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        self.calendar = calendar
        self.birthday = calendar.startOfDay(for: birthday)
        self.today = calendar.startOfDay(for: today)
    }

    var age: Int {
        let difference = calendar.component(.year, from: today) - calendar.component(.year, from: birthday)
        return max(0, anniversary(difference) > today ? difference - 1 : difference)
    }

    func remainingLifetime(until targetAge: Int, in unit: RemainingUnit, locale: Locale) -> String {
        let targetDate = anniversary(targetAge)
        let remainingDays = Double(days(from: today, to: targetDate))
        let averageYearDays = 365.2425
        let value: Double
        switch unit {
        case .days: value = remainingDays
        case .weeks: value = remainingDays / 7
        case .months: value = remainingDays / averageYearDays * 12
        case .years: value = remainingDays / averageYearDays
        }
        let fractionDigits = unit == .years ? 1 : 0
        let scale = unit == .years ? 10.0 : 1.0
        let rounded = (value * scale).rounded() / scale
        let number = rounded.formatted(.number.precision(.fractionLength(0...fractionDigits)).locale(locale))
        var label: LocalizedStringResource
        switch (unit, rounded == 1) {
        case (.days, true): label = "\(number) day"
        case (.days, false): label = "\(number) days"
        case (.weeks, true): label = "\(number) week"
        case (.weeks, false): label = "\(number) weeks"
        case (.months, true): label = "\(number) month"
        case (.months, false): label = "\(number) months"
        case (.years, true): label = "\(number) year"
        case (.years, false): label = "\(number) years"
        }
        label.locale = locale
        return String(localized: label)
    }

    var elapsedWeeks: Int { days(from: birthday, to: today) / 7 }
    var weekOfAge: Int { days(from: anniversary(age), to: today) / 7 + 1 }

    func weekCount(at age: Int) -> Int {
        (days(from: anniversary(age), to: anniversary(age + 1)) + 6) / 7
    }

    func dates(forWeek index: Int, at age: Int) -> ClosedRange<Date>? {
        guard (0..<weekCount(at: age)).contains(index),
              let start = calendar.date(byAdding: .day, value: index * 7, to: anniversary(age)),
              let sixthDay = calendar.date(byAdding: .day, value: 6, to: start),
              let lastDayOfAge = calendar.date(byAdding: .day, value: -1, to: anniversary(age + 1))
        else { return nil }
        return start...min(sixthDay, lastDayOfAge)
    }

    func anniversary(_ age: Int) -> Date {
        calendar.date(byAdding: .year, value: age, to: birthday) ?? birthday
    }

    private func days(from start: Date, to end: Date) -> Int {
        max(0, calendar.dateComponents([.day], from: start, to: end).day ?? 0)
    }
}
