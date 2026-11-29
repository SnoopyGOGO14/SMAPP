// AlertPlan — which threshold events exist, which of them alert, what
// each alert says, and when the block applies. Pure, so every rule is
// unit-tested; the scheduler and UsageMonitor only carry them out.
// Each kind of alert sits behind its own switch (Settings → Alerts).

import Foundation

public enum AlertPlan {

    /// The alert switches, as stored.
    public struct Options: Equatable {
        /// 75% and 100% of the overall target — the master switch.
        public var limit: Bool
        /// 50% and 90%.
        public var extraSteps: Bool
        /// 125% and 150%.
        public var overTarget: Bool

        public init(limit: Bool = false, extraSteps: Bool = false, overTarget: Bool = false) {
            self.limit = limit
            self.extraSteps = extraSteps
            self.overTarget = overTarget
        }
    }

    /// The one threshold the six checkpoints do not already carry.
    public static let extraStepPercent = 90

    /// Percentages to schedule: the checkpoints, plus 90 with extra steps.
    public static func eventPercents(extraSteps: Bool) -> [Int] {
        guard extraSteps else { return Checkpoint.checkpointPercents }
        return (Checkpoint.checkpointPercents + [extraStepPercent]).sorted()
    }

    /// Whether crossing `percent` posts a banner. Nothing alerts with
    /// the master switch off.
    public static func alerts(percent: Int, options: Options) -> Bool {
        guard options.limit else { return false }
        switch percent {
        case 75, 100: return true
        case 50, 90: return options.extraSteps
        case 125, 150: return options.overTarget
        default: return false
        }
    }

    public static func title(percent: Int, weekly: Bool) -> String? {
        let span = weekly ? "this week's" : "today's"
        switch percent {
        case 50: return "Half of \(span) target used"
        case 75: return "About three-quarters of \(span) target used"
        case 90: return "Nearly at \(span) target"
        case 100: return "\(weekly ? "This week's" : "Today's") target reached"
        case 125: return "A quarter over \(span) target"
        case 150: return "Half as much again as \(span) target"
        default: return nil
        }
    }

    public static let body = "Figures are approximate — open the app for the accurate total."

    // MARK: - Per-app alerts

    /// The monitor cannot learn an app's name, so the banner cannot
    /// say which app; the Apps tab shows it.
    public static let perAppTitle = "One of your apps has reached its own target"
    public static let perAppBody = "Open the app to see which one."

    /// "app.<position>.<target minutes>" — the minutes ride in the name
    /// so the monitor can run its sanity guard without the token.
    public static func perAppEventName(index: Int, minutes: Int) -> String {
        return "app.\(index).\(minutes)"
    }

    public static func perAppMinutes(from name: String) -> Int? {
        let parts = name.split(separator: ".")
        guard parts.count == 3, parts[0] == "app", Int(parts[1]) != nil,
              let minutes = Int(parts[2]), minutes > 0 else { return nil }
        return minutes
    }

    /// One banner per app per interval. The ledger maps an event name
    /// to the interval (seconds since 1970) it last alerted in.
    public static func shouldSendPerApp(ledger: [String: Double], name: String, interval: Date) -> Bool {
        return ledger[name] != interval.timeIntervalSince1970
    }

    // MARK: - The block

    /// The block applies from 100% on, unless the person lifted it for
    /// this interval.
    public static func shouldShield(percent: Int, enabled: Bool, releasedFor: Date?, interval: Date) -> Bool {
        guard enabled, percent >= 100 else { return false }
        return releasedFor != interval
    }

    // MARK: - Intervals

    /// The interval an alert belongs to: midnight for the daily
    /// schedule, the week's first day 00:00 for the weekly one (F5).
    public static func intervalStart(
        weekly: Bool,
        weekStartsOn: Int,
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> Date {
        let today = calendar.startOfDay(for: now)
        guard weekly else { return today }
        let weekday = calendar.component(.weekday, from: today)
        var daysBack = weekday - weekStartsOn
        if daysBack < 0 { daysBack += 7 }
        return calendar.date(byAdding: .day, value: -daysBack, to: today) ?? today
    }
}
