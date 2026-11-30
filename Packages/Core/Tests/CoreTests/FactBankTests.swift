import XCTest
@testable import Core

final class FactBankTests: XCTestCase {

    func testEveryLineOfTheBankParses() {
        XCTAssertEqual(FactBank.all.count, 121)
        XCTAssertEqual(FactBank.raw.split(separator: "\n").count, 121, "no line was skipped as malformed")
    }

    func testEveryLineFitsAPopUp() {
        for fact in FactBank.all {
            let words = fact.text.split(separator: " ").count
            XCTAssertLessThanOrEqual(words, 25, fact.text)
            XCTAssertGreaterThanOrEqual(words, 6, fact.text)
            XCTAssertFalse(fact.text.hasSuffix(" "), fact.text)
        }
    }

    func testNoLineAppearsTwice() {
        XCTAssertEqual(Set(FactBank.all.map { $0.text }).count, FactBank.all.count)
    }

    func testEveryThemeIsPresent() {
        for theme in FactBank.Theme.allCases {
            XCTAssertFalse(FactBank.all.filter { $0.theme == theme }.isEmpty, "\(theme)")
        }
        XCTAssertEqual(FactBank.all.filter { $0.theme == .money }.count, 28)
    }

    func testLabelCounts() {
        func count(_ label: FactBank.Label) -> Int { FactBank.all.filter { $0.label == label }.count }
        XCTAssertEqual(count(.documented), 46)
        XCTAssertEqual(count(.reported), 47)
        XCTAssertEqual(count(.arithmetic), 20)
        XCTAssertEqual(count(.claimed), 8)
    }

    func testClaimedLinesAreNeverPlainStatements() {
        // A Claimed line is a question or opens "Some hold that".
        for fact in FactBank.all where fact.label == .claimed {
            XCTAssertTrue(fact.text.hasPrefix("Some hold that") || fact.text.contains("?"), fact.text)
        }
    }

    func testTheRotationShowsEveryFactBeforeAnyRepeats() {
        let run = (1_000..<1_121).compactMap { FactBank.fact(at: $0)?.text }
        XCTAssertEqual(Set(run).count, 121)
        XCTAssertEqual(FactBank.fact(at: 1_000), FactBank.fact(at: 1_121), "then it comes round again")
    }

    func testNegativePositionsStayInRange() {
        XCTAssertNotNil(FactBank.fact(at: -5))
        XCTAssertEqual(FactBank.fact(at: -121), FactBank.fact(at: 0))
    }

    func testTheSameDayShowsTheSameLineAndTheNextDayAnother() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/London") ?? .current
        let morning = calendar.date(from: DateComponents(year: 2026, month: 12, day: 2, hour: 8)) ?? Date()
        let evening = calendar.date(from: DateComponents(year: 2026, month: 12, day: 2, hour: 22)) ?? Date()
        let tomorrow = calendar.date(from: DateComponents(year: 2026, month: 12, day: 3, hour: 8)) ?? Date()
        XCTAssertEqual(FactBank.factOfDay(now: morning, calendar: calendar),
                       FactBank.factOfDay(now: evening, calendar: calendar))
        XCTAssertNotEqual(FactBank.factOfDay(now: morning, calendar: calendar),
                          FactBank.factOfDay(now: tomorrow, calendar: calendar))
        // A tap steps on to another line.
        XCTAssertNotEqual(FactBank.factOfDay(now: morning, calendar: calendar),
                          FactBank.factOfDay(now: morning, calendar: calendar, offset: 1))
    }

    func testAlertsOnOneDayCarryDifferentLinesFromEachOtherAndFromTheDay() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/London") ?? .current
        let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 2, hour: 8)) ?? Date()
        let steps = [50, 75, 90, 100, 125, 150].compactMap {
            FactBank.factForAlert(percent: $0, now: now, calendar: calendar)?.text
        }
        XCTAssertEqual(Set(steps).count, 6)
        XCTAssertFalse(steps.contains(FactBank.factOfDay(now: now, calendar: calendar)?.text ?? ""))
    }
}
