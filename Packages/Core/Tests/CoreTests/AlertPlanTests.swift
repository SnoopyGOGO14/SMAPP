import XCTest
@testable import Core

final class AlertPlanTests: XCTestCase {

    func testEventPercentsAdd90OnlyWithExtraSteps() {
        XCTAssertEqual(AlertPlan.eventPercents(extraSteps: false), [25, 50, 75, 100, 125, 150])
        XCTAssertEqual(AlertPlan.eventPercents(extraSteps: true), [25, 50, 75, 90, 100, 125, 150])
    }

    func testNothingAlertsWithTheMasterSwitchOff() {
        let off = AlertPlan.Options(limit: false, extraSteps: true, overTarget: true)
        for percent in AlertPlan.eventPercents(extraSteps: true) {
            XCTAssertFalse(AlertPlan.alerts(percent: percent, options: off), "\(percent)")
        }
    }

    func testEachSwitchGovernsItsOwnSteps() {
        let limitOnly = AlertPlan.Options(limit: true)
        XCTAssertEqual([25, 50, 75, 90, 100, 125, 150].filter { AlertPlan.alerts(percent: $0, options: limitOnly) },
                       [75, 100])
        let extra = AlertPlan.Options(limit: true, extraSteps: true)
        XCTAssertEqual([25, 50, 75, 90, 100, 125, 150].filter { AlertPlan.alerts(percent: $0, options: extra) },
                       [50, 75, 90, 100])
        let over = AlertPlan.Options(limit: true, overTarget: true)
        XCTAssertEqual([25, 50, 75, 90, 100, 125, 150].filter { AlertPlan.alerts(percent: $0, options: over) },
                       [75, 100, 125, 150])
        // 25% is a checkpoint only — it never alerts.
        let all = AlertPlan.Options(limit: true, extraSteps: true, overTarget: true)
        XCTAssertFalse(AlertPlan.alerts(percent: 25, options: all))
    }

    func testEveryAlertingStepHasATitleInBothModes() {
        for percent in [50, 75, 90, 100, 125, 150] {
            XCTAssertNotNil(AlertPlan.title(percent: percent, weekly: false), "\(percent)")
            XCTAssertNotNil(AlertPlan.title(percent: percent, weekly: true), "\(percent)")
        }
        XCTAssertNil(AlertPlan.title(percent: 25, weekly: false))
        XCTAssertEqual(AlertPlan.title(percent: 100, weekly: false), "Today's target reached")
        XCTAssertEqual(AlertPlan.title(percent: 100, weekly: true), "This week's target reached")
        XCTAssertEqual(AlertPlan.title(percent: 75, weekly: true),
                       "About three-quarters of this week's target used")
    }

    func testPerAppEventNameRoundTrip() {
        let name = AlertPlan.perAppEventName(index: 2, minutes: 45)
        XCTAssertEqual(name, "app.2.45")
        XCTAssertEqual(AlertPlan.perAppMinutes(from: name), 45)
        XCTAssertNil(AlertPlan.perAppMinutes(from: "pct.100"))
        XCTAssertNil(AlertPlan.perAppMinutes(from: "app.2"))
        XCTAssertNil(AlertPlan.perAppMinutes(from: "app.x.45"))
        XCTAssertNil(AlertPlan.perAppMinutes(from: "app.2.0"))
    }

    func testPerAppAlertsOncePerInterval() {
        let today = Date(timeIntervalSince1970: 1_800_000_000)
        let tomorrow = today.addingTimeInterval(86_400)
        var ledger: [String: Double] = [:]
        XCTAssertTrue(AlertPlan.shouldSendPerApp(ledger: ledger, name: "app.0.60", interval: today))
        ledger["app.0.60"] = today.timeIntervalSince1970
        XCTAssertFalse(AlertPlan.shouldSendPerApp(ledger: ledger, name: "app.0.60", interval: today))
        XCTAssertTrue(AlertPlan.shouldSendPerApp(ledger: ledger, name: "app.1.30", interval: today))
        XCTAssertTrue(AlertPlan.shouldSendPerApp(ledger: ledger, name: "app.0.60", interval: tomorrow))
    }

    func testShieldAppliesFromTheLimitUnlessLifted() {
        let today = Date(timeIntervalSince1970: 1_800_000_000)
        let yesterday = today.addingTimeInterval(-86_400)
        XCTAssertFalse(AlertPlan.shouldShield(percent: 100, enabled: false, releasedFor: nil, interval: today))
        XCTAssertFalse(AlertPlan.shouldShield(percent: 90, enabled: true, releasedFor: nil, interval: today))
        XCTAssertTrue(AlertPlan.shouldShield(percent: 100, enabled: true, releasedFor: nil, interval: today))
        XCTAssertTrue(AlertPlan.shouldShield(percent: 150, enabled: true, releasedFor: nil, interval: today))
        // Lifted today: stays lifted today; yesterday's lift has lapsed.
        XCTAssertFalse(AlertPlan.shouldShield(percent: 125, enabled: true, releasedFor: today, interval: today))
        XCTAssertTrue(AlertPlan.shouldShield(percent: 100, enabled: true, releasedFor: yesterday, interval: today))
    }

    func testIntervalStartDailyAndWeekly() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/London") ?? .current
        // Wednesday 2 December 2026, 15:30.
        let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 2, hour: 15, minute: 30)) ?? Date()
        let midnight = calendar.date(from: DateComponents(year: 2026, month: 12, day: 2)) ?? Date()
        XCTAssertEqual(AlertPlan.intervalStart(weekly: false, weekStartsOn: 2, now: now, calendar: calendar), midnight)
        // Week starting Monday (2): Monday 30 November.
        let monday = calendar.date(from: DateComponents(year: 2026, month: 11, day: 30)) ?? Date()
        XCTAssertEqual(AlertPlan.intervalStart(weekly: true, weekStartsOn: 2, now: now, calendar: calendar), monday)
        // Week starting Sunday (1): Sunday 29 November.
        let sunday = calendar.date(from: DateComponents(year: 2026, month: 11, day: 29)) ?? Date()
        XCTAssertEqual(AlertPlan.intervalStart(weekly: true, weekStartsOn: 1, now: now, calendar: calendar), sunday)
        // Week starting Thursday (5): last Thursday, 26 November.
        let thursday = calendar.date(from: DateComponents(year: 2026, month: 11, day: 26)) ?? Date()
        XCTAssertEqual(AlertPlan.intervalStart(weekly: true, weekStartsOn: 5, now: now, calendar: calendar), thursday)
    }
}
