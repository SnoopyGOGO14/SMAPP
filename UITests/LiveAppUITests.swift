// LiveAppUITests — the real app (no `-demo`) in a simulator, where
// Screen Time access is unavailable: first launch, the empty states,
// the access banner, and the settings that need no usage data (target,
// mode, master switch, persistence). Usage figures themselves stay
// unverified until a device run.

import XCTest

final class LiveAppUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
    }

    /// A fresh install's settings, onboarding skipped unless asked.
    private func launchLive(_ args: String...) {
        app.launchArguments = ["-resetState"] + args
        app.launch()
    }

    /// Any element whose label contains the fragment (a combined
    /// element such as the banner is not a plain static text).
    private func text(containing fragment: String) -> XCUIElement {
        let predicate = NSPredicate(format: "label CONTAINS %@", fragment)
        return app.descendants(matching: .any).matching(predicate).firstMatch
    }

    // L1. A first launch opens onboarding; card 1 leads to card 2.
    func testL1FirstLaunchShowsOnboarding() {
        launchLive()
        XCTAssertTrue(app.staticTexts["Social Time Monitor"].firstMatch.waitForExistence(timeout: 8))
        app.buttons["Continue"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["What the app sees"].firstMatch.waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["Allow Screen Time access"].firstMatch.exists)
    }

    // L2. Past onboarding with nothing chosen: Home's empty state and
    // the access banner; all three tabs open.
    func testL2EmptyHomeAndTabs() {
        launchLive("-skipOnboarding")
        let title = app.staticTexts["Today"].firstMatch
        XCTAssertTrue(title.waitForExistence(timeout: 8))
        XCTAssertTrue(app.staticTexts["No apps chosen"].firstMatch.exists)
        // The banner sits above the title, never over it.
        let banner = app.otherElements["access-banner"].firstMatch
        XCTAssertTrue(banner.waitForExistence(timeout: 3))
        XCTAssertFalse(banner.frame.intersects(title.frame), "the banner does not cover the title")
        XCTAssertTrue(text(containing: "Screen Time access is off").waitForExistence(timeout: 3),
                      "the banner says why there are no figures")
        let tabBar = app.tabBars.firstMatch
        tabBar.buttons["Summary"].tap()
        XCTAssertTrue(app.staticTexts["Summary"].firstMatch.waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["summary-empty"].firstMatch.exists,
                      "Summary explains the empty page")
        tabBar.buttons["Target"].tap()
        XCTAssertTrue(app.staticTexts["Target"].firstMatch.waitForExistence(timeout: 3))
        tabBar.buttons["Apps"].tap()
        XCTAssertTrue(app.staticTexts["Today"].firstMatch.waitForExistence(timeout: 3))
    }

    // L3. A fresh install has no target; choosing 2h selects it, the
    // caption follows, and it survives a relaunch.
    func testL3TargetStoresAndPersists() {
        launchLive("-skipOnboarding", "-screen", "target")
        let preset = app.buttons["target-preset-120"].firstMatch
        XCTAssertTrue(preset.waitForExistence(timeout: 8))
        XCTAssertFalse(preset.isSelected, "nothing is selected on a fresh install")
        XCTAssertTrue(app.staticTexts["No target set"].firstMatch.exists)
        preset.tap()
        XCTAssertTrue(preset.isSelected)
        XCTAssertTrue(text(containing: "of 2h a day").waitForExistence(timeout: 3))

        app.terminate()
        app.launchArguments = ["-skipOnboarding", "-screen", "target"]
        app.launch()
        let again = app.buttons["target-preset-120"].firstMatch
        XCTAssertTrue(again.waitForExistence(timeout: 8))
        XCTAssertTrue(again.isSelected, "the 2h target is still there after a relaunch")
    }

    // L4. Weekly mode converts the target (2h a day → 14h a week) and
    // back again.
    func testL4WeeklyModeConvertsTarget() {
        launchLive("-skipOnboarding", "-screen", "target")
        let preset = app.buttons["target-preset-120"].firstMatch
        XCTAssertTrue(preset.waitForExistence(timeout: 8))
        preset.tap()
        app.segmentedControls.buttons["Weekly"].firstMatch.tap()
        XCTAssertTrue(text(containing: "of 14h a week").waitForExistence(timeout: 3))
        XCTAssertTrue(preset.isSelected, "2h a day stays the selected preset in weekly mode")
        // The stepper continues from the converted figure.
        app.steppers.firstMatch.buttons["Increment"].firstMatch.tap()
        XCTAssertTrue(text(containing: "of 14h 15m a week").waitForExistence(timeout: 3))
        preset.tap()
        app.segmentedControls.buttons["Daily"].firstMatch.tap()
        XCTAssertTrue(text(containing: "of 2h a day").waitForExistence(timeout: 3))
    }

    // L5. The master switch pauses Home and brings it back.
    func testL5MasterSwitchPausesHome() {
        launchLive("-skipOnboarding", "-screen", "target")
        let sw = app.switches["Monitoring"].firstMatch
        XCTAssertTrue(sw.waitForExistence(timeout: 8))
        XCTAssertEqual(sw.value as? String, "1", "monitoring is on by default")
        let knob = sw.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5))
        knob.tap()
        app.tabBars.buttons["Apps"].tap()
        XCTAssertTrue(app.staticTexts["Paused"].firstMatch.waitForExistence(timeout: 3))
        app.tabBars.buttons["Target"].tap()
        knob.tap()
        app.tabBars.buttons["Apps"].tap()
        XCTAssertFalse(app.staticTexts["Paused"].firstMatch.waitForExistence(timeout: 2))
    }

    // L6. Target → Settings → Diagnostics all open and say what a
    // simulator can honestly say.
    func testL6SettingsAndDiagnosticsOpen() {
        launchLive("-skipOnboarding", "-screen", "target")
        let link = app.buttons["Settings"].firstMatch
        XCTAssertTrue(link.waitForExistence(timeout: 8))
        link.tap()
        XCTAssertTrue(app.staticTexts["Screen Time access"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["No per-app targets"].firstMatch.exists)
        XCTAssertEqual(app.staticTexts["monitoring-status"].firstMatch.label, "Needs access",
                       "the status row is honest without access")
        let diagnostics = app.buttons.matching(
            NSPredicate(format: "label CONTAINS %@", "Diagnostics (Gate A checklist)")
        ).firstMatch
        XCTAssertTrue(diagnostics.exists)
        diagnostics.tap()
        XCTAssertTrue(app.navigationBars["Diagnostics"].firstMatch.waitForExistence(timeout: 5))
    }

    // L8. Settings' amber point moves the Target caption and
    // survives a relaunch.
    func testL8AmberPointAppliesAndPersists() {
        launchLive("-skipOnboarding", "-screen", "target")
        let preset = app.buttons["target-preset-120"].firstMatch
        XCTAssertTrue(preset.waitForExistence(timeout: 8))
        preset.tap()
        XCTAssertTrue(text(containing: "Amber from 1h 30m of 2h a day").waitForExistence(timeout: 3))
        app.buttons["Settings"].firstMatch.tap()
        XCTAssertTrue(text(containing: "Amber from 75%").waitForExistence(timeout: 5))
        app.steppers.firstMatch.buttons["Increment"].firstMatch.tap()
        XCTAssertTrue(text(containing: "Amber from 80%").waitForExistence(timeout: 3))
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(text(containing: "Amber from 1h 36m of 2h a day").waitForExistence(timeout: 3),
                      "the caption uses the new amber point")

        app.terminate()
        app.launchArguments = ["-skipOnboarding", "-screen", "settings"]
        app.launch()
        XCTAssertTrue(text(containing: "Amber from 80%").waitForExistence(timeout: 8),
                      "the amber point is stored")
    }

    // L7. Onboarding's last card stores the target and lands on Home.
    func testL7OnboardingStoresTarget() {
        launchLive()
        XCTAssertTrue(app.staticTexts["Social Time Monitor"].firstMatch.waitForExistence(timeout: 8))
        // Swipe through to the target card (the permission prompt is
        // the system's and is not driven here).
        for _ in 0..<3 { app.swipeLeft() }
        let preset = app.buttons["onboarding-preset-60"].firstMatch
        XCTAssertTrue(preset.waitForExistence(timeout: 5))
        preset.tap()
        XCTAssertTrue(app.staticTexts["Today"].firstMatch.waitForExistence(timeout: 5))
        app.tabBars.buttons["Target"].tap()
        let stored = app.buttons["target-preset-60"].firstMatch
        XCTAssertTrue(stored.waitForExistence(timeout: 3))
        XCTAssertTrue(stored.isSelected, "the 1h choice from onboarding is the stored target")
    }
}
