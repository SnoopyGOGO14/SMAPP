// ScreenRules — small yes/no and wording decisions the screens make,
// kept pure so each is unit-tested: when totals may be shown, why
// monitoring is idle, when alerts need the person's attention, and the
// stamp that tells the app a new day has begun.

import Foundation

public enum ScreenRules {

    /// Totals are shown only while at least one app is switched on: a
    /// report filtered on no apps would count every app on the phone.
    public static func showsTotals(chosenApps: Int, enabledApps: Int) -> Bool {
        return chosenApps > 0 && enabledApps > 0
    }

    /// The Summary's note in place of the report, or nil to show it.
    public static func summaryNote(chosenApps: Int, enabledApps: Int) -> String? {
        if chosenApps == 0 { return "No apps chosen yet. Choose them on the Apps tab." }
        if enabledApps == 0 { return "Every app is switched off. Switch one on to see totals." }
        return nil
    }

    /// Why monitoring is not running, or nil when it is.
    public static func monitoringIdleReason(
        monitoringOn: Bool,
        hasAccess: Bool,
        enabledApps: Int,
        hasTarget: Bool
    ) -> String? {
        if !monitoringOn { return "Paused" }
        if !hasAccess { return "Needs access" }
        if enabledApps == 0 { return "No apps chosen" }
        if !hasTarget { return "No target set" }
        return nil
    }

    /// Alerts are switched on but iOS will not show them.
    public static func alertsBlockedNote(alertsOn: Bool, notificationsDenied: Bool) -> String? {
        guard alertsOn, notificationsDenied else { return nil }
        return "Notifications are off for this app, so no alert can arrive."
    }

    /// One value per calendar day; a change means the day rolled over.
    public static func dayStamp(now: Date = Date(), calendar: Calendar = .current) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: now)
        return "\(parts.year ?? 0)-\(parts.month ?? 0)-\(parts.day ?? 0)"
    }
}
