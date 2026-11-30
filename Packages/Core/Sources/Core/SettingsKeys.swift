// SettingsKeys — App Group UserDefaults keys, exactly as named in the spec's
// data model table. Written by the main app only, except lastCheckpoint,
// which is written by UsageMonitor.
// These strings are the on-disk contract; never rename them once shipped.

import Foundation

public enum SettingsKeys {
    /// Data — encoded FamilyActivitySelection (every app the user picked).
    public static let selection = "selection"
    /// Data — encoded Set<ApplicationToken> (apps whose switch is on).
    public static let enabledTokens = "enabledTokens"
    /// Bool — master switch.
    public static let monitoringEnabled = "monitoringEnabled"
    /// String — TargetMode raw value, "daily" or "weekly".
    public static let targetMode = "targetMode"
    /// Int — target in minutes for the chosen mode.
    public static let targetMinutes = "targetMinutes"
    /// Double — where amber begins, default 0.75.
    public static let amberFraction = "amberFraction"
    /// Bool — zone notifications on or off.
    public static let alertsEnabled = "alertsEnabled"
    /// Int — week start day, 1 (Sunday) … 7 (Saturday). Follows device locale.
    public static let weekStartsOn = "weekStartsOn"
    /// String — last monitoring start error, written by the main app.
    public static let lastMonitoringError = "lastMonitoringError"
    /// String — the Diagnostics screen's write/read App Group echo.
    public static let diagnosticsTimestamp = "diagnosticsTimestamp"
    /// Int — history depth the extension reported (set by the person
    /// from Diagnostics; gates the Monthly tab, Part 2).
    public static let historyDays = "historyDays"
    /// Data — encoded AlertRecord. Written by UsageMonitor only.
    public static let lastAlert = "lastAlert"
    /// Data — encoded Checkpoint. Written by UsageMonitor only; approximate
    /// reading for recap messages and the future widget.
    public static let lastCheckpoint = "lastCheckpoint"
    /// Data — encoded [ApplicationToken]. Row order and donut colour index.
    public static let orderedTokens = "orderedTokens"
    /// Data — encoded array of token + minutes. Optional daily target per app.
    public static let appTargets = "appTargets"
    /// Data — encoded ApplicationToken. App whose detail screen is open.
    public static let detailToken = "detailToken"
    /// String — "today" | "week" | "month". Period on App detail.
    public static let statsPeriod = "statsPeriod"
    /// String — "daily" | "weekly" | "monthly" | "yearly". Summary tab.
    public static let summaryPeriod = "summaryPeriod"
    /// Double — days since epoch at midnight; the chosen day pill.
    public static let summaryDay = "summaryDay"

    // Alert switches (Settings → Alerts). All Bool, all default off.
    /// Banners at 50% and 90%.
    public static let alertExtraSteps = "alertExtraSteps"
    /// Banners at 125% and 150%.
    public static let alertOverTarget = "alertOverTarget"
    /// A banner when one app passes its own target.
    public static let alertPerApp = "alertPerApp"
    /// The Apps tab shows a fact each day. Default on.
    public static let factOfDay = "factOfDay"
    /// Banners carry a fact as their second line. Default off.
    public static let factWithAlerts = "factWithAlerts"
    /// Banners play the alert sound. Default on.
    public static let alertSound = "alertSound"
    /// Banners break through Focus (time-sensitive).
    public static let alertTimeSensitive = "alertTimeSensitive"
    /// Shield the monitored apps once the overall target is reached.
    public static let shieldAtLimit = "shieldAtLimit"
    /// Double — interval start the person lifted the block for.
    public static let shieldReleasedFor = "shieldReleasedFor"
    /// Double — interval start the block was applied in. UsageMonitor.
    public static let shieldAppliedFor = "shieldAppliedFor"
    /// [String: Double] — per-app event name → interval it alerted in.
    public static let perAppAlertLedger = "perAppAlertLedger"
}
