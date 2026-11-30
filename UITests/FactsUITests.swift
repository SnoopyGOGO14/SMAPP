// FactsUITests — the pop-up bank on the real app (no `-demo`): the
// Apps tab's fact of the day, stepping on with a tap, and the two
// switches in Settings → Facts. A banner actually carrying a fact
// needs a real iPhone; the choice of line is unit-tested.

import XCTest

final class FactsUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
    }

    private func launchFresh(_ args: String...) {
        app.launchArguments = ["-resetState", "-skipOnboarding"] + args
        app.launch()
    }

    private func reveal(_ element: XCUIElement) {
        var tries = 0
        while !element.isHittable && tries < 8 {
            app.swipeUp(velocity: .slow)
            tries += 1
        }
    }

    private func flip(_ id: String) {
        let element = app.switches[id].firstMatch
        reveal(element)
        element.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap()
    }

    // F1. A fresh install shows a fact on the Apps tab, labelled, and
    // a tap steps on to another line.
    func testF1FactOfTheDayShowsAndStepsOn() {
        launchFresh()
        let card = app.buttons["fact-card"].firstMatch
        XCTAssertTrue(card.waitForExistence(timeout: 8))
        let first = card.label
        XCTAssertTrue(first.contains("Fact of the day"))
        XCTAssertTrue(["Documented", "Reported", "Arithmetic", "Claimed"].contains { first.contains($0) },
                      "the line carries its label")
        reveal(card)
        card.tap()
        let stepped = NSPredicate(format: "label CONTAINS %@", "Another fact")
        expectation(for: stepped, evaluatedWith: card)
        waitForExpectations(timeout: 3)
        XCTAssertNotEqual(card.label, first)
    }

    // F2. The same line all day: a relaunch shows the same fact.
    func testF2SameFactAfterRelaunch() {
        launchFresh()
        let card = app.buttons["fact-card"].firstMatch
        XCTAssertTrue(card.waitForExistence(timeout: 8))
        let first = card.label
        app.terminate()
        app.launchArguments = ["-skipOnboarding"]
        app.launch()
        let again = app.buttons["fact-card"].firstMatch
        XCTAssertTrue(again.waitForExistence(timeout: 8))
        XCTAssertEqual(again.label, first)
    }

    // F3. Settings → Facts → "Fact of the day" off removes the card,
    // and the choice is stored.
    func testF3SwitchRemovesTheCardAndPersists() {
        launchFresh("-screen", "target")
        let link = app.buttons["Settings"].firstMatch
        XCTAssertTrue(link.waitForExistence(timeout: 8))
        link.tap()
        let day = app.switches["fact-day"].firstMatch
        XCTAssertTrue(day.waitForExistence(timeout: 5))
        XCTAssertEqual(day.value as? String, "1", "on by default")
        flip("fact-day")
        XCTAssertEqual(day.value as? String, "0")
        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.tabBars.buttons["Apps"].tap()
        XCTAssertTrue(app.staticTexts["Today"].firstMatch.waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["fact-card"].firstMatch.exists, "the card is gone")

        app.terminate()
        app.launchArguments = ["-skipOnboarding"]
        app.launch()
        XCTAssertTrue(app.staticTexts["Today"].firstMatch.waitForExistence(timeout: 8))
        XCTAssertFalse(app.buttons["fact-card"].firstMatch.exists, "still off after a relaunch")
    }

    // F4. "Fact with each alert" follows Limit alerts: greyed out
    // until alerts are on, then it flips and is stored.
    func testF4FactWithAlertsFollowsTheMaster() {
        launchFresh("-screen", "settings")
        let withAlerts = app.switches["fact-alerts"].firstMatch
        XCTAssertTrue(withAlerts.waitForExistence(timeout: 8))
        XCTAssertEqual(withAlerts.value as? String, "0", "off by default")
        XCTAssertFalse(withAlerts.isEnabled, "waits for Limit alerts")

        flip("alert-limit")
        let allow = XCUIApplication(bundleIdentifier: "com.apple.springboard").buttons["Allow"].firstMatch
        if allow.waitForExistence(timeout: 3) { allow.tap() }
        XCTAssertTrue(withAlerts.isEnabled)
        flip("fact-alerts")
        XCTAssertEqual(withAlerts.value as? String, "1")

        app.terminate()
        app.launchArguments = ["-skipOnboarding", "-screen", "settings"]
        app.launch()
        let stored = app.switches["fact-alerts"].firstMatch
        XCTAssertTrue(stored.waitForExistence(timeout: 8))
        XCTAssertEqual(stored.value as? String, "1", "stored across a relaunch")
    }
}
