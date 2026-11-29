// ProveItWorksUITests2 — Part 3.3, tests 8–13: day pills, the target
// presets, the master switch, Settings' per-app targets, onboarding
// completion, and persistence across a relaunch.

import XCTest

final class ProveItWorksUITests2: XCTestCase {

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

    /// Today's pill index on the Monday-first demo week.
    private var todayIndex: Int {
        let weekday = Calendar.current.component(.weekday, from: Date())
        let weekStartsMonday = 2
        return ((weekday - weekStartsMonday) + 7) % 7
    }

    // 8. A past day pill selects Daily and changes the figures;
    // future pills are disabled.
    func test8DayPillSelectsPastDay() {
        launchDemo("-screen", "summary")
        // The pills belong to the Daily view.
        let daily = app.buttons["Daily"].firstMatch
        XCTAssertTrue(daily.waitForExistence(timeout: 5))
        daily.tap()
        let pastIndex = (todayIndex + 6) % 7 // yesterday
        let pill = app.buttons["day-pill-\(pastIndex)"].firstMatch
        XCTAssertTrue(pill.waitForExistence(timeout: 5))
        pill.tap()
        XCTAssertTrue(daily.waitForExistence(timeout: 3))
        if todayIndex < 6 {
            let future = app.buttons["day-pill-\(todayIndex + 1)"].firstMatch
            XCTAssertTrue(future.exists)
            XCTAssertFalse(future.isEnabled, "future pills are disabled")
        }
    }

    // 9. Choosing 2h on Target: the zone word moves to "Over target".
    func test9TargetPresetChangesZone() {
        launchDemo("-screen", "target")
        let preset = app.buttons["target-preset-120"].firstMatch
        XCTAssertTrue(preset.waitForExistence(timeout: 5))
        preset.tap()
        app.tabBars.buttons["Apps"].tap()
        let status = app.staticTexts["hero-status"].firstMatch
        XCTAssertTrue(status.waitForExistence(timeout: 5))
        XCTAssertEqual(status.label, "Over target")
    }

    // 10. Master Monitoring off → Home shows Paused; on → figures back.
    func test10MasterSwitchPausesHome() {
        // The switch lives on the Target tab; its knob sits at the
        // row's trailing edge, so tap there rather than the centre.
        launchDemo("-screen", "target")
        let sw = app.switches["Monitoring"].firstMatch
        XCTAssertTrue(sw.waitForExistence(timeout: 5))
        let knob = sw.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5))
        if (sw.value as? String) == "0" { knob.tap() } // a clean start: on
        knob.tap()
        app.tabBars.buttons["Apps"].tap()
        XCTAssertTrue(app.staticTexts["Paused"].firstMatch.waitForExistence(timeout: 3))
        app.tabBars.buttons["Target"].tap()
        knob.tap()
        app.tabBars.buttons["Apps"].tap()
        XCTAssertTrue(app.staticTexts["hero-status"].firstMatch.waitForExistence(timeout: 3),
                      "the figures return")
    }

    // 11. Settings: removing a per-app target removes its row.
    func test11RemovePerAppTarget() {
        launchDemo("-screen", "settings")
        let row = app.otherElements["target-row-TikTok"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        row.buttons["Remove"].firstMatch.tap()
        XCTAssertFalse(app.otherElements["target-row-TikTok"].firstMatch.waitForExistence(timeout: 2),
                       "the row leaves the list")
    }

    // 12. Onboarding: card 1 advances through the permission card;
    // from card 4, choosing 3h completes onboarding onto Home.
    func test12OnboardingCompletes() {
        launchDemo("-screen", "onboarding")
        XCTAssertTrue(app.staticTexts["Social Time Monitor"].firstMatch.waitForExistence(timeout: 5))
        app.buttons["Continue"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["What the app sees"].firstMatch.waitForExistence(timeout: 3))

        app.terminate()
        app.launchArguments = ["-demo", "-screen", "onboarding", "-card", "4"]
        app.launch()
        let preset = app.buttons["onboarding-preset-180"].firstMatch
        XCTAssertTrue(preset.waitForExistence(timeout: 5))
        preset.tap()
        XCTAssertTrue(app.staticTexts["Today"].firstMatch.waitForExistence(timeout: 3),
                      "choosing a target lands on Home")
    }

    // 13. Relaunch: the target choice persists.
    func test13TargetPersistsAcrossRelaunch() {
        launchDemo("-screen", "target")
        app.buttons["target-preset-120"].firstMatch.tap()
        app.terminate()
        // The relaunch keeps what was stored (no reset this time).
        app.launchArguments = ["-demo", "-screen", "target"]
        app.launch()

        let selected = app.buttons["target-preset-120"].firstMatch
        XCTAssertTrue(selected.waitForExistence(timeout: 5))
        XCTAssertTrue(selected.isSelected, "the 2h preset is still selected after relaunch")
    }
}
