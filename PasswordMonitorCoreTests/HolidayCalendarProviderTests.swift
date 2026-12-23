//
//  HolidayCalendarProviderTests.swift
//  PasswordMonitorCoreTests
//

import XCTest
@testable import PasswordMonitorCore

final class HolidayCalendarProviderTests: XCTestCase {
    private var utcCalendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        return cal
    }

    private func makeUTCDate(_ year: Int, _ month: Int, _ day: Int, hour: Int = 10) -> Date {
        var comps = DateComponents()
        comps.year = year
        comps.month = month
        comps.day = day
        comps.hour = hour
        return utcCalendar.date(from: comps)!
    }

    func testEasterSundayKnownDates() {
        XCTAssertEqual(HolidayCalendarProvider.easterSunday(year: 2025).month, 4)
        XCTAssertEqual(HolidayCalendarProvider.easterSunday(year: 2025).day, 20)
        XCTAssertEqual(HolidayCalendarProvider.easterSunday(year: 2026).month, 4)
        XCTAssertEqual(HolidayCalendarProvider.easterSunday(year: 2026).day, 5)
        XCTAssertEqual(HolidayCalendarProvider.easterSunday(year: 2027).month, 3)
        XCTAssertEqual(HolidayCalendarProvider.easterSunday(year: 2027).day, 28)
    }

    func testPolandChristmasEveHolidayAndWorkdayShiftWithDefaultBuffer() {
        // 2026-12-31 (Thu) - 7 days = 2026-12-24 (Thu, Christmas Eve - PL public holiday since 2025)
        // Last workday before 24.12 is Wed 23.12; +1 extra workday buffer = Tue 22.12 -> 9 days before 31.12
        let expiry = makeUTCDate(2026, 12, 31)
        let config = WorkdayAlertConfig(isEnabled: true, region: .pl, extraWorkdayBuffer: 1)

        let effective = HolidayCalendarProvider.effectiveWarningThreshold(
            for: expiry,
            baseThreshold: 7,
            config: config,
            calendar: utcCalendar
        )

        XCTAssertEqual(effective, 9)
    }

    func testPolandChristmasEveWithZeroExtraBuffer() {
        let expiry = makeUTCDate(2026, 12, 31)
        let config = WorkdayAlertConfig(isEnabled: true, region: .pl, extraWorkdayBuffer: 0)

        let effective = HolidayCalendarProvider.effectiveWarningThreshold(
            for: expiry,
            baseThreshold: 7,
            config: config,
            calendar: utcCalendar
        )

        XCTAssertEqual(effective, 8)
    }

    func testDisabledWorkdayShiftReturnsBaseThreshold() {
        let expiry = makeUTCDate(2026, 12, 31)
        let config = WorkdayAlertConfig(isEnabled: false, region: .pl, extraWorkdayBuffer: 1)

        let effective = HolidayCalendarProvider.effectiveWarningThreshold(
            for: expiry,
            baseThreshold: 7,
            config: config,
            calendar: utcCalendar
        )

        XCTAssertEqual(effective, 7)
    }

    func testMondayHolidaySkipsWeekendAndAppliesExtraWorkdayBuffer() {
        // 2026-04-13 (Mon) - 7 days = 2026-04-06 (Easter Monday in PL)
        // Skips 06.04 (Mon), 05.04 (Sun), 04.04 (Sat) -> last workday is Fri 03.04
        // +1 extra workday buffer = Thu 02.04 -> 11 days before 13.04
        let expiry = makeUTCDate(2026, 4, 13)
        let config = WorkdayAlertConfig(isEnabled: true, region: .pl, extraWorkdayBuffer: 1)

        let effective = HolidayCalendarProvider.effectiveWarningThreshold(
            for: expiry,
            baseThreshold: 7,
            config: config,
            calendar: utcCalendar
        )

        XCTAssertEqual(effective, 11)
    }

    func testWorkdayStartDoesNotShift() {
        // 2026-06-17 (Wed) - 7 days = 2026-06-10 (Wed, regular working day in PL)
        let expiry = makeUTCDate(2026, 6, 17)
        let config = WorkdayAlertConfig(isEnabled: true, region: .pl, extraWorkdayBuffer: 1)

        let effective = HolidayCalendarProvider.effectiveWarningThreshold(
            for: expiry,
            baseThreshold: 7,
            config: config,
            calendar: utcCalendar
        )

        XCTAssertEqual(effective, 7)
    }

    func testHungaryPublicHolidays() {
        XCTAssertTrue(HolidayCalendarProvider.isPublicHoliday(makeUTCDate(2026, 3, 15), region: .hu, calendar: utcCalendar))
        XCTAssertTrue(HolidayCalendarProvider.isPublicHoliday(makeUTCDate(2026, 8, 20), region: .hu, calendar: utcCalendar))
        XCTAssertTrue(HolidayCalendarProvider.isPublicHoliday(makeUTCDate(2026, 10, 23), region: .hu, calendar: utcCalendar))
        XCTAssertTrue(HolidayCalendarProvider.isPublicHoliday(makeUTCDate(2026, 4, 3), region: .hu, calendar: utcCalendar)) // Good Friday 2026
        XCTAssertFalse(HolidayCalendarProvider.isPublicHoliday(makeUTCDate(2026, 12, 24), region: .hu, calendar: utcCalendar))
    }

    func testOtherSupportedCountriesSpotChecks() {
        // US: 2026-07-04 is Saturday -> observed on Friday 2026-07-03
        XCTAssertTrue(HolidayCalendarProvider.isPublicHoliday(makeUTCDate(2026, 7, 3), region: .us, calendar: utcCalendar))
        // US: Thanksgiving 2026 is 4th Thursday of November (2026-11-26)
        XCTAssertTrue(HolidayCalendarProvider.isPublicHoliday(makeUTCDate(2026, 11, 26), region: .us, calendar: utcCalendar))
        // GB: Good Friday 2026-04-03
        XCTAssertTrue(HolidayCalendarProvider.isPublicHoliday(makeUTCDate(2026, 4, 3), region: .gb, calendar: utcCalendar))
        // DE: Tag der Deutschen Einheit 2026-10-03
        XCTAssertTrue(HolidayCalendarProvider.isPublicHoliday(makeUTCDate(2026, 10, 3), region: .de, calendar: utcCalendar))
        // CZ: Christmas Eve 2026-12-24
        XCTAssertTrue(HolidayCalendarProvider.isPublicHoliday(makeUTCDate(2026, 12, 24), region: .cz, calendar: utcCalendar))
        // SK: SNP 2026-08-29
        XCTAssertTrue(HolidayCalendarProvider.isPublicHoliday(makeUTCDate(2026, 8, 29), region: .sk, calendar: utcCalendar))
    }

    func testAutoRegionResolvesKnownAndFallsBackToWeekendsOnly() {
        XCTAssertEqual(HolidayCalendarProvider.resolvedRegion(for: .auto, locale: Locale(identifier: "pl_PL")), .pl)
        XCTAssertEqual(HolidayCalendarProvider.resolvedRegion(for: .auto, locale: Locale(identifier: "hu_HU")), .hu)
        XCTAssertEqual(HolidayCalendarProvider.resolvedRegion(for: .auto, locale: Locale(identifier: "ja_JP")), .weekendsOnly)
    }

    @MainActor
    func testNotificationManagerAndStatusSeverityRespectWorkdayShift() {
        let expiry = makeUTCDate(2026, 12, 31, hour: 10)
        let tuesdayDec22 = makeUTCDate(2026, 12, 22, hour: 10)
        let mondayDec21 = makeUTCDate(2026, 12, 21, hour: 10)
        let config = WorkdayAlertConfig(isEnabled: true, region: .pl, extraWorkdayBuffer: 1)

        XCTAssertTrue(
            NotificationManager.isWithinWarningThreshold(
                now: tuesdayDec22,
                expirationDate: expiry,
                thresholdDays: 7,
                workdayConfig: config,
                calendar: utcCalendar
            )
        )
        XCTAssertFalse(
            NotificationManager.isWithinWarningThreshold(
                now: mondayDec21,
                expirationDate: expiry,
                thresholdDays: 7,
                workdayConfig: config,
                calendar: utcCalendar
            )
        )

        XCTAssertEqual(
            PasswordExpirationMath.statusSeverity(
                expirationDate: expiry,
                at: tuesdayDec22,
                warningThreshold: 7,
                workdayConfig: config,
                calendar: utcCalendar
            ),
            .warning
        )
        XCTAssertEqual(
            PasswordExpirationMath.statusSeverity(
                expirationDate: expiry,
                at: mondayDec21,
                warningThreshold: 7,
                workdayConfig: config,
                calendar: utcCalendar
            ),
            .healthy
        )
    }
}
