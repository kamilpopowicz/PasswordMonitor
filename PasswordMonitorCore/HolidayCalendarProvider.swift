//
//  HolidayCalendarProvider.swift
//  PasswordMonitorCore
//

import Foundation

public enum HolidayRegion: String, CaseIterable, Codable, Sendable, Identifiable {
    case auto
    case pl
    case us
    case gb
    case de
    case cz
    case sk
    case hu
    case weekendsOnly

    public var id: String { rawValue }

    public static func fromRegionCode(_ code: String?) -> HolidayRegion {
        guard let normalized = code?.trimmingCharacters(in: .whitespacesAndNewlines).uppercased(),
              !normalized.isEmpty else {
            return .weekendsOnly
        }
        switch normalized {
        case "PL": return .pl
        case "US": return .us
        case "GB", "UK": return .gb
        case "DE": return .de
        case "CZ": return .cz
        case "SK": return .sk
        case "HU": return .hu
        default: return .weekendsOnly
        }
    }
}

public struct WorkdayAlertConfig: Equatable, Sendable {
    public static let enabledKey = "workday_shift_enabled"
    public static let regionKey = "workday_holiday_region"
    public static let extraBufferKey = "workday_extra_buffer"

    public static let defaultEnabled = true
    public static let defaultRegion: HolidayRegion = .auto
    public static let defaultExtraWorkdayBuffer = 1

    public let isEnabled: Bool
    public let region: HolidayRegion
    public let extraWorkdayBuffer: Int

    public init(
        isEnabled: Bool = Self.defaultEnabled,
        region: HolidayRegion = Self.defaultRegion,
        extraWorkdayBuffer: Int = Self.defaultExtraWorkdayBuffer
    ) {
        self.isEnabled = isEnabled
        self.region = region
        self.extraWorkdayBuffer = min(5, max(0, extraWorkdayBuffer))
    }

    public static func load(from defaults: UserDefaults = .standard) -> WorkdayAlertConfig {
        let isEnabled = defaults.object(forKey: enabledKey) as? Bool ?? defaultEnabled
        let rawRegion = defaults.string(forKey: regionKey)
        let region = rawRegion.flatMap(HolidayRegion.init(rawValue:)) ?? defaultRegion
        let extraBuffer = defaults.object(forKey: extraBufferKey) as? Int ?? defaultExtraWorkdayBuffer
        return WorkdayAlertConfig(
            isEnabled: isEnabled,
            region: region,
            extraWorkdayBuffer: extraBuffer
        )
    }
}

public enum HolidayCalendarProvider {
    private struct MonthDay: Hashable {
        let month: Int
        let day: Int
    }

    public static func resolvedRegion(
        for region: HolidayRegion,
        locale: Locale = .current
    ) -> HolidayRegion {
        guard region == .auto else { return region }
        return HolidayRegion.fromRegionCode(locale.region?.identifier)
    }

    /// Anonymous Gregorian algorithm (Meeus/Jones/Butcher) for Easter Sunday.
    public static func easterSunday(year: Int) -> (month: Int, day: Int) {
        let a = year % 19
        let b = year / 100
        let c = year % 100
        let d = b / 4
        let e = b % 4
        let f = (b + 8) / 25
        let g = (b - f + 1) / 3
        let h = (19 * a + b - d - g + 15) % 30
        let i = c / 4
        let k = c % 4
        let l = (32 + 2 * e + 2 * i - h - k) % 7
        let m = (a + 11 * h + 22 * l) / 451
        let month = (h + l - 7 * m + 114) / 31
        let day = ((h + l - 7 * m + 114) % 31) + 1
        return (month, day)
    }

