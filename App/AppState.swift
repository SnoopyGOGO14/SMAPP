// AppState — the app's observable model. Loads from and saves through
// SharedSettings; owns authorisation state, the selection, targets and
// the chosen period.

import Foundation
import SwiftUI
import FamilyControls
import ManagedSettings
import DeviceActivity
import Core

@MainActor
@Observable
final class AppState {

    var authorizationStatus: AuthorizationStatus = .notDetermined
    var selection = FamilyActivitySelection(includeEntireCategory: true)
    var orderedTokens: [ApplicationToken] = []
    var enabledTokens: [ApplicationToken] = []
    var appTargets: [SharedSettings.AppTarget] = []
    var monitoringEnabled = true
    /// Observed, so the Target tab and Settings show the same switch.
    var alertsEnabled = false
    /// Observed, so the Apps tab follows the switch in Settings.
    var factOfDayOn = true
    var targetMode: Core.TargetMode = .daily
    var targetMinutes: Int? = 180
    /// Observed, so the Target caption follows a change in Settings
    /// (read straight from the store it went stale — UI test L8).
    var amberFraction = 0.75
    var statsPeriod: Core.Period = .day
    var showOnboarding: Bool

    let settings = SharedSettings()

    init() {
        #if DEBUG
        // UI tests: each launch with -resetState starts clean.
        if DemoMode.resetState {
            settings.defaults.removePersistentDomain(forName: AppGroupConfig.groupID)
        }
        // Part 2.2: live-path captures skip onboarding once.
        if DemoMode.skipOnboarding {
            settings.onboardingCompleted = true
        }
        #endif
        showOnboarding = !settings.onboardingCompleted
        #if DEBUG
        // The demo onboarding screen always opens, whatever is stored.
        if DemoMode.isEnabled && DemoMode.screen == "onboarding" {
            showOnboarding = true
        }
        #endif
        load()
    }

    // MARK: - Loading

    func load() {
        orderedTokens = settings.orderedTokens
        enabledTokens = settings.enabledTokens
        appTargets = settings.appTargets
        monitoringEnabled = settings.monitoringEnabled
        targetMode = settings.targetMode
        targetMinutes = settings.targetMinutes
        amberFraction = settings.amberFraction
        alertsEnabled = settings.alertsEnabled
        factOfDayOn = settings.factOfDay
        statsPeriod = settings.statsPeriod
        if let saved = settings.selection {
            selection = saved
        }
    }

    // MARK: - Authorisation

    func refreshAuthorizationStatus() {
        authorizationStatus = AuthorizationCenter.shared.authorizationStatus
    }

    func requestAuthorization() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
        } catch {
            // Denied or failed; the banner explains and offers a retry.
        }
        refreshAuthorizationStatus()
    }

    var hasAccess: Bool {
        return authorizationStatus == .approved
    }

    // MARK: - Selection

    /// Called whenever the picker's selection changes (one listener,
    /// at the app's root). Core.SelectionMerge holds the rules: kept
    /// apps keep their order and switch, new apps arrive switched on,
    /// removed apps leave everything. Monitoring then restarts so the
    /// thresholds count the new set.
    func syncFromSelection() {
        let merged = Core.SelectionMerge.merge(
            ordered: orderedTokens,
            enabled: enabledTokens,
            targets: appTargets.map { ($0.token, $0.minutes) },
            available: Array(selection.applicationTokens)
        )
        orderedTokens = merged.ordered
        enabledTokens = merged.enabled
        appTargets = merged.targets.map { SharedSettings.AppTarget(token: $0.token, minutes: $0.minutes) }
        settings.orderedTokens = orderedTokens
        settings.enabledTokens = enabledTokens
        settings.appTargets = appTargets
        settings.selection = selection
        MonitoringScheduler.shared.restartDebounced()
    }

    // MARK: - Per-app

    func isEnabled(_ token: ApplicationToken) -> Bool {
        return enabledTokens.contains(token)
    }

    func setEnabled(_ token: ApplicationToken, _ on: Bool) {
        if on {
            if !enabledTokens.contains(token) { enabledTokens.append(token) }
        } else {
            enabledTokens.removeAll { $0 == token }
        }
        settings.enabledTokens = enabledTokens
        MonitoringScheduler.shared.restartDebounced()
    }

    func target(for token: ApplicationToken) -> Int? {
        return appTargets.first { $0.token == token }?.minutes
    }

    func setTarget(_ token: ApplicationToken, minutes: Int?) {
        appTargets.removeAll { $0.token == token }
        if let minutes, minutes > 0 {
            appTargets.append(SharedSettings.AppTarget(token: token, minutes: minutes))
        }
        settings.appTargets = appTargets
        // Per-app alerts are scheduled from these targets.
        MonitoringScheduler.shared.restartDebounced()
    }

    // MARK: - Overall target

    func setTargetMode(_ mode: Core.TargetMode) {
        // Unchanged: nothing to store and no reason to restart.
        guard mode != targetMode else { return }
        if let current = targetMinutes {
            switch mode {
            case .weekly:
                targetMinutes = Core.TargetMath.toWeekly(fromDailyMinutes: current)
            case .daily:
                targetMinutes = Core.TargetMath.toDaily(fromWeeklyMinutes: current)
            }
        }
        targetMode = mode
        settings.targetMode = mode
        settings.targetMinutes = targetMinutes
        MonitoringScheduler.shared.restartDebounced()
    }

    func setTargetMinutes(_ minutes: Int?) {
        // Unchanged (the stepper settling on appear): no restart —
        // a restart lifts the block and re-arms every threshold.
        guard minutes != targetMinutes else { return }
        targetMinutes = minutes
        settings.targetMinutes = minutes
        MonitoringScheduler.shared.restartDebounced()
    }

    /// The master switch: off stops the schedules (and lifts the
    /// block); on starts them again.
    func setMonitoringEnabled(_ on: Bool) {
        monitoringEnabled = on
        guard settings.monitoringEnabled != on else { return }
        settings.monitoringEnabled = on
        MonitoringScheduler.shared.restartDebounced()
    }

    /// The weekly schedule and the week's totals follow this day.
    func setWeekStartsOn(_ weekday: Int) {
        guard settings.weekStartsOn != weekday else { return }
        settings.weekStartsOn = weekday
        MonitoringScheduler.shared.restartDebounced()
    }

    func setAmberFraction(_ fraction: Double) {
        amberFraction = fraction
        settings.amberFraction = fraction
    }

    // MARK: - Period

    func setStatsPeriod(_ period: Core.Period) {
        statsPeriod = period
        settings.statsPeriod = period
    }

    // MARK: - Onboarding

    func completeOnboarding() {
        settings.onboardingCompleted = true
        showOnboarding = false
        syncFromSelection()
    }

    // MARK: - Day rollover (Block I8)

    /// The tabs are rebuilt when this changes, so every report asks
    /// for the new day's interval (nothing read it before).
    private(set) var dayStamp = Core.ScreenRules.dayStamp()

    /// Called every minute while open and on each return to the front.
    func refreshDay() {
        let today = Core.ScreenRules.dayStamp()
        if today != dayStamp { dayStamp = today }
    }

    func startDayRolloverWatch() {
        Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.refreshDay() }
        }
    }
}
