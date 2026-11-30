// TargetScreen — overall target (daily or weekly, presets, custom
// stepper), master Monitoring switch, alerts and recaps switches, and a
// link to Settings.

import SwiftUI
import UserNotifications
import Core

struct TargetScreen: View {

    @Environment(AppState.self) private var appState
    @State private var customMinutes: Int = 180

    private static let dailyPresets = [60, 120, 180, 240]
    private static let dailyPresetTitles = ["1h", "2h", "3h", "4h"]

    var body: some View {
        @Bindable var state = appState

        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Target")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(Color("PrimaryText"))
                    .padding(.top, 24)

                Picker("Mode", selection: modeBinding) {
                    Text("Daily").tag(Core.TargetMode.daily)
                    Text("Weekly").tag(Core.TargetMode.weekly)
                }
                .pickerStyle(.segmented)
                .frame(height: 40)

                targetCard

                VStack(spacing: 0) {
                    Toggle(isOn: $state.monitoringEnabled) {
                        Text("Monitoring")
                            .font(.subheadline.weight(.semibold))
                    }
                    .tint(.green)
                    .padding(16)
                    .onChange(of: appState.monitoringEnabled) { _, on in
                        // Stops or starts the schedules — the switch
                        // used to store a flag and nothing else.
                        appState.setMonitoringEnabled(on)
                    }

                    Divider().overlay(Color("Divider"))

                    Toggle(isOn: $state.alertsEnabled) {
                        Text("Limit alerts")
                            .font(.subheadline.weight(.semibold))
                    }
                    .tint(.green)
                    .padding(16)
                    .onChange(of: appState.alertsEnabled) { _, on in
                        if on { NotificationManager.shared.requestPermissionIfNeeded() }
                        guard appState.settings.alertsEnabled != on else { return }
                        appState.settings.alertsEnabled = on
                        MonitoringScheduler.shared.restartDebounced()
                    }

                    NavigationLink {
                        SettingsScreen()
                    } label: {
                        HStack {
                            Text("Settings")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Color("PrimaryText"))
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.footnote)
                                .foregroundStyle(Color("SecondaryText"))
                        }
                        .padding(16)
                        .contentShape(Rectangle())
                    }
                }
                .background(Color("Card"), in: RoundedRectangle(cornerRadius: 24))
            }
            .padding(.horizontal, 20)
        }
        .background(Color("Ground"))
        .navigationBarHidden(true)
        .onAppear {
            customMinutes = appState.targetMinutes ?? 180
        }
        #if DEBUG
        .onAppear { DemoMarker.mark("target") }
        #endif
    }

    #if DEBUG
    private var modeBinding: Binding<Core.TargetMode> {
        if DemoMode.isEnabled {
            return .constant(.daily)
        }
        return Binding(
            get: { appState.targetMode },
            set: { appState.setTargetMode($0) }
        )
    }
    #else
    private var modeBinding: Binding<Core.TargetMode> {
        Binding(
            get: { appState.targetMode },
            set: { appState.setTargetMode($0) }
        )
    }
    #endif

    private var targetCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                ForEach(Array(Self.dailyPresets.enumerated()), id: \.offset) { index, preset in
                    // V7: selected preset filled, others outlined; demo
                    // mode shows the demo state (Daily, 3h).
                    Button(Self.dailyPresetTitles[index]) {
                        let weekly = appState.targetMode == .weekly
                        let value = weekly ? Core.TargetMath.toWeekly(fromDailyMinutes: preset) : preset
                        appState.setTargetMinutes(value)
                        customMinutes = value
                    }
                    .buttonStyle(.preset(isSelected(preset: preset)))
                    .accessibilityIdentifier("target-preset-\(preset)")
                    .accessibilityAddTraits(isSelected(preset: preset) ? [.isSelected] : [])
                    .animation(.easeInOut(duration: 0.3), value: isSelected(preset: preset))
                }
            }

            Stepper(stepperLabel, value: $customMinutes, in: 15...5040, step: 15)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Color("PrimaryText"))
                .onChange(of: customMinutes) { _, newValue in
                    appState.setTargetMinutes(newValue)
                }
                // The stepper follows a mode switch's converted figure
                // (it used to keep the daily number in weekly mode).
                .onChange(of: appState.targetMode) { _, _ in
                    customMinutes = appState.targetMinutes ?? 180
                }

            Text(zonePreviewLine)
                .font(.footnote)
                .foregroundStyle(Color("SecondaryText"))
        }
        .padding(22)
        .background(Color("Card"), in: RoundedRectangle(cornerRadius: 24))
    }

    private var stepperLabel: String {
        // Test 13/honesty: the label reflects the stored target in demo
        #if DEBUG
        if DemoMode.isEnabled, let target = appState.targetMinutes {
            return DurationFormat.short(minutes: target) + " a day"
        }
        #endif
        return appState.targetMinutes.map { DurationFormat.short(minutes: $0) } ?? "No target"
    }

    /// V7: which preset reads as selected — demo mode is always Daily
    /// and follows the stored target (3h on a fresh install).
    private func isSelected(preset: Int) -> Bool {
        #if DEBUG
        if DemoMode.isEnabled {
            return preset == (appState.targetMinutes ?? 180)
        }
        #endif
        return appState.targetMinutes == presetValue(preset)
    }

    private func presetValue(_ dailyMinutes: Int) -> Int? {
        if appState.targetMode == .weekly {
            return Core.TargetMath.toWeekly(fromDailyMinutes: dailyMinutes)
        }
        return dailyMinutes
    }

    private var zonePreviewLine: String {
        #if DEBUG
        // W10/test 9: the demo caption follows the stored target (the
        // AppState default of 180 keeps it coherent on first launch).
        if DemoMode.isEnabled {
            let target = appState.targetMinutes ?? 180
            let amberAt = Int((Double(target) * appState.amberFraction).rounded())
            return "Amber from \(DurationFormat.short(minutes: amberAt)) of \(DurationFormat.short(minutes: target)) a day"
        }
        #endif
        guard let target = appState.targetMinutes else { return "No target set" }
        let amberAt = Int((Double(target) * appState.amberFraction).rounded())
        let unit = appState.targetMode == .weekly ? " a week" : " a day"
        return "Amber from \(DurationFormat.short(minutes: amberAt)) of \(DurationFormat.short(minutes: target))\(unit)"
    }
}