    public static func isPublicHoliday(
        _ date: Date,
        region: HolidayRegion,
        calendar: Calendar = .current,
        locale: Locale = .current
    ) -> Bool {
        let effectiveRegion = resolvedRegion(for: region, locale: locale)
        guard effectiveRegion != .weekendsOnly else { return false }

        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone

        let comps = gregorian.dateComponents([.year, .month, .day], from: date)
        guard let year = comps.year, let month = comps.month, let day = comps.day else {
            return false
        }

        let holidays = holidayDates(forYear: year, region: effectiveRegion, gregorian: gregorian)
        return holidays.contains(MonthDay(month: month, day: day))
    }

    public static func isNonWorkingDay(
        _ date: Date,
        region: HolidayRegion,
        calendar: Calendar = .current,
        locale: Locale = .current
    ) -> Bool {
        if calendar.isDateInWeekend(date) {
            return true
        }
        return isPublicHoliday(date, region: region, calendar: calendar, locale: locale)
    }

    /// Computes effective warning threshold (in calendar days) taking non-working days into account.
    /// If the first day of the warning window (`expirationDate - baseThreshold`) falls on a weekend
    /// or public holiday, the start of the window is shifted back to the last working day before it,
    /// plus `config.extraWorkdayBuffer` additional working days.
    public static func effectiveWarningThreshold(
        for expirationDate: Date,
        baseThreshold: Int,
        config: WorkdayAlertConfig,
        calendar: Calendar = .current,
        locale: Locale = .current
    ) -> Int {
        let safeBase = max(1, baseThreshold)
        guard config.isEnabled else { return safeBase }

        let expiryStartOfDay = calendar.startOfDay(for: expirationDate)
        guard let baseWarningStart = calendar.date(byAdding: .day, value: -safeBase, to: expiryStartOfDay) else {
            return safeBase
        }

        guard isNonWorkingDay(baseWarningStart, region: config.region, calendar: calendar, locale: locale) else {
            return safeBase
        }

        // Step 1: find the last working day before baseWarningStart.
        var candidate = baseWarningStart
        var guardSteps = 0
        while isNonWorkingDay(candidate, region: config.region, calendar: calendar, locale: locale) && guardSteps < 30 {
            guard let prev = calendar.date(byAdding: .day, value: -1, to: candidate) else { break }
            candidate = prev
            guardSteps += 1
        }

        // Step 2: step back by `extraWorkdayBuffer` additional working days.
        var remainingBuffer = config.extraWorkdayBuffer
        while remainingBuffer > 0 && guardSteps < 60 {
            guard let prev = calendar.date(byAdding: .day, value: -1, to: candidate) else { break }
            candidate = prev
            guardSteps += 1
            if !isNonWorkingDay(candidate, region: config.region, calendar: calendar, locale: locale) {
                remainingBuffer -= 1
            }
        }

        let shiftedDays = calendar.dateComponents([.day], from: candidate, to: expiryStartOfDay).day ?? safeBase
        return max(safeBase, shiftedDays)
    }

    // MARK: - Country Rules

