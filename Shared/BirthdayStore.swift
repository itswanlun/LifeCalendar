import Foundation

enum RemainingUnit: String, CaseIterable, Codable {
    case days = "Days"
    case weeks = "Weeks"
    case months = "Months"
    case years = "Years"

    var title: LocalizedStringResource {
        switch self {
        case .days: "Days"
        case .weeks: "Weeks"
        case .months: "Months"
        case .years: "Years"
        }
    }
}

enum CalendarTheme: String, CaseIterable, Codable {
    case standard = "Default"
    case sage = "Sage"
    case slate = "Slate Blue"
    case clay = "Terracotta"

    var title: LocalizedStringResource {
        switch self {
        case .standard: "Default"
        case .sage: "Sage"
        case .slate: "Slate Blue"
        case .clay: "Terracotta"
        }
    }
}

enum CalendarLanguage: String, CaseIterable, Codable {
    case system
    case traditionalChinese = "zh-Hant"
    case simplifiedChinese = "zh-Hans"
    case english = "en"
    case japanese = "ja"
    case spanish = "es"
    case french = "fr"
    case german = "de"

    var locale: Locale? {
        self == .system ? nil : Locale(identifier: rawValue)
    }

    var title: String {
        switch self {
        case .system: "System"
        case .traditionalChinese: "繁體中文"
        case .simplifiedChinese: "简体中文"
        case .english: "English"
        case .japanese: "日本語"
        case .spanish: "Español"
        case .french: "Français"
        case .german: "Deutsch"
        }
    }
}

struct CalendarDisplay: Codable, Equatable {
    var showsAge = true
    var showsRemaining = false
    var remainingUnit: RemainingUnit {
        get { savedRemainingUnit ?? .weeks }
        set { savedRemainingUnit = newValue }
    }

    var targetAge: Int {
        get { savedTargetAge ?? 100 }
        set { savedTargetAge = newValue }
    }

    var theme: CalendarTheme {
        get { savedTheme ?? .standard }
        set { savedTheme = newValue }
    }

    var language: CalendarLanguage {
        get { savedLanguage ?? .system }
        set { savedLanguage = newValue }
    }

    private var savedLanguage: CalendarLanguage?
    private var savedTheme: CalendarTheme?
    private var savedTargetAge: Int?
    private var savedRemainingUnit: RemainingUnit?
}

struct BirthdayStore {
    private let defaults: UserDefaults?
    private let key = "birthday.localDate"

    init(defaults: UserDefaults? = BirthdayStore.sharedDefaults) {
        self.defaults = defaults
    }

    private static var sharedDefaults: UserDefaults? {
        #if os(macOS)
        guard let group = Bundle.main.object(forInfoDictionaryKey: "LifeCalendarAppGroup") as? String,
              !group.hasPrefix(".") else { return nil }
        return UserDefaults(suiteName: group)
        #else
        return UserDefaults(suiteName: "group.com.lifecalendar.weekgrid.f4f48125")
        #endif
    }

    var display: CalendarDisplay {
        guard let data = defaults?.data(forKey: "calendar.display"),
              let display = try? JSONDecoder().decode(CalendarDisplay.self, from: data) else {
            return CalendarDisplay()
        }
        return display
    }

    func saveDisplay(_ display: CalendarDisplay) {
        guard let data = try? JSONEncoder().encode(display) else { return }
        defaults?.set(data, forKey: "calendar.display")
    }

    var birthday: Date? {
        guard let value = defaults?.string(forKey: key) else { return nil }
        let parts = value.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return Calendar(identifier: .gregorian).date(from: DateComponents(
            year: parts[0], month: parts[1], day: parts[2]
        ))
    }

    @discardableResult
    func save(_ date: Date) -> Bool {
        guard let defaults else { return false }
        let parts = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: date)
        guard let year = parts.year, let month = parts.month, let day = parts.day else { return false }
        defaults.set("\(year)-\(month)-\(day)", forKey: key)
        return true
    }
}
