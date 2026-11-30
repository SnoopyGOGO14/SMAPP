// PeriodDays — the days an App detail chart shows, and the usage for
// each. One definition for the host's filter and the report's chart:
// "week" is the calendar week from weekStartsOn (the same week Home,
// Summary and the weekly target use), "month" is the calendar month.
// Every day of the period gets a bar — a day with no usage is zero,
// not missing — and statistics count only the days that have begun.

import Foundation

public enum PeriodDays {

    /// The start of every day in the calendar week or month holding `now`.
    public static func dayStarts(
        month: Bool,
        weekStartsOn: Int,
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> [Date] {
        let first: Date
        let count: Int
        if month {
            guard let interval = calendar.dateInterval(of: .month, for: now) else { return [] }
            first = interval.start
            count = calendar.range(of: .day, in: .month, for: now)?.count ?? 30
        } else {
            first = PeriodProgress.weekStart(weekStartsOn: weekStartsOn, now: now, calendar: calendar)
            count = 7
        }
        return (0..<count).compactMap { calendar.date(byAdding: .day, value: $0, to: first) }
    }

    /// The whole period as one interval (first day 00:00 to the day
    /// after the last 00:00) — what the host filters on.
    public static func interval(
        month: Bool,
        weekStartsOn: Int,
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> DateInterval {
        let starts = dayStarts(month: month, weekStartsOn: weekStartsOn, now: now, calendar: calendar)
        guard let first = starts.first, let last = starts.last,
              let end = calendar.date(byAdding: .day, value: 1, to: last) else {
            return DateInterval(start: calendar.startOfDay(for: now), duration: 86_400)
        }
        return DateInterval(start: first, end: end)
    }

    public struct Filled: Equatable {
        /// One value per day of the period, zero where nothing was used.
        public let values: [Double]
        /// How many of those days have begun (today included).
        public let elapsed: Int
    }

    /// Lays `totals` (keyed by any moment within a day) over the days.
    public static func fill(
        dayStarts: [Date],
        totals: [Date: Double],
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> Filled {
        var byDay: [Date: Double] = [:]
        for (moment, value) in totals {
            byDay[calendar.startOfDay(for: moment), default: 0] += value
        }
        let today = calendar.startOfDay(for: now)
        return Filled(
            values: dayStarts.map { byDay[$0] ?? 0 },
            elapsed: dayStarts.filter { $0 <= today }.count
        )
    }
}
