// SharedSettings+Alerts — the alert switches (Settings → Alerts) and
// the block's bookkeeping. Foundation + Core only, so it compiles into
// UsageMonitor. The app writes the switches and the release; the
// monitor writes shieldAppliedFor and the per-app ledger.

import Foundation
import Core

extension SharedSettings {

    public var alertExtraSteps: Bool {
        get { defaults.bool(forKey: SettingsKeys.alertExtraSteps) }
        set { defaults.set(newValue, forKey: SettingsKeys.alertExtraSteps) }
    }

    public var alertOverTarget: Bool {
        get { defaults.bool(forKey: SettingsKeys.alertOverTarget) }
        set { defaults.set(newValue, forKey: SettingsKeys.alertOverTarget) }
    }

    public var alertPerApp: Bool {
        get { defaults.bool(forKey: SettingsKeys.alertPerApp) }
        set { defaults.set(newValue, forKey: SettingsKeys.alertPerApp) }
    }

    /// The Apps tab's fact of the day; on unless switched off.
    public var factOfDay: Bool {
        get { defaults.object(forKey: SettingsKeys.factOfDay) as? Bool ?? true }
        set { defaults.set(newValue, forKey: SettingsKeys.factOfDay) }
    }

    /// Banners carry a fact from the bank instead of the standard line.
    public var factWithAlerts: Bool {
        get { defaults.bool(forKey: SettingsKeys.factWithAlerts) }
        set { defaults.set(newValue, forKey: SettingsKeys.factWithAlerts) }
    }

    /// On unless switched off (the banners have always had a sound).
    public var alertSound: Bool {
        get { defaults.object(forKey: SettingsKeys.alertSound) as? Bool ?? true }
        set { defaults.set(newValue, forKey: SettingsKeys.alertSound) }
    }

    public var alertTimeSensitive: Bool {
        get { defaults.bool(forKey: SettingsKeys.alertTimeSensitive) }
        set { defaults.set(newValue, forKey: SettingsKeys.alertTimeSensitive) }
    }

    public var shieldAtLimit: Bool {
        get { defaults.bool(forKey: SettingsKeys.shieldAtLimit) }
        set { defaults.set(newValue, forKey: SettingsKeys.shieldAtLimit) }
    }

    /// The interval (day or week start) the person lifted the block for.
    public var shieldReleasedFor: Date? {
        get { date(forKey: SettingsKeys.shieldReleasedFor) }
        set { setDate(newValue, forKey: SettingsKeys.shieldReleasedFor) }
    }

    /// The interval the block was last applied in.
    public var shieldAppliedFor: Date? {
        get { date(forKey: SettingsKeys.shieldAppliedFor) }
        set { setDate(newValue, forKey: SettingsKeys.shieldAppliedFor) }
    }

    public var perAppAlertLedger: [String: Double] {
        get { defaults.dictionary(forKey: SettingsKeys.perAppAlertLedger) as? [String: Double] ?? [:] }
        set { defaults.set(newValue, forKey: SettingsKeys.perAppAlertLedger) }
    }

    /// The alert switches as the rules read them.
    public var alertOptions: Core.AlertPlan.Options {
        return Core.AlertPlan.Options(
            limit: alertsEnabled,
            extraSteps: alertExtraSteps,
            overTarget: alertOverTarget
        )
    }

    private func date(forKey key: String) -> Date? {
        guard let seconds = defaults.object(forKey: key) as? Double else { return nil }
        return Date(timeIntervalSince1970: seconds)
    }

    private func setDate(_ date: Date?, forKey key: String) {
        if let date {
            defaults.set(date.timeIntervalSince1970, forKey: key)
        } else {
            defaults.removeObject(forKey: key)
        }
    }
}
