// ReviewFixUITests — the 30 November code-review fixes that a
// simulator can exercise, on the real app (no `-demo`). Diagnostics
// shows how many times a settings change restarted monitoring since
// launch; these tests read it. The fixes that need real apps, the
// picker or the report extension are held by unit tests
// (ReviewFixTests) and the preflight wiring checks.

import XCTest

final class ReviewFixUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
    }

    private func launchFresh(_ args: String...) {
        app.launchArguments = ["-resetState", "-skipOnboarding"] + args
        app.launch()
    }

    private func element(_ id: String) -> XCUIElement {
        return app.descendants(matching: .any)[id].firstMatch
    }

    /// Settings → Diagnostics, then the restart count shown there.
    private func restartsShownInDiagnostics() -> String {
        let link = app.buttons.matching(
            NSPredicate(format: "label CONTAINS %@", "Diagnostics (Gate A checklist)")
        ).firstMatch
        XCTAssertTrue(link.waitForExistence(timeout: 5))
        link.tap()
        let row = element("diag-restarts")
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        return row.label
    }

    // Finding 5: opening the Target tab is not a settings change. With
    // a 2h target stored, a relaunch onto the tab used to restart
    // monitoring (and so lift the block) one second later.
    func testR5TargetTabAloneDoesNotRestartMonitoring() {
        launchFresh("-screen", "target")
        let preset = app.buttons["target-preset-120"].firstMatch
        XCTAssertTrue(preset.waitForExistence(timeout: 8))
        preset.tap()
        XCTAssertTrue(preset.isSelected)

        app.terminate()
        app.launchArguments = ["-skipOnboarding", "-screen", "target"]
        app.launch()
        XCTAssertTrue(app.buttons["target-preset-120"].firstMatch.waitForExistence(timeout: 8))
        sleep(3) // longer than the one-second restart debounce
        app.buttons["Settings"].firstMatch.tap()
        XCTAssertTrue(restartsShownInDiagnostics().hasSuffix("0"),
                      "no settings changed, so nothing restarted")
    }

    // Finding 4: the Monitoring switch stops and starts the schedules —
    // one restart per flip — and Settings says "Paused".
    func testR4MasterSwitchRestartsMonitoring() {
        launchFresh("-screen", "target")
        let sw = app.switches["Monitoring"].firstMatch
        XCTAssertTrue(sw.waitForExistence(timeout: 8))
        sw.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap()
        XCTAssertEqual(sw.value as? String, "0")
        sleep(3)
        app.buttons["Settings"].firstMatch.tap()
        XCTAssertEqual(app.staticTexts["monitoring-status"].firstMatch.label, "Paused")
        XCTAssertTrue(restartsShownInDiagnostics().hasSuffix("1"),
                      "switching monitoring off restarted (stopped) it once")
    }

    // Finding 11: a new week start restarts the weekly schedule, and
    // the choice is stored.
    func testR11WeekStartChangeRestartsAndPersists() {
        launchFresh("-screen", "settings")
        let picker = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "Monday")).firstMatch
        XCTAssertTrue(picker.waitForExistence(timeout: 8))
        picker.tap()
        let sunday = app.buttons["Sunday"].firstMatch
        XCTAssertTrue(sunday.waitForExistence(timeout: 3))
        sunday.tap()
        sleep(3)
        XCTAssertTrue(restartsShownInDiagnostics().hasSuffix("1"),
                      "the week start changed, so monitoring restarted once")

        app.terminate()
        app.launchArguments = ["-skipOnboarding", "-screen", "settings"]
        app.launch()
        let stored = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "Sunday")).firstMatch
        XCTAssertTrue(stored.waitForExistence(timeout: 8), "Sunday is still the week's first day")
    }

    // Findings 5 and 11 together: a real change still restarts — the
    // guard only drops the no-change case.
    func testR5ARealTargetChangeStillRestarts() {
        launchFresh("-screen", "target")
        let preset = app.buttons["target-preset-60"].firstMatch
        XCTAssertTrue(preset.waitForExistence(timeout: 8))
        preset.tap()
        sleep(3)
        app.buttons["Settings"].firstMatch.tap()
        XCTAssertTrue(restartsShownInDiagnostics().hasSuffix("1"))
    }

    // Finding 13: with notifications allowed, switching alerts on shows
    // no warning (the warning itself needs a refusal — unit-tested).
    func testR13NoWarningWhenNotificationsAllowed() {
        launchFresh("-screen", "settings")
        let master = app.switches["alert-limit"].firstMatch
        XCTAssertTrue(master.waitForExistence(timeout: 8))
        XCTAssertFalse(element("alert-blocked-note").exists)
        master.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap()
        let allow = XCUIApplication(bundleIdentifier: "com.apple.springboard").buttons["Allow"].firstMatch
        if allow.waitForExistence(timeout: 3) { allow.tap() }
        XCTAssertEqual(master.value as? String, "1")
        sleep(1)
        XCTAssertFalse(element("alert-blocked-note").exists)
    }
}
