// UsageMonitor — woken by the system when a threshold is crossed.
// Parses the event name, runs the sanity guard (iOS 26.x early-fire
// issue), saves lastCheckpoint, then carries out Core.AlertPlan: at
// most one banner per step per interval (AlertLedger, F4), per-app
// banners, and the block at the limit. Weekly mode: only the weekly
// activity alerts or blocks; the daily one keeps saving checkpoints
// (F5). Each kind of alert has its own switch (Settings → Alerts).
// Foundation, DeviceActivity, ManagedSettings and UserNotifications
// only — the ~6 MB memory ceiling allows no more.

import Foundation
import DeviceActivity
import ManagedSettings
import UserNotifications
import Core
import os

final class UsageMonitor: DeviceActivityMonitor {

    private let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "com.YOURORG.socialtimemonitor",
        category: "UsageMonitor"
    )
    private let settings = SharedSettings()

    /// A new day (or week) lifts the block; a restart part-way
    /// through the same interval leaves it alone.
    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        let isWeekly = activity == .weekly
        guard (settings.targetMode == .weekly) == isWeekly else { return }
        let interval = Core.AlertPlan.intervalStart(weekly: isWeekly, weekStartsOn: settings.weekStartsOn)
        if settings.shieldAppliedFor != interval {
            ManagedSettingsStore().shield.applications = nil
        }
    }

    override func eventDidReachThreshold(
        _ event: DeviceActivityEvent.Name,
        activity: DeviceActivityName
    ) {
        super.eventDidReachThreshold(event, activity: activity)

        // Paused in the app: no banner and no block, even if a
        // schedule is still winding down.
        guard settings.monitoringEnabled else { return }

        if let minutes = Core.AlertPlan.perAppMinutes(from: event.rawValue) {
            handlePerApp(name: event.rawValue, targetMinutes: minutes)
            return
        }

        guard let percent = Self.percent(from: event.rawValue) else {
            logger.debug("unrecognised event \(event.rawValue, privacy: .public)")
            return
        }

        let mode = settings.targetMode
        let isWeekly = activity == .weekly

        // F5: in weekly mode the daily activity posts nothing.
        if mode == .weekly && !isWeekly {
            saveCheckpoint(percent: percent)
            return
        }

        guard let target = effectiveTarget(for: mode, isWeekly: isWeekly) else { return }

        let intervalStart = Core.AlertPlan.intervalStart(weekly: isWeekly, weekStartsOn: settings.weekStartsOn)
        let elapsed = Self.minutesSinceIntervalStart(weekly: isWeekly, weekStartsOn: settings.weekStartsOn)

        // Sanity guard: drop events that fire before real usage could have.
        guard Core.Checkpoint.isPlausible(
            percent: percent,
            targetMinutes: target,
            minutesSinceIntervalStart: elapsed
        ) else {
            logger.notice("dropped early event pct \(percent) at \(elapsed) minutes")
            return
        }

        saveCheckpoint(percent: percent)

        // The block has its own switch and does not need alerts on.
        if Core.AlertPlan.shouldShield(
            percent: percent,
            enabled: settings.shieldAtLimit,
            releasedFor: settings.shieldReleasedFor,
            interval: intervalStart
        ) {
            applyShield(interval: intervalStart)
        }

        guard Core.AlertPlan.alerts(percent: percent, options: settings.alertOptions),
              let title = Core.AlertPlan.title(percent: percent, weekly: isWeekly) else { return }

        // Part 2: the kill switch — alerts off entirely while the
        // thresholds are under test.
        if FeatureSwitches.alertsKillSwitch { return }

        // F4: at most one alert per line per interval.
        guard Core.AlertLedger.shouldSend(
            last: settings.lastAlert,
            interval: intervalStart,
            percent: percent
        ) else {
            logger.debug("alert pct \(percent) already sent for this interval")
            return
        }

        // "Fact with each alert": the banner's second line is a fact.
        let fact = settings.factWithAlerts ? Core.FactBank.factForAlert(percent: percent)?.text : nil
        post(title: title, body: fact ?? Core.AlertPlan.body, identifier: "zone.\(percent)")
        settings.lastAlert = Core.AlertRecord(intervalStart: intervalStart, percent: percent)
    }

    /// One app passed its own (daily) target: one banner per app per day.
    private func handlePerApp(name: String, targetMinutes: Int) {
        guard settings.alertsEnabled, settings.alertPerApp, !FeatureSwitches.alertsKillSwitch else { return }
        let elapsed = Self.minutesSinceIntervalStart(weekly: false, weekStartsOn: settings.weekStartsOn)
        guard Core.Checkpoint.isPlausible(
            percent: 100,
            targetMinutes: targetMinutes,
            minutesSinceIntervalStart: elapsed
        ) else {
            logger.notice("dropped early per-app event at \(elapsed) minutes")
            return
        }
        let interval = Core.AlertPlan.intervalStart(weekly: false, weekStartsOn: settings.weekStartsOn)
        let stamp = interval.timeIntervalSince1970
        // Earlier days' entries are dropped as the ledger is rewritten.
        var ledger = settings.perAppAlertLedger.filter { $0.value == stamp }
        guard Core.AlertPlan.shouldSendPerApp(ledger: ledger, name: name, interval: interval) else { return }
        post(title: Core.AlertPlan.perAppTitle, body: Core.AlertPlan.perAppBody, identifier: name)
        ledger[name] = stamp
        settings.perAppAlertLedger = ledger
    }

    /// Shield every monitored app until the next interval, or until the
    /// person lifts the block in Settings.
    private func applyShield(interval: Date) {
        let decoder = PropertyListDecoder()
        let ordered = settings.defaults.data(forKey: SettingsKeys.orderedTokens)
            .flatMap { try? decoder.decode([ApplicationToken].self, from: $0) } ?? []
        var tokens = Set(ordered)
        if let data = settings.defaults.data(forKey: SettingsKeys.enabledTokens),
           let enabled = try? decoder.decode(Set<ApplicationToken>.self, from: data) {
            tokens.formIntersection(enabled)
        }
        guard !tokens.isEmpty else { return }
        ManagedSettingsStore().shield.applications = tokens
        settings.shieldAppliedFor = interval
    }

    // MARK: - Helpers

    private func saveCheckpoint(percent: Int) {
        settings.lastCheckpoint = Core.Checkpoint(date: Date(), percent: percent)
    }

    private func effectiveTarget(for mode: Core.TargetMode, isWeekly: Bool) -> Int? {
        guard let target = settings.targetMinutes else { return nil }
        if isWeekly {
            return mode == .weekly ? target : Core.TargetMath.toWeekly(fromDailyMinutes: target)
        }
        return mode == .daily ? target : Core.TargetMath.toDaily(fromWeeklyMinutes: target)
    }

    private static func percent(from name: String) -> Int? {
        guard name.hasPrefix("pct.") else { return nil }
        return Int(name.dropFirst(4))
    }

    /// Minutes elapsed since the interval began.
    private static func minutesSinceIntervalStart(weekly: Bool, weekStartsOn: Int) -> Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.weekday, .hour, .minute], from: Date())
        let nowMinutes = (components.hour ?? 0) * 60 + (components.minute ?? 0)
        guard weekly else { return nowMinutes }

        let today = components.weekday ?? 1
        var daysElapsed = today - weekStartsOn
        if daysElapsed < 0 { daysElapsed += 7 }
        return daysElapsed * 24 * 60 + nowMinutes
    }

    private func post(title: String, body: String, identifier: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = settings.alertSound ? .default : nil
        content.categoryIdentifier = "zone"
        content.userInfo = ["open": "apps"]
        // "Break through Focus": shown during Focus and Do Not Disturb.
        content.interruptionLevel = settings.alertTimeSensitive ? .timeSensitive : .active

        let request = UNNotificationRequest(
            identifier: "\(identifier).\(UUID().uuidString)",
            content: content,
            trigger: nil
        )
        UNUserNotificationCenter.current().add(request)
    }
}
