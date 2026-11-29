// AlertSwitchesUITests — Settings → Alerts on the real app (no
// `-demo`): every alert type has its own switch, the switches below
// "Limit alerts" follow the master, the block has its own switch and
// release, and all of it survives a relaunch. The banners and the
// block themselves need a real iPhone and stay unverified here.

import XCTest

final class AlertSwitchesUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
    }

    private func launchFresh(_ args: String...) {
        app.launchArguments = ["-resetState", "-skipOnboarding"] + args
        app.launch()
    }

    private func relaunch(_ args: String...) {
        app.terminate()
        app.launchArguments = ["-skipOnboarding"] + args
        app.launch()
    }

    /// Scroll gently until the element can be tapped.
    private func reveal(_ element: XCUIElement) {
        var tries = 0
        while !element.isHittable && tries < 8 {
            app.swipeUp(velocity: .slow)
            tries += 1
        }
    }

    private func toggle(_ id: String) -> XCUIElement {
        return app.switches[id].firstMatch
    }

    /// Flip a switch by its knob (the row's trailing edge).
    private func flip(_ id: String) {
        let element = toggle(id)
        reveal(element)
        element.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap()
    }

    private func value(_ id: String) -> String? {
        return toggle(id).value as? String
    }

    /// The system's notification prompt, if this simulator has not
    /// answered it yet.
    private func allowNotificationsIfAsked() {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = springboard.buttons["Allow"].firstMatch
        if allow.waitForExistence(timeout: 3) { allow.tap() }
    }

    // A1. A fresh install: all seven switches exist; alerts and the
    // block are off, the sound is on; the options under "Limit alerts"
    // are greyed out until it is on.
    func testA1DefaultsAndMasterGate() {
        launchFresh("-screen", "settings")
        XCTAssertTrue(toggle("alert-limit").waitForExistence(timeout: 8))
        XCTAssertEqual(value("alert-limit"), "0")
        XCTAssertEqual(value("alert-extra"), "0")
        XCTAssertEqual(value("alert-over"), "0")
        XCTAssertEqual(value("alert-perapp"), "0")
        XCTAssertEqual(value("alert-sound"), "1")
        XCTAssertEqual(value("alert-focus"), "0")
        XCTAssertEqual(value("alert-shield"), "0")
        for id in ["alert-extra", "alert-over", "alert-perapp", "alert-sound", "alert-focus"] {
            XCTAssertFalse(toggle(id).isEnabled, "\(id) waits for Limit alerts")
        }
        XCTAssertTrue(toggle("alert-shield").isEnabled, "the block stands alone")
    }

    // A2. The block: its own switch, the release button, and both
    // survive a relaunch.
    func testA2BlockSwitchAndRelease() {
        launchFresh("-screen", "settings")
        XCTAssertTrue(toggle("alert-shield").waitForExistence(timeout: 8))
        XCTAssertFalse(app.buttons["alert-release"].firstMatch.exists)
        flip("alert-shield")
        XCTAssertEqual(value("alert-shield"), "1")
        let release = app.buttons["alert-release"].firstMatch
        XCTAssertTrue(release.waitForExistence(timeout: 3))
        XCTAssertEqual(release.label, "Unblock until tomorrow")
        reveal(release)
        release.tap()
        XCTAssertTrue(app.staticTexts["alert-released"].firstMatch.waitForExistence(timeout: 3))

        relaunch("-screen", "settings")
        XCTAssertTrue(toggle("alert-shield").waitForExistence(timeout: 8))
        XCTAssertEqual(value("alert-shield"), "1", "the block switch is stored")
        XCTAssertTrue(app.staticTexts["alert-released"].firstMatch.exists, "today's release is stored")

        flip("alert-shield")
        XCTAssertEqual(value("alert-shield"), "0")
        XCTAssertFalse(app.staticTexts["alert-released"].firstMatch.exists)
    }

    // A3. "Limit alerts" is one switch shown in two places, and it
    // unlocks the options beneath it; each option stores on its own.
    func testA3MasterUnlocksAndEachOptionPersists() {
        launchFresh("-screen", "target")
        let onTarget = app.switches["Limit alerts"].firstMatch
        XCTAssertTrue(onTarget.waitForExistence(timeout: 8))
        XCTAssertEqual(onTarget.value as? String, "0")
        app.buttons["Settings"].firstMatch.tap()
        XCTAssertTrue(toggle("alert-limit").waitForExistence(timeout: 5))

        flip("alert-limit")
        allowNotificationsIfAsked()
        XCTAssertEqual(value("alert-limit"), "1")
        XCTAssertTrue(toggle("alert-extra").isEnabled)

        // Three on, the sound off, one left alone.
        flip("alert-extra")
        flip("alert-perapp")
        flip("alert-sound")
        flip("alert-focus")
        XCTAssertEqual(value("alert-extra"), "1")
        XCTAssertEqual(value("alert-over"), "0")
        XCTAssertEqual(value("alert-perapp"), "1")
        XCTAssertEqual(value("alert-sound"), "0")
        XCTAssertEqual(value("alert-focus"), "1")

        relaunch("-screen", "target")
        let stored = app.switches["Limit alerts"].firstMatch
        XCTAssertTrue(stored.waitForExistence(timeout: 8))
        XCTAssertEqual(stored.value as? String, "1", "the Target tab shows the same switch")
        app.buttons["Settings"].firstMatch.tap()
        XCTAssertTrue(toggle("alert-limit").waitForExistence(timeout: 5))
        XCTAssertEqual(value("alert-limit"), "1")
        XCTAssertEqual(value("alert-extra"), "1")
        XCTAssertEqual(value("alert-over"), "0")
        XCTAssertEqual(value("alert-perapp"), "1")
        XCTAssertEqual(value("alert-sound"), "0")
        XCTAssertEqual(value("alert-focus"), "1")
    }

    // A4. Weekly mode words the release for the week.
    func testA4WeeklyReleaseWording() {
        launchFresh("-screen", "target")
        let weekly = app.segmentedControls.buttons["Weekly"].firstMatch
        XCTAssertTrue(weekly.waitForExistence(timeout: 8))
        weekly.tap()
        app.buttons["Settings"].firstMatch.tap()
        XCTAssertTrue(toggle("alert-shield").waitForExistence(timeout: 5))
        flip("alert-shield")
        let release = app.buttons["alert-release"].firstMatch
        XCTAssertTrue(release.waitForExistence(timeout: 3))
        XCTAssertEqual(release.label, "Unblock until next week")
    }
}
