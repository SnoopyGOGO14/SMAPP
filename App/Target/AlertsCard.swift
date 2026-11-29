// AlertsCard — Settings → Alerts. Every kind of alert sits behind its
// own switch: the limit banners (the master), extra steps, over-target
// reminders, per-app alerts, the sound, breaking through Focus, and
// the block at the limit. The rules live in Core.AlertPlan; this card
// only stores the switches and restarts monitoring when the set of
// scheduled events changes.

import SwiftUI
import Core

struct AlertsCard: View {

    /// The switches below the master, as one value: one change handler.
    struct Switches: Equatable {
        var extraSteps = false
        var overTarget = false
        var perApp = false
        var sound = true
        var timeSensitive = false
        var shield = false
    }

    @Environment(AppState.self) private var appState
    @State private var switches = Switches()
    @State private var released = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Alerts")
                .font(.headline)
                .foregroundStyle(Color("PrimaryText"))
            VStack(spacing: 0) {
                masterRow
                alertRows
                    .disabled(!appState.alertsEnabled)
                    .opacity(appState.alertsEnabled ? 1 : 0.45)
                blockRows
            }
            .background(Color("Card"), in: RoundedRectangle(cornerRadius: 24))
        }
        .onAppear(perform: load)
        .onChange(of: switches) { _, new in
            save(new)
        }
        .onChange(of: appState.alertsEnabled) { _, on in
            if on { NotificationManager.shared.requestPermissionIfNeeded() }
            guard appState.settings.alertsEnabled != on else { return }
            appState.settings.alertsEnabled = on
            MonitoringScheduler.shared.restartDebounced()
        }
    }

    private var masterRow: some View {
        @Bindable var state = appState
        return row("Limit alerts", "At 75% and 100% of the target",
                   isOn: $state.alertsEnabled, id: "alert-limit")
    }

    @ViewBuilder
    private var alertRows: some View {
        divider
        row("Extra steps", "Also at 50% and 90%",
            isOn: $switches.extraSteps, id: "alert-extra")
        divider
        row("Over-target reminders", "Also at 125% and 150%",
            isOn: $switches.overTarget, id: "alert-over")
        divider
        row("Per-app alerts", "When one app passes its own target",
            isOn: $switches.perApp, id: "alert-perapp")
        divider
        row("Alert sound", "Play a sound with each alert",
            isOn: $switches.sound, id: "alert-sound")
        divider
        row("Break through Focus", "Show alerts during Focus and Do Not Disturb",
            isOn: $switches.timeSensitive, id: "alert-focus")
    }

    @ViewBuilder
    private var blockRows: some View {
        divider
        row("Block apps at the limit", "Shield the monitored apps once the target is reached",
            isOn: $switches.shield, id: "alert-shield")
        if switches.shield {
            divider
            releaseRow
        }
    }

    /// Lifts the block for the rest of the day (or week); it returns
    /// with the next one.
    private var releaseRow: some View {
        HStack {
            if released {
                Text("Unblocked \(untilWhen)")
                    .font(.subheadline)
                    .foregroundStyle(Color("SecondaryText"))
                    .accessibilityIdentifier("alert-released")
            } else {
                Button("Unblock \(untilWhen)") {
                    MonitoringScheduler.shared.releaseShield()
                    released = true
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color("PrimaryText"))
                .accessibilityIdentifier("alert-release")
            }
            Spacer()
        }
        .frame(minHeight: 44)
        .padding(.horizontal, 16)
    }

    private var untilWhen: String {
        return appState.targetMode == .weekly ? "until next week" : "until tomorrow"
    }

    private var divider: some View {
        Divider().overlay(Color("Divider"))
    }

    private func row(_ title: String, _ caption: String, isOn: Binding<Bool>, id: String) -> some View {
        Toggle(isOn: isOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(caption)
                    .font(.footnote)
                    .foregroundStyle(Color("SecondaryText"))
            }
        }
        .tint(.green)
        .padding(16)
        .accessibilityIdentifier(id)
    }

    // MARK: - Storage

    private var stored: Switches {
        let settings = appState.settings
        return Switches(
            extraSteps: settings.alertExtraSteps,
            overTarget: settings.alertOverTarget,
            perApp: settings.alertPerApp,
            sound: settings.alertSound,
            timeSensitive: settings.alertTimeSensitive,
            shield: settings.shieldAtLimit
        )
    }

    private func load() {
        switches = stored
        let settings = appState.settings
        let interval = Core.AlertPlan.intervalStart(
            weekly: settings.targetMode == .weekly,
            weekStartsOn: settings.weekStartsOn
        )
        released = settings.shieldReleasedFor == interval
    }

    private func save(_ new: Switches) {
        let old = stored
        guard new != old else { return }
        let settings = appState.settings
        settings.alertExtraSteps = new.extraSteps
        settings.alertOverTarget = new.overTarget
        settings.alertPerApp = new.perApp
        settings.alertSound = new.sound
        settings.alertTimeSensitive = new.timeSensitive
        settings.shieldAtLimit = new.shield
        // Only these change which events are scheduled, or the block.
        if new.extraSteps != old.extraSteps || new.perApp != old.perApp || new.shield != old.shield {
            MonitoringScheduler.shared.restartDebounced()
        }
    }
}
