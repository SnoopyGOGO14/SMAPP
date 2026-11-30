// FactBank — the pop-up facts and which one to show. The lines live
// in FactBankData.swift; this file parses them once and picks: one
// fact per calendar day for the Apps tab, and one per alert for the
// banners. Selection is a fixed rotation, so every fact comes round
// before any repeats and the same day always shows the same line.

import Foundation

public enum FactBank {

    public enum Theme: Int, CaseIterable {
        case time = 1, usage, platforms, attention, data, psychology, accidents, money
    }

    /// How sure the study is of a line (shown beside it in the app).
    public enum Label: String {
        case documented = "Documented"
        case reported = "Reported"
        case arithmetic = "Arithmetic"
        case claimed = "Claimed"

        init?(code: Substring) {
            switch code {
            case "D": self = .documented
            case "R": self = .reported
            case "A": self = .arithmetic
            case "C": self = .claimed
            default: return nil
            }
        }
    }

    public struct Fact: Equatable {
        public let theme: Theme
        public let label: Label
        public let text: String
    }

    /// Every fact, in the study's order. A malformed line is skipped.
    public static let all: [Fact] = raw.split(separator: "\n").compactMap { line in
        let parts = line.split(separator: "|", maxSplits: 2)
        guard parts.count == 3,
              let number = Int(parts[0]), let theme = Theme(rawValue: number),
              let label = Label(code: parts[1]) else { return nil }
        return Fact(theme: theme, label: label, text: String(parts[2]))
    }

    /// Steps through the bank so neighbouring days land on different
    /// themes; 37 shares no factor with the bank's size.
    static let stride = 37

    /// The fact at a position in the rotation (any integer).
    public static func fact(at position: Int) -> Fact? {
        guard !all.isEmpty else { return nil }
        let count = all.count
        let index = ((position * stride) % count + count) % count
        return all[index]
    }

    /// Days since a fixed point — the rotation's position for a date.
    public static func dayNumber(now: Date = Date(), calendar: Calendar = .current) -> Int {
        return calendar.ordinality(of: .day, in: .era, for: now) ?? 0
    }

    /// The Apps tab's line for the day; `offset` steps on when tapped.
    public static func factOfDay(now: Date = Date(), calendar: Calendar = .current, offset: Int = 0) -> Fact? {
        return fact(at: dayNumber(now: now, calendar: calendar) + offset)
    }

    /// The line a banner carries: different alerts on one day differ,
    /// and none repeats the Apps tab's line for that day.
    public static func factForAlert(percent: Int, now: Date = Date(), calendar: Calendar = .current) -> Fact? {
        return fact(at: dayNumber(now: now, calendar: calendar) + 1 + percent / 5)
    }
}
