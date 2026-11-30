// Filters — builds one DeviceActivityFilter per report context:
// iPhone only, enabled tokens (or a single token), segment and interval
// from Core (PeriodDays for detail periods, SummaryPeriod for Summary).

import Foundation
import DeviceActivity
import FamilyControls
import ManagedSettings
import Core

enum Filters {

    /// The interval a detail period filters on. Week and month come
    /// from Core.PeriodDays — the calendar week from the chosen start
    /// day (the week Home, Summary and the weekly target use; it was
    /// the last seven days) and the calendar month.
    static func interval(for period: Core.Period, calendar: Calendar = .current, now: Date = Date()) -> DateInterval {
        switch period {
        case .hour, .day:
            return calendar.dateInterval(of: .day, for: now)
                ?? DateInterval(start: calendar.startOfDay(for: now), duration: 86_400)
        case .week, .month:
            return Core.PeriodDays.interval(
                month: period == .month,
                weekStartsOn: SharedSettings().weekStartsOn,
                now: now,
                calendar: calendar
            )
        }
    }

    private static func weekToDate(calendar: Calendar, weekStartsOn: Int, now: Date) -> DateInterval {
        let start = Core.PeriodProgress.weekStart(weekStartsOn: weekStartsOn, now: now, calendar: calendar)
        return DateInterval(start: start, end: now)
    }

    private static func make(
        segment: DeviceActivityFilter.SegmentInterval,
        tokens: [ApplicationToken]
    ) -> DeviceActivityFilter {
        return DeviceActivityFilter(
            segment: segment,
            users: .all,
            devices: .init([.iPhone]),
            applications: Set(tokens),
            categories: [],
            webDomains: []
        )
    }

    /// Home card. Daily mode: today against the daily target. Weekly mode:
    /// the calendar week to date (from weekStartsOn) against the weekly
    /// target — the same interval the monitor's weekly activity uses (F5).
    static func homeTotal(enabled: [ApplicationToken], mode: Core.TargetMode) -> DeviceActivityFilter {
        // Named `range`: a local named `interval` shadows interval(for:)
        // and the call below fails to compile.
        let range: DateInterval
        if mode == .weekly {
            range = weekToDate(
                calendar: .current,
                weekStartsOn: SharedSettings().weekStartsOn,
                now: Date()
            )
        } else {
            range = interval(for: .day)
        }
        return make(segment: .daily(during: range), tokens: enabled)
    }

    /// One Home row: that app today.
    static func appRow(token: ApplicationToken) -> DeviceActivityFilter {
        return make(segment: .daily(during: interval(for: .day)), tokens: [token])
    }


    /// App detail: that app, daily segments over the chosen period
    /// (Z3: hourly segments on Daily).
    static func appDetail(token: ApplicationToken, period: Core.Period) -> DeviceActivityFilter {
        let segment: DeviceActivityFilter.SegmentInterval
        switch period {
        case .day, .hour:
            segment = .hourly(during: interval(for: .day))
        case .week, .month:
            segment = .daily(during: interval(for: period))
        }
        return make(segment: segment, tokens: [token])
    }


    /// Summary: enabled apps over a Summary period (08 plan §7).
    static func summary(
        enabled: [ApplicationToken],
        period: Core.SummaryPeriod,
        weekStartsOn: Int
    ) -> DeviceActivityFilter {
        let interval = period.interval(
            calendar: .current,
            weekStartsOn: weekStartsOn,
            now: Date()
        )
        return make(segment: .daily(during: interval), tokens: enabled)
    }

    /// Diagnostics (Part 1): a 35-day daily request over the enabled
    /// apps — the report counts day segments (history depth) and
    /// today's seconds from it.
    static func diagnostics(enabled: [ApplicationToken]) -> DeviceActivityFilter {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let start = calendar.date(byAdding: .day, value: -34, to: today) ?? today
        let interval = DateInterval(start: start, end: Date())
        return make(segment: .daily(during: interval), tokens: enabled)
    }
}
