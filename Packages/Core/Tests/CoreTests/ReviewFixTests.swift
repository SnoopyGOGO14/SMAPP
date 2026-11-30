// Tests for the 30 November code-review fixes (findings 1–13).

import XCTest
@testable import Core

final class ReviewFixTests: XCTestCase {

    private var london: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/London") ?? .current
        return calendar
    }

    private func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 0) -> Date {
        return london.date(from: DateComponents(year: year, month: month, day: day, hour: hour)) ?? Date()
    }

    // MARK: - Findings 1–3: the selection merge

    func testFirstSelectionSwitchesEveryAppOn() {
        let result = SelectionMerge.merge(ordered: [Int](), enabled: [], targets: [], available: [3, 1, 2])
        XCTAssertEqual(result.ordered, [3, 1, 2])
        XCTAssertEqual(result.enabled, [3, 1, 2])
    }

    func testAnAppAddedLaterArrivesSwitchedOn() {
        // Finding 3: it used to join the list switched off.
        let result = SelectionMerge.merge(ordered: [1, 2], enabled: [1], targets: [], available: [1, 2, 9])
        XCTAssertEqual(result.ordered, [1, 2, 9])
        XCTAssertEqual(result.enabled, [1, 9], "2 stays off, 9 arrives on")
    }

    func testAddingAnAppLeavesSwitchedOffAppsOff() {
        // Finding 3: with every app off, adding one used to switch all on.
        let result = SelectionMerge.merge(ordered: [1, 2], enabled: [], targets: [], available: [1, 2, 9])
        XCTAssertEqual(result.enabled, [9])
    }

    func testRemovedAppsLeaveOrderSwitchesAndTargets() {
        let result = SelectionMerge.merge(
            ordered: [1, 2, 3], enabled: [1, 3], targets: [(1, 60), (3, 30)], available: [2, 3]
        )
        XCTAssertEqual(result.ordered, [2, 3])
        XCTAssertEqual(result.enabled, [3])
        XCTAssertEqual(result.targets.map { $0.token }, [3])
    }

    func testRemovingEverythingThenChoosingAgainStartsFresh() {
        // Finding 1's path: an empty Home, then a new choice.
        let emptied = SelectionMerge.merge(ordered: [1, 2], enabled: [1], targets: [(1, 60)], available: [])
        XCTAssertTrue(emptied.ordered.isEmpty && emptied.enabled.isEmpty && emptied.targets.isEmpty)
        let again = SelectionMerge.merge(
            ordered: emptied.ordered, enabled: emptied.enabled, targets: emptied.targets, available: [5, 6]
        )
        XCTAssertEqual(again.ordered, [5, 6])
        XCTAssertEqual(again.enabled, [5, 6])
    }

    func testAnUnchangedSelectionChangesNothing() {
        let result = SelectionMerge.merge(ordered: [1, 2], enabled: [2], targets: [(2, 45)], available: [2, 1])
        XCTAssertEqual(result.ordered, [1, 2])
        XCTAssertEqual(result.enabled, [2])
        XCTAssertEqual(result.targets.count, 1)
    }

    // MARK: - Findings 7 and 8: every day of the period, one "week"

    func testWeekIsTheCalendarWeekFromTheChosenStart() {
        // Wednesday 2 December 2026; weeks start on Monday (2).
        let starts = PeriodDays.dayStarts(month: false, weekStartsOn: 2, now: date(2026, 12, 2, 15), calendar: london)
        XCTAssertEqual(starts.count, 7)
        XCTAssertEqual(starts.first, date(2026, 11, 30))
        XCTAssertEqual(starts.last, date(2026, 12, 6))
        // The same week Summary and the weekly target use.
        XCTAssertEqual(starts.first, PeriodProgress.weekStart(weekStartsOn: 2, now: date(2026, 12, 2, 15), calendar: london))
    }

    func testMonthHasEveryDayOfTheMonth() {
        XCTAssertEqual(PeriodDays.dayStarts(month: true, weekStartsOn: 2, now: date(2026, 2, 10), calendar: london).count, 28)
        XCTAssertEqual(PeriodDays.dayStarts(month: true, weekStartsOn: 2, now: date(2026, 12, 2), calendar: london).count, 31)
    }

    func testIntervalCoversThePeriodExactly() {
        let interval = PeriodDays.interval(month: false, weekStartsOn: 2, now: date(2026, 12, 2, 15), calendar: london)
        XCTAssertEqual(interval.start, date(2026, 11, 30))
        XCTAssertEqual(interval.end, date(2026, 12, 7))
    }

    func testUnusedDaysAreZeroNotMissing() {
        // Finding 7: used on Tuesday only — still seven bars, and the
        // average is over the three days that have begun, not one.
        let now = date(2026, 12, 2, 15)
        let starts = PeriodDays.dayStarts(month: false, weekStartsOn: 2, now: now, calendar: london)
        let filled = PeriodDays.fill(
            dayStarts: starts, totals: [date(2026, 12, 1): 3600], now: now, calendar: london
        )
        XCTAssertEqual(filled.values, [0, 3600, 0, 0, 0, 0, 0])
        XCTAssertEqual(filled.elapsed, 3, "Monday, Tuesday and today")
        let stats = periodStats(
            dailyMinutes: filled.values.prefix(filled.elapsed).map { Int($0 / 60) }, targetMinutes: 30
        )
        XCTAssertEqual(stats.dailyAverageMinutes, 20)
        XCTAssertEqual(stats.daysCounted, 3)
        XCTAssertEqual(stats.daysWithinTarget, 2)
    }

    func testFillAcceptsAnyMomentWithinADay() {
        let now = date(2026, 12, 2, 15)
        let starts = PeriodDays.dayStarts(month: false, weekStartsOn: 2, now: now, calendar: london)
        let filled = PeriodDays.fill(
            dayStarts: starts,
            totals: [date(2026, 11, 30, 9): 60, date(2026, 11, 30, 21): 30],
            now: now, calendar: london
        )
        XCTAssertEqual(filled.values.first, 90)
    }

    func testWeekSpansAClockChangeWithSevenDistinctDays() {
        // The week of 25 October 2026 (clocks go back on the Sunday).
        let starts = PeriodDays.dayStarts(month: false, weekStartsOn: 2, now: date(2026, 10, 22), calendar: london)
        XCTAssertEqual(Set(starts.map { london.component(.day, from: $0) }).count, 7)
        XCTAssertEqual(starts.last, date(2026, 10, 25))
    }

    // MARK: - Finding 9: totals only with an app switched on

    func testTotalsNeedAnAppSwitchedOn() {
        XCTAssertFalse(ScreenRules.showsTotals(chosenApps: 0, enabledApps: 0))
        XCTAssertFalse(ScreenRules.showsTotals(chosenApps: 3, enabledApps: 0), "an empty filter counts every app")
        XCTAssertTrue(ScreenRules.showsTotals(chosenApps: 3, enabledApps: 1))
    }

    func testSummaryNoteSaysWhyThereIsNoReport() {
        XCTAssertEqual(ScreenRules.summaryNote(chosenApps: 0, enabledApps: 0),
                       "No apps chosen yet. Choose them on the Apps tab.")
        XCTAssertEqual(ScreenRules.summaryNote(chosenApps: 2, enabledApps: 0),
                       "Every app is switched off. Switch one on to see totals.")
        XCTAssertNil(ScreenRules.summaryNote(chosenApps: 2, enabledApps: 1))
    }

    // MARK: - Finding 4: the master switch reads as paused first

    func testMonitoringIdleReasonOrder() {
        XCTAssertEqual(ScreenRules.monitoringIdleReason(monitoringOn: false, hasAccess: true, enabledApps: 2, hasTarget: true), "Paused")
        XCTAssertEqual(ScreenRules.monitoringIdleReason(monitoringOn: true, hasAccess: false, enabledApps: 2, hasTarget: true), "Needs access")
        XCTAssertEqual(ScreenRules.monitoringIdleReason(monitoringOn: true, hasAccess: true, enabledApps: 0, hasTarget: true), "No apps chosen")
        XCTAssertEqual(ScreenRules.monitoringIdleReason(monitoringOn: true, hasAccess: true, enabledApps: 2, hasTarget: false), "No target set")
        XCTAssertNil(ScreenRules.monitoringIdleReason(monitoringOn: true, hasAccess: true, enabledApps: 2, hasTarget: true))
    }

    // MARK: - Finding 10: the day stamp changes at midnight

    func testDayStampChangesOnlyWhenTheDayDoes() {
        let evening = ScreenRules.dayStamp(now: date(2026, 12, 2, 23), calendar: london)
        XCTAssertEqual(evening, ScreenRules.dayStamp(now: date(2026, 12, 2, 1), calendar: london))
        XCTAssertNotEqual(evening, ScreenRules.dayStamp(now: date(2026, 12, 3, 0), calendar: london))
        XCTAssertNotEqual(ScreenRules.dayStamp(now: date(2026, 1, 12), calendar: london),
                          ScreenRules.dayStamp(now: date(2026, 11, 2), calendar: london))
    }

    // MARK: - Finding 13: alerts on, notifications refused

    func testAlertsBlockedNoteOnlyWhenOnAndDenied() {
        XCTAssertNil(ScreenRules.alertsBlockedNote(alertsOn: false, notificationsDenied: true))
        XCTAssertNil(ScreenRules.alertsBlockedNote(alertsOn: true, notificationsDenied: false))
        XCTAssertNotNil(ScreenRules.alertsBlockedNote(alertsOn: true, notificationsDenied: true))
    }
}
