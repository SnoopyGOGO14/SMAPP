// DemoDetailScreen — the App detail screen fed from DemoData, for
// screenshot capture. Honours -period and -sheet target (Part 2).
// Debug builds only.

#if DEBUG
import SwiftUI
import Core

struct DemoDetailScreen: View {

    @State private var period: DemoMode.DemoPeriod
    @State private var showTargetSheet = false
    /// The sample target and switch respond to taps (UI tests 5, 6).
    @State private var targetMinutes = 60
    @State private var monitored = true
    @Environment(\.dismiss) private var dismiss
    private let demoFocus: Int?

    init() {
        _period = State(initialValue: DemoMode.period ?? .week)
        _showTargetSheet = State(initialValue: DemoMode.sheet == "target")
        demoFocus = DemoMode.focus
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                periodSwitch

                AppDetailCardView(configuration: DemoData.appDetail(period: period, targetMinutes: targetMinutes), initialFocus: demoFocus)

                Button {
                    showTargetSheet = true
                } label: {
                    Text("Target \(DurationFormat.short(minutes: targetMinutes)) a day · Change")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color("PrimaryText"))
                        .frame(maxWidth: .infinity, minHeight: 52)
                }
                .buttonStyle(.plain)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color("Divider"), lineWidth: 1))
            }
            .padding(.horizontal, 20)
        }
        .background(Color("Ground"))
        // Y2: the NavigationStack reserved the large-title area (~80 pt)
        // between the bar and the tabs — inline mode removes it; X7's
        // 12 pt margin then holds.
        .navigationBarTitleDisplayMode(.inline)
        // One back chevron: ours, which returns to Home when pushed.
        .navigationBarBackButtonHidden(true)
        .contentMargins(.top, 12, for: .scrollContent)
        .toolbar {
            ToolbarItem(placement: .principal) {
                HStack(spacing: 10) {
                    // W14: the demo tile in the Summary's rank colour.
                    DemoTile(position: 0, initials: "Ti", size: 32)
                    Text("TikTok")
                        .font(.headline)
                        .foregroundStyle(Color("PrimaryText"))
                        .accessibilityIdentifier("detail-title")
                }
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.body.weight(.medium))
                        .foregroundStyle(Color("PrimaryText"))
                }
                .accessibilityLabel("Back")
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Toggle("Monitor", isOn: $monitored)
                    .accessibilityIdentifier("detail-monitor-switch")
                    .toggleStyle(.switch)
                    .tint(.green)
                    .labelsHidden()
            }
        }
        .onAppear { DemoMarker.mark("detail") }
        .sheet(isPresented: $showTargetSheet) {
            DemoTargetSheet(target: $targetMinutes)
                .presentationDetents([.medium])
        }
    }

    private var periodSwitch: some View {
        // W12: the one period control — the Summary's tab style and
        // wording (Daily, Weekly, Monthly) with the elapsed underline.
        let uk = Core.AppCalendar.uk()
        return PeriodTabsControl(
            tabs: [
                PeriodTabsControl.Tab(
                    title: "Daily",
                    elapsed: Core.PeriodProgress.dayFraction(calendar: uk)
                ),
                PeriodTabsControl.Tab(
                    title: "Weekly",
                    elapsed: Core.PeriodProgress.weekFraction(
                        weekStartsOn: SharedSettings().weekStartsOn,
                        calendar: uk
                    )
                ),
                PeriodTabsControl.Tab(
                    title: "Monthly",
                    elapsed: Core.PeriodProgress.monthFraction(calendar: uk)
                )
            ],
            selected: titleForDataSet(period.dataSet)
        ) { selected in
            if let period = periodForTitle(selected) {
                self.period = period
            }
        }
    }

    private func titleForDataSet(_ dataSet: DemoMode.DemoPeriod.DataSet) -> String {
        switch dataSet {
        case .today: return "Daily"
        case .week: return "Weekly"
        case .month: return "Monthly"
        }
    }

    private func periodForTitle(_ title: String) -> DemoMode.DemoPeriod? {
        switch title {
        case "Daily": return .today
        case "Weekly": return .week
        case "Monthly": return .month
        default: return nil
        }
    }
}

/// The per-app target sheet over demo detail (sample; Save updates the screen).
private struct DemoTargetSheet: View {
    @Binding var target: Int
    @Environment(\.dismiss) private var dismiss
    @State private var minutes = 60

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Daily target")
                .font(.headline)
                .foregroundStyle(Color("PrimaryText"))

            HStack(spacing: 8) {
                ForEach(Array([30, 45, 60, 90].enumerated()), id: \.offset) { index, preset in
                    Button(["30m", "45m", "1h", "1h 30m"][index]) {
                        minutes = preset
                    }
                    .buttonStyle(.preset(minutes == preset))
                }
            }

            Stepper(DurationFormat.short(minutes: minutes), value: $minutes, in: 15...480, step: 15)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Color("PrimaryText"))

            Text("Remove target")
                .font(.subheadline)
                .foregroundStyle(Color.red)

            Button("Save") {
                target = minutes
                dismiss()
            }
            .buttonStyle(.primaryAction)
        }
        .padding(24)
        .onAppear { minutes = target }
    }
}
#endif
