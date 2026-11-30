// MonitoringScheduler — starts and restarts DeviceActivity monitoring.
// Daily mode: one repeating midnight-to-midnight activity with the six
// checkpoint events. Weekly mode: a second activity spanning the user's
// calendar week with thresholds on the weekly target (and the daily
// activity posts no alerts — F5). Restart only when a setting that
// affects monitoring changes, or to top up a missing activity (F4);
// failures are logged and recorded for Settings (F6). Also builds the
// alert events Core.AlertPlan asks for and lifts the block.

import Foundation
import DeviceActivity
import FamilyControls
import ManagedSettings
import Core
import os

@MainActor
final class MonitoringScheduler {

    static let shared = MonitoringScheduler()

    private let center = DeviceActivityCenter()
    private var restartTask: Task<Void, Never>?
    /// Restarts caused by a settings change since launch (Diagnostics
    /// shows it; the UI tests read it). A screen merely appearing must
    /// leave it alone.
    private(set) var settingsRestarts = 0
    private let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "com.YOURORG.socialtimemonitor",
        category: "MonitoringScheduler"
    )

    /// Coalesce several rapid settings changes into one restart.
    func restartDebounced() {
        restartTask?.cancel()
        restartTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            guard !Task.isCancelled else { return }
            self?.settingsRestarts += 1
            self?.restart()
        }
    }

    /// F4: on launch, only start monitoring if an expected activity is
    /// missing — never restart unconditionally.
    func topUpIfMissing() {
        let settings = SharedSettings()
        let running = center.activities
        let expected: Set<DeviceActivityName> = settings.targetMode == .weekly
            ? [.daily, .weekly]
            : [.daily]
        if !expected.isSubset(of: running) {
            restart()
        }
    }

    func restart() {
        let settings = SharedSettings()
        // Any change that restarts monitoring lifts the block; if the
        // limit is still passed, the monitor applies it again.
        clearShield()
        let enabled = settings.enabledTokens
        guard settings.monitoringEnabled, !enabled.isEmpty, let target = settings.targetMinutes else {
            stop()
            return
        }

        // Cleared once here, not per schedule: the weekly start used
        // to erase a failure the daily start had just recorded.
        settings.lastMonitoringError = nil
        let tokens = Set(enabled)
        let mode = settings.targetMode
        let dailyTarget = mode == .daily ? target : Core.TargetMath.toDaily(fromWeeklyMinutes: target)

        // Daily activity: always on; checkpoints for recaps, alerts only
        // in daily mode (F5).
        let dailySchedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 0, minute: 0),
            intervalEnd: DateComponents(hour: 23, minute: 59),
            repeats: true
        )
        let extraSteps = settings.alertsEnabled && settings.alertExtraSteps
        var dailyEvents = Self.events(tokens: tokens, targetMinutes: dailyTarget, extraSteps: extraSteps)
        // Per-app targets are daily, so their events ride on the daily
        // activity in either mode.
        if settings.alertsEnabled && settings.alertPerApp {
            dailyEvents.merge(Self.perAppEvents(targets: settings.appTargets, enabled: tokens)) { first, _ in first }
        }
        start(.daily, during: dailySchedule, events: dailyEvents)

        // Weekly activity (weekly mode only): the calendar week.
        if mode == .weekly {
            let weekStart = settings.weekStartsOn
            let weekEnd = ((weekStart + 5) % 7) + 1
            let weeklySchedule = DeviceActivitySchedule(
                intervalStart: DateComponents(hour: 0, minute: 0, weekday: weekStart),
                intervalEnd: DateComponents(hour: 23, minute: 59, weekday: weekEnd),
                repeats: true
            )
            start(.weekly, during: weeklySchedule,
                  events: Self.events(tokens: tokens, targetMinutes: target, extraSteps: extraSteps))
        } else {
            center.stopMonitoring([.weekly])
        }
    }

    private func start(
        _ name: DeviceActivityName,
        during schedule: DeviceActivitySchedule,
        events: [DeviceActivityEvent.Name: DeviceActivityEvent]
    ) {
        do {
            try center.startMonitoring(name, during: schedule, events: events)
        } catch {
            // F6: visible, not swallowed.
            logger.error("startMonitoring \(name.rawValue, privacy: .public) failed: \(String(describing: error), privacy: .public)")
            SharedSettings().lastMonitoringError = "\(name.rawValue): \(error) — \(Date())"
        }
    }

    func stop() {
        center.stopMonitoring([.daily, .weekly])
        clearShield()
    }

    // MARK: - The block (Settings → Alerts → Block apps at the limit)

    func clearShield() {
        ManagedSettingsStore().shield.applications = nil
    }

    /// The person lifts the block for the rest of the day (or week).
    func releaseShield() {
        let settings = SharedSettings()
        settings.shieldReleasedFor = Core.AlertPlan.intervalStart(
            weekly: settings.targetMode == .weekly,
            weekStartsOn: settings.weekStartsOn
        )
        clearShield()
    }

    // MARK: - Events

    /// The checkpoint events at 25–150% of the target (plus 90% with
    /// extra steps on), named "pct.<n>".
    static func events(
        tokens: Set<ApplicationToken>,
        targetMinutes: Int,
        extraSteps: Bool = false
    ) -> [DeviceActivityEvent.Name: DeviceActivityEvent] {
        var events: [DeviceActivityEvent.Name: DeviceActivityEvent] = [:]
        for percent in Core.AlertPlan.eventPercents(extraSteps: extraSteps) {
            let minutes = Core.Checkpoint.thresholdMinutes(percent: percent, targetMinutes: targetMinutes)
            events[.init("pct.\(percent)")] = DeviceActivityEvent(
                applications: tokens,
                categories: [],
                webDomains: [],
                threshold: DateComponents(hour: minutes / 60, minute: minutes % 60),
                includesPastActivity: true
            )
        }
        return events
    }

    /// One event per app that has its own target and is switched on,
    /// at that target, named by Core.AlertPlan.
    static func perAppEvents(
        targets: [SharedSettings.AppTarget],
        enabled: Set<ApplicationToken>
    ) -> [DeviceActivityEvent.Name: DeviceActivityEvent] {
        var events: [DeviceActivityEvent.Name: DeviceActivityEvent] = [:]
        for (index, target) in targets.enumerated() where enabled.contains(target.token) {
            let name = Core.AlertPlan.perAppEventName(index: index, minutes: target.minutes)
            events[.init(name)] = DeviceActivityEvent(
                applications: [target.token],
                categories: [],
                webDomains: [],
                threshold: DateComponents(hour: target.minutes / 60, minute: target.minutes % 60),
                includesPastActivity: true
            )
        }
        return events
    }
}
