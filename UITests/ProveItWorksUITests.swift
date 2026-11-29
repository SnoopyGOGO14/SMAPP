// ProveItWorksUITests — Part 3.3, tests 1–7: tabs, navigation, period
// tabs, day focus, the target sheet, the monitor switch, Summary
// focus. Each launches the demo app; one behaviour per test.

import XCTest

final class ProveItWorksUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
    }

    private func launchDemo(_ args: String...) {
        // -resetState: every test starts from a fresh install's settings.
        app.launchArguments = ["-demo", "-resetState"] + args
        app.launch()
    }

    // 1. Tab bar round trip; each screen's title appears.
    func test1TabBarRoundTrip() {
        launchDemo()
        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 5))
        tabBar.buttons["Summary"].tap()
        XCTAssertTrue(app.staticTexts["Summary"].firstMatch.waitForExistence(timeout: 3))
        tabBar.buttons["Target"].tap()
        XCTAssertTrue(app.staticTexts["Target"].firstMatch.waitForExistence(timeout: 3))
        tabBar.buttons["Apps"].tap()
        XCTAssertTrue(app.staticTexts["Today"].firstMatch.waitForExistence(timeout: 3))
    }

    // 2. Home row → App detail and back.
    func test2HomeRowOpensDetailAndBack() {
        launchDemo()
        let row = app.otherElements["home-row-0"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        row.tap()
        let title = app.staticTexts["detail-title"].firstMatch
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        XCTAssertEqual(title.label, "TikTok")
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.staticTexts["Today"].firstMatch.waitForExistence(timeout: 3))
    }

    // 3. App detail period tabs change the period card's line.
    func test3DetailPeriodTabs() {
        launchDemo("-screen", "detail")
        let line = app.staticTexts["detail-period-line"].firstMatch
        XCTAssertTrue(line.waitForExistence(timeout: 5))
        let weekly = line.label
        app.buttons["Monthly"].firstMatch.tap()
        XCTAssertNotEqual(line.label, weekly)
        app.buttons["Daily"].firstMatch.tap()
        XCTAssertNotEqual(line.label, weekly)
    }

    // 4. Tapping a day bar focuses that day; tapping again clears.
    func test4DayBarFocusToggles() {
        launchDemo("-screen", "detail", "-period", "week")
        let line = app.staticTexts["detail-period-line"].firstMatch
        XCTAssertTrue(line.waitForExistence(timeout: 5))
        let total = line.label
        let bar = app.otherElements["day-bar-3"].firstMatch
        XCTAssertTrue(bar.waitForExistence(timeout: 3))
        bar.tap()
        XCTAssertNotEqual(line.label, total, "the focused line differs from the total")
        bar.tap()
        XCTAssertEqual(line.label, total, "tapping again returns the total")
    }

    // 5. The per-app target sheet changes the hero caption.
    func test5TargetSheetChangesHero() {
        launchDemo("-screen", "detail", "-period", "week")
        let hero = app.staticTexts["hero-of"].firstMatch
        XCTAssertTrue(hero.waitForExistence(timeout: 5))
        XCTAssertTrue(hero.label.contains("1h"), "starts at the demo 1h target")
        app.buttons["Target 1h a day · Change"].firstMatch.tap()
        let preset = app.buttons["45m"].firstMatch
        XCTAssertTrue(preset.waitForExistence(timeout: 3))
        preset.tap()
        app.buttons["Save"].firstMatch.tap()
        XCTAssertTrue(hero.waitForExistence(timeout: 3))
        XCTAssertTrue(hero.label.contains("45m"), "hero reads the new target: \(hero.label)")
    }

    // 6. The detail monitor switch flips (state write path; demo rows
    // do not dim — logged in PROGRESS as a demo-mode limitation).
    func test6MonitorSwitchFlips() {
        launchDemo("-screen", "detail")
        let sw = app.switches["detail-monitor-switch"].firstMatch
        XCTAssertTrue(sw.waitForExistence(timeout: 5))
        // XCUIElement.value is Any? — compare as strings.
        let before = sw.value as? String
        sw.tap()
        XCTAssertNotEqual(sw.value as? String, before)
        sw.tap()
        XCTAssertEqual(sw.value as? String, before)
    }

    // 7. Summary card focus: centre shows the app, tap again clears.
    func test7SummaryCardFocus() {
        launchDemo("-screen", "summary", "-period", "weekly")
        let centre = app.staticTexts["summary-centre-top"].firstMatch
        XCTAssertTrue(centre.waitForExistence(timeout: 5))
        let resting = centre.label
        let card = app.otherElements["summary-card-0"].firstMatch
        XCTAssertTrue(card.waitForExistence(timeout: 3))
        card.tap()
        XCTAssertNotEqual(centre.label, resting, "the centre shows the focused app")
        card.tap()
        XCTAssertEqual(centre.label, resting, "tapping again clears")
    }
}