    private static func holidayDates(
        forYear year: Int,
        region: HolidayRegion,
        gregorian: Calendar
    ) -> Set<MonthDay> {
        var result = Set<MonthDay>()
        let easter = easterSunday(year: year)
        let easterDate = makeDate(year: year, month: easter.month, day: easter.day, calendar: gregorian)

        func addFixed(_ month: Int, _ day: Int) {
            result.insert(MonthDay(month: month, day: day))
        }

        func addEasterOffset(_ days: Int) {
            guard let easterDate,
                  let shifted = gregorian.date(byAdding: .day, value: days, to: easterDate) else {
                return
            }
            let comps = gregorian.dateComponents([.month, .day], from: shifted)
            if let m = comps.month, let d = comps.day {
                result.insert(MonthDay(month: m, day: d))
            }
        }

        func addObservedUS(_ month: Int, _ day: Int) {
            addFixed(month, day)
            guard let date = makeDate(year: year, month: month, day: day, calendar: gregorian) else { return }
            let weekday = gregorian.component(.weekday, from: date)
            if weekday == 7, let fri = gregorian.date(byAdding: .day, value: -1, to: date) {
                let c = gregorian.dateComponents([.year, .month, .day], from: fri)
                if c.year == year, let m = c.month, let d = c.day {
                    result.insert(MonthDay(month: m, day: d))
                }
            } else if weekday == 1, let mon = gregorian.date(byAdding: .day, value: 1, to: date) {
                let c = gregorian.dateComponents([.year, .month, .day], from: mon)
                if c.year == year, let m = c.month, let d = c.day {
                    result.insert(MonthDay(month: m, day: d))
                }
            }
        }

        func addNthWeekday(month: Int, weekday: Int, ordinal: Int) {
            // weekday: 1 = Sunday, 2 = Monday, ..., 5 = Thursday, ..., 7 = Saturday
            var comps = DateComponents()
            comps.year = year
            comps.month = month
            comps.weekday = weekday
            comps.weekdayOrdinal = ordinal
            if let date = gregorian.date(from: comps) {
                let c = gregorian.dateComponents([.month, .day], from: date)
                if let m = c.month, let d = c.day {
                    result.insert(MonthDay(month: m, day: d))
                }
            }
        }

        func addLastWeekday(month: Int, weekday: Int) {
            var comps = DateComponents()
            comps.year = year
            comps.month = month + 1
            comps.day = 0
            guard let lastDayOfMonth = gregorian.date(from: comps) else { return }
            var cursor = lastDayOfMonth
            for _ in 0..<7 {
                if gregorian.component(.weekday, from: cursor) == weekday {
                    let c = gregorian.dateComponents([.month, .day], from: cursor)
                    if let m = c.month, let d = c.day {
                        result.insert(MonthDay(month: m, day: d))
                    }
                    return
                }
                guard let prev = gregorian.date(byAdding: .day, value: -1, to: cursor) else { return }
                cursor = prev
            }
        }

        func addUKSubstitute(_ month: Int, _ day: Int) {
            addFixed(month, day)
            guard let date = makeDate(year: year, month: month, day: day, calendar: gregorian) else { return }
            let weekday = gregorian.component(.weekday, from: date)
            if weekday == 7 || weekday == 1 {
                var candidate = date
                for _ in 0..<4 {
                    guard let next = gregorian.date(byAdding: .day, value: 1, to: candidate) else { break }
                    candidate = next
                    let w = gregorian.component(.weekday, from: candidate)
                    let c = gregorian.dateComponents([.year, .month, .day], from: candidate)
                    if w != 7 && w != 1, c.year == year, let m = c.month, let d = c.day {
                        let md = MonthDay(month: m, day: d)
                        if !result.contains(md) {
                            result.insert(md)
                            break
                        }
                    }
                }
            }
        }

        switch region {
        case .pl:
            addFixed(1, 1)   // New Year's Day
            addFixed(1, 6)   // Epiphany
            addEasterOffset(0)  // Easter Sunday
            addEasterOffset(1)  // Easter Monday
            addFixed(5, 1)   // Labour Day
            addFixed(5, 3)   // Constitution Day
            addEasterOffset(49) // Pentecost Sunday
            addEasterOffset(60) // Corpus Christi
            addFixed(8, 15)  // Assumption of Mary
            addFixed(11, 1)  // All Saints' Day
            addFixed(11, 11) // Independence Day
            if year >= 2025 {
                addFixed(12, 24) // Christmas Eve (public holiday in PL since 2025)
            }
            addFixed(12, 25) // Christmas Day
            addFixed(12, 26) // Second Day of Christmas

        case .us:
            addObservedUS(1, 1)   // New Year's Day
            addNthWeekday(month: 1, weekday: 2, ordinal: 3)  // MLK Jr. Day
            addNthWeekday(month: 2, weekday: 2, ordinal: 3)  // Presidents' Day
            addLastWeekday(month: 5, weekday: 2)             // Memorial Day
            addObservedUS(6, 19)  // Juneteenth
            addObservedUS(7, 4)   // Independence Day
            addNthWeekday(month: 9, weekday: 2, ordinal: 1)  // Labor Day
            addNthWeekday(month: 10, weekday: 2, ordinal: 2) // Columbus Day
            addObservedUS(11, 11) // Veterans Day
            addNthWeekday(month: 11, weekday: 5, ordinal: 4) // Thanksgiving
            addObservedUS(12, 25) // Christmas Day

        case .gb:
            addUKSubstitute(1, 1) // New Year's Day
            addEasterOffset(-2)   // Good Friday
            addEasterOffset(1)    // Easter Monday
            addNthWeekday(month: 5, weekday: 2, ordinal: 1) // Early May Bank Holiday
            addLastWeekday(month: 5, weekday: 2)            // Spring Bank Holiday
            addLastWeekday(month: 8, weekday: 2)            // Summer Bank Holiday
            addUKSubstitute(12, 25) // Christmas Day
            addUKSubstitute(12, 26) // Boxing Day

        case .de:
            addFixed(1, 1)      // Neujahr
            addEasterOffset(-2) // Karfreitag
            addEasterOffset(1)  // Ostermontag
            addFixed(5, 1)      // Tag der Arbeit
            addEasterOffset(39) // Christi Himmelfahrt
            addEasterOffset(50) // Pfingstmontag
            addFixed(10, 3)     // Tag der Deutschen Einheit
            addFixed(12, 25)    // 1. Weihnachtstag
            addFixed(12, 26)    // 2. Weihnachtstag

        case .cz:
            addFixed(1, 1)      // Nový rok
            addEasterOffset(-2) // Velký pátek
            addEasterOffset(1)  // Velikonoční pondělí
            addFixed(5, 1)      // Svátek práce
            addFixed(5, 8)      // Den vítězství
            addFixed(7, 5)      // Cyril a Metoděj
            addFixed(7, 6)      // Jan Hus
            addFixed(9, 28)     // Den české státnosti
            addFixed(10, 28)    // Vznik samostatného československého státu
            addFixed(11, 17)    // Den boje za svobodu a demokracii
            addFixed(12, 24)    // Štědrý den
            addFixed(12, 25)    // 1. svátek vánoční
            addFixed(12, 26)    // 2. svátek vánoční

        case .sk:
            addFixed(1, 1)      // Deň vzniku SR
            addFixed(1, 6)      // Zjavenie Pána
            addEasterOffset(-2) // Veľký piatok
            addEasterOffset(1)  // Veľkonočný pondelok
            addFixed(5, 1)      // Sviatok práce
            addFixed(5, 8)      // Deň víťazstva nad fašizmom
            addFixed(7, 5)      // Sviatok sv. Cyrila a Metoda
            addFixed(8, 29)     // Výročie SNP
            addFixed(9, 15)     // Sedembolestná Panna Mária
            addFixed(11, 1)     // Sviatok Všetkých svätých
            addFixed(11, 17)    // Deň boja za slobodu a demokraciu
            addFixed(12, 24)    // Štedrý deň
            addFixed(12, 25)    // Prvý sviatok vianočný
            addFixed(12, 26)    // Druhý sviatok vianočný

        case .hu:
            addFixed(1, 1)      // Újév
            addFixed(3, 15)     // 1848-as forradalom
            addEasterOffset(-2) // Nagypéntek
            addEasterOffset(1)  // Húsvéthétfő
            addFixed(5, 1)      // A munka ünnepe
            addEasterOffset(50) // Pünkösdhétfő
            addFixed(8, 20)     // Államalapítás ünnepe
            addFixed(10, 23)    // 1956-os forradalom
            addFixed(11, 1)     // Mindenszentek
            addFixed(12, 25)    // Karácsony
            addFixed(12, 26)    // Karácsony másnapja

        case .auto, .weekendsOnly:
            break
        }

        return result
    }

    private static func makeDate(year: Int, month: Int, day: Int, calendar: Calendar) -> Date? {
        var comps = DateComponents()
        comps.year = year
        comps.month = month
        comps.day = day
        return calendar.date(from: comps)
    }
}
