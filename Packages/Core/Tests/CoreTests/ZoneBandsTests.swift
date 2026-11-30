import XCTest
@testable import Core

final class ZoneBandsTests: XCTestCase {

    func testOverallBarShowsThreeBandsInOrder() {
        // Overall bar: marker at 75% of the width, amber from 75% of target.
        let bands = Core.zoneBands(marker: 0.75, amberFraction: 0.75)
        XCTAssertEqual(bands.map { $0.zone }, [.green, .amber, .red])
        XCTAssertEqual(bands[0].start, 0, accuracy: 0.0001)
        XCTAssertEqual(bands[0].end, 0.5625, accuracy: 0.0001)
        XCTAssertEqual(bands[1].end, 0.75, accuracy: 0.0001)
        XCTAssertEqual(bands[2].end, 1, accuracy: 0.0001)
    }

    func testBandsTileTheBarWithNoGap() {
        for amber in [0.5, 0.75, 0.9] {
            let bands = Core.zoneBands(marker: 0.75, amberFraction: amber)
            XCTAssertEqual(bands[0].end, bands[1].start, accuracy: 0.0001)
            XCTAssertEqual(bands[1].end, bands[2].start, accuracy: 0.0001)
        }
    }

    func testBandsFollowTheStoredAmberPoint() {
        let bands = Core.zoneBands(marker: 0.75, amberFraction: 0.5)
        XCTAssertEqual(bands[0].end, 0.375, accuracy: 0.0001)
    }

    func testNoMarkerMeansNoBands() {
        XCTAssertTrue(Core.zoneBands(marker: nil, amberFraction: 0.75).isEmpty)
        XCTAssertTrue(Core.zoneBands(marker: 0, amberFraction: 0.75).isEmpty)
    }

    func testAppBarIsGreenThenAmberThenRedPastTheMarker() {
        XCTAssertEqual(Core.appBarZone(usedMinutes: 31, targetMinutes: 60, amberFraction: 0.75), .green)
        XCTAssertEqual(Core.appBarZone(usedMinutes: 45, targetMinutes: 60, amberFraction: 0.75), .amber)
        XCTAssertEqual(Core.appBarZone(usedMinutes: 60, targetMinutes: 60, amberFraction: 0.75), .amber)
        XCTAssertEqual(Core.appBarZone(usedMinutes: 60.5, targetMinutes: 60, amberFraction: 0.75), .red)
    }

    func testAppWithNoTargetStaysGreen() {
        XCTAssertEqual(Core.appBarZone(usedMinutes: 14, targetMinutes: nil, amberFraction: 0.75), .green)
        XCTAssertEqual(Core.appBarZone(usedMinutes: 300, targetMinutes: nil, amberFraction: 0.75), .green)
    }
}
