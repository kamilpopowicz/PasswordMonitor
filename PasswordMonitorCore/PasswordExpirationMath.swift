//
//  PasswordExpirationMath.swift
//  PasswordMonitorCore
//

import Foundation

public struct PasswordExpirationDisplay: Equatable {
    public let weekdayText: String
    public let dateTimeText: String
    public let isWeekendWindow: Bool

    public init(weekdayText: String, dateTimeText: String, isWeekendWindow: Bool) {
        self.weekdayText = weekdayText
        self.dateTimeText = dateTimeText
        self.isWeekendWindow = isWeekendWindow
    }
}

public enum MenuBarRemainingUnit: Equatable {
    case days(Int)
    case hours(Int)
    case minutes(Int)
}

public enum PasswordStatusSeverity: Equatable {
    case healthy
    case warning
    case critical
}

public enum PasswordExpirationMath {
    public static func statusSeverity(
        daysRemaining: Int,
        warningThreshold: Int = 7
    ) -> PasswordStatusSeverity {
        let effectiveWarning = max(1, warningThreshold)
        let criticalCutoff = min(3, effectiveWarning)
        if daysRemaining <= criticalCutoff {
            return .critical
        }
        if daysRemaining <= effectiveWarning {
            return .warning
        }
        return .healthy
    }

    public static func effectiveWarningThreshold(
        for expirationDate: Date,
        baseThreshold: Int = 7,
        workdayConfig: WorkdayAlertConfig = WorkdayAlertConfig.load(),
        calendar: Calendar = .current,
        locale: Locale = .current
    ) -> Int {
        HolidayCalendarProvider.effectiveWarningThreshold(
            for: expirationDate,
            baseThreshold: baseThreshold,
            config: workdayConfig,
            calendar: calendar,
            locale: locale
        )
    }

    public static func statusSeverity(
        expirationDate: Date,
        at referenceDate: Date = Date(),
        warningThreshold: Int = 7,
        workdayConfig: WorkdayAlertConfig = WorkdayAlertConfig.load(),
        calendar: Calendar = .current,
        locale: Locale = .current
    ) -> PasswordStatusSeverity {
        let remaining = daysRemaining(until: expirationDate, from: referenceDate, calendar: calendar)
        let effectiveThreshold = effectiveWarningThreshold(
            for: expirationDate,
            baseThreshold: warningThreshold,
            workdayConfig: workdayConfig,
            calendar: calendar,
            locale: locale
        )
        return statusSeverity(daysRemaining: remaining, warningThreshold: effectiveThreshold)
    }

    public static func remainingProgress(
        lastSetDate: Date,
        expiryDate: Date,
        at referenceDate: Date = Date()
    ) -> Double {
        let totalDuration = expiryDate.timeIntervalSince(lastSetDate)
        guard totalDuration > 0 else { return 0 }
        let remaining = expiryDate.timeIntervalSince(referenceDate)
        return min(1, max(0, remaining / totalDuration))
    }

    public static func daysRemaining(
        until expirationDate: Date,
        from referenceDate: Date = Date(),
        calendar: Calendar = .current
    ) -> Int {
        calendar.dateComponents([.day], from: referenceDate, to: expirationDate).day ?? 0
    }

    public static func isWeekendExpiryWindow(_ expirationDate: Date, calendar: Calendar = .current) -> Bool {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone
        let comps = gregorian.dateComponents([.weekday, .hour, .minute, .second], from: expirationDate)
        guard let weekday = comps.weekday,
              let hour = comps.hour,
              let minute = comps.minute,
              let second = comps.second else {
            return false
        }

        switch weekday {
        case 6: // Friday
            return hour >= 16
        case 7, 1: // Saturday, Sunday
            return true
        case 2: // Monday
            return hour < 8 || (hour == 8 && minute == 0 && second == 0)
        default: // Tuesday (3), Wednesday (4), Thursday (5)
            return false
        }
    }

    public static func expirationDisplay(
        for expirationDate: Date,
        locale: Locale,
        calendar: Calendar = .current
    ) -> PasswordExpirationDisplay {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone

        let weekdayFormatter = DateFormatter()
        weekdayFormatter.calendar = gregorian
        weekdayFormatter.timeZone = calendar.timeZone
        weekdayFormatter.locale = locale
        weekdayFormatter.dateFormat = "EEEE"

        let rawWeekday = weekdayFormatter.string(from: expirationDate)
        let capitalizedWeekday: String
        if let first = rawWeekday.first {
            capitalizedWeekday = String(first).uppercased(with: locale) + rawWeekday.dropFirst()
        } else {
            capitalizedWeekday = rawWeekday
        }

        let isPolish = locale.identifier.lowercased().hasPrefix("pl")
            || locale.language.languageCode?.identifier.lowercased() == "pl"

        let dateFormatter = DateFormatter()
        dateFormatter.calendar = gregorian
        dateFormatter.timeZone = calendar.timeZone
        dateFormatter.locale = locale
        dateFormatter.dateFormat = isPolish ? "d MMM y, HH:mm" : "MMM d, y, HH:mm"
        let dateTimeText = dateFormatter.string(from: expirationDate)

        return PasswordExpirationDisplay(
            weekdayText: capitalizedWeekday,
            dateTimeText: dateTimeText,
            isWeekendWindow: isWeekendExpiryWindow(expirationDate, calendar: calendar)
        )
    }

    public static func menuBarRemainingUnit(
        until expirationDate: Date,
        from referenceDate: Date = Date(),
        calendar: Calendar = .current
    ) -> MenuBarRemainingUnit {
        let interval = expirationDate.timeIntervalSince(referenceDate)
        if interval <= 0 {
            return .days(daysRemaining(until: expirationDate, from: referenceDate, calendar: calendar))
        }
        if interval < 3600 {
            return .minutes(max(1, Int(ceil(interval / 60.0))))
        }
        if interval < 86400 {
            return .hours(Int(interval / 3600.0))
        }
        return .days(max(1, daysRemaining(until: expirationDate, from: referenceDate, calendar: calendar)))
    }

    public static func resolvedAppLocale(userDefaults: UserDefaults = .standard) -> Locale {
        guard let code = userDefaults.string(forKey: "appLanguage")?.lowercased() else {
            return Locale.current
        }
        if code == "pl" || code.hasPrefix("pl") {
            return Locale(identifier: "pl_PL")
        } else if code == "en" || code.hasPrefix("en") {
            return Locale(identifier: "en_US")
        } else {
            return Locale.current
        }
    }
}
