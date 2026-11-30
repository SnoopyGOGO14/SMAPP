// AppDetailScene — today's card plus the chosen period card and the two
// stats, for the single app the app filtered on. Weeks and months show
// every day of the calendar period (Core.PeriodDays). Z3: on Daily the
// period card is the day hour by hour (24 hourly segments from the
// filter), with no target rule and hourly stats.

import DeviceActivity
import SwiftUI
import FamilyControls
import Core

struct AppDetailScene: DeviceActivityReportScene {

    let context: DeviceActivityReport.Context = .appDetail
    let content: (AppDetailConfiguration) -> AppDetailCardView

    func makeConfiguration(
        representing data: DeviceActivityResults<DeviceActivityData>
    ) async -> AppDetailConfiguration {
        let settings = SharedSettings()
        let calendar = Calendar.current
        let byToken = await Aggregator.dailySecondsByToken(data)
        let token = settings.detailToken ?? byToken.keys.first

        let daily = (token.flatMap { byToken[$0] } ?? [])
            .sorted { $0.dayStart < $1.dayStart }

        let target = token.flatMap { settings.target(for: $0) }

        if settings.statsPeriod == .day {
            return hourlyConfiguration(daily: daily, target: target, calendar: calendar)
        }
        return periodConfiguration(daily: daily, target: target, calendar: calendar, settings: settings)
    }

    // MARK: - Z3: the day hour by hour

    private func hourlyConfiguration(
        daily: [Aggregator.DayTotal],
        target: Int?,
        calendar: Calendar
    ) -> AppDetailConfiguration {
        var hourSeconds = Array(repeating: 0.0, count: 24)
        for entry in daily {
            let hour = calendar.component(.hour, from: entry.dayStart)
            if (0..<24).contains(hour) {
                hourSeconds[hour] += entry.seconds
            }
        }
        let totalSeconds = hourSeconds.reduce(0, +)
        let stats = Core.HourlyStats.summarize(hours: hourSeconds.map { $0 / 60 })

        let days = hourSeconds.enumerated().map { hour, seconds in
            AppDetailConfiguration.DayValue(
                id: hour,
                label: hour % 6 == 0 ? "\(hour)" : "",
                minutes: seconds / 60,
                isToday: false,
                title: Core.HourlyStats.hourLabel(hour)
            )
        }

        var config = AppDetailConfiguration(
            todayMinutes: totalSeconds / 60,
            todayTargetMinutes: target,
            periodTotalSeconds: Int(totalSeconds),
            periodDays: days,
            // No dashed target rule on the hourly chart.
            periodTargetMinutes: nil,
            dailyAverageMinutes: Int((totalSeconds / 60 / 24).rounded()),
            daysWithinTarget: 0,
            daysCounted: 24
        )
        config.hourly = true
        config.busiestHour = stats.busiestHour
        config.sessionsOver15 = stats.sessionsOver15
        return config
    }

    // MARK: - Weeks and months

    private func periodConfiguration(
        daily: [Aggregator.DayTotal],
        target: Int?,
        calendar: Calendar,
        settings: SharedSettings
    ) -> AppDetailConfiguration {
        // Every day of the calendar week or month gets a bar, zero
        // where the app was not used (Core.PeriodDays). Only days
        // with usage arrive in the data, so first-to-last filling
        // dropped the unused days at either end.
        let now = Date()
        let starts = Core.PeriodDays.dayStarts(
            month: settings.statsPeriod == .month,
            weekStartsOn: settings.weekStartsOn,
            now: now,
            calendar: calendar
        )
        var totals: [Date: Double] = [:]
        for entry in daily {
            totals[entry.dayStart, default: 0] += entry.seconds
        }
        let filled = Core.PeriodDays.fill(dayStarts: starts, totals: totals, now: now, calendar: calendar)
        let daySeconds = zip(starts, filled.values).map { pair in (start: pair.0, seconds: pair.1) }

        let todayStart = calendar.startOfDay(for: now)
        let todaySeconds = daySeconds.last(where: { $0.start == todayStart })?.seconds ?? 0
        let periodSeconds = daySeconds.reduce(0) { $0 + $1.seconds }

        // Statistics count the days that have begun, not the future.
        let stats = Core.periodStats(
            dailyMinutes: daySeconds.prefix(filled.elapsed).map { Int(($0.seconds / 60).rounded()) },
            targetMinutes: target ?? Int.max
        )

        let initials = calendar.veryShortWeekdaySymbols.map { symbol in
            String(symbol.prefix(1))
        }
        let inWeek = settings.statsPeriod != .month
        // W7: the focused line's name — "Sun" on weeks, "12 Nov" on
        // months (single initials were ambiguous: two S days, two T).
        let titleFormatter = DateFormatter()
        titleFormatter.dateFormat = inWeek ? "EEE" : "d MMM"

        let days = daySeconds.enumerated().map { index, entry in
            AppDetailConfiguration.DayValue(
                id: index,
                label: Core.DayAxis.label(
                    for: index,
                    inWeek: inWeek,
                    weekdayInitials: initials,
                    weekdayIndex: calendar.component(.weekday, from: entry.start) - 1
                ),
                minutes: entry.seconds / 60,
                isToday: entry.start == todayStart,
                title: titleFormatter.string(from: entry.start)
            )
        }

        return AppDetailConfiguration(
            todayMinutes: todaySeconds / 60,
            todayTargetMinutes: target,
            periodTotalSeconds: Int(periodSeconds),
            periodDays: days,
            periodTargetMinutes: target,
            dailyAverageMinutes: stats.dailyAverageMinutes,
            daysWithinTarget: target == nil ? 0 : stats.daysWithinTarget,
            daysCounted: stats.daysCounted
        )
    }
}
