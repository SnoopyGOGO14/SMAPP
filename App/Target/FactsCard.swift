// FactsCard — Settings → Facts. Two switches over the pop-up bank
// (Core.FactBank): a fact each day on the Apps tab, and a fact as
// the second line of each alert banner. The second follows "Limit
// alerts", since without alerts there is no banner to carry it.

import SwiftUI
import Core

struct FactsCard: View {

    @Environment(AppState.self) private var appState
    @State private var withAlerts = false

    var body: some View {
        @Bindable var state = appState
        VStack(alignment: .leading, spacing: 12) {
            Text("Facts")
                .font(.headline)
                .foregroundStyle(Color("PrimaryText"))
            VStack(spacing: 0) {
                row("Fact of the day", "A new line each day on the Apps tab",
                    isOn: $state.factOfDayOn, id: "fact-day")
                Divider().overlay(Color("Divider"))
                row("Fact with each alert", "Alert banners carry a fact as their second line",
                    isOn: $withAlerts, id: "fact-alerts")
                    .disabled(!appState.alertsEnabled)
                    .opacity(appState.alertsEnabled ? 1 : 0.45)
            }
            .background(Color("Card"), in: RoundedRectangle(cornerRadius: 24))
            Text("\(Core.FactBank.all.count) lines, each labelled by how firmly its source supports it.")
                .font(.footnote)
                .foregroundStyle(Color("SecondaryText"))
        }
        .onAppear { withAlerts = appState.settings.factWithAlerts }
        .onChange(of: withAlerts) { _, on in
            appState.settings.factWithAlerts = on
        }
        .onChange(of: appState.factOfDayOn) { _, on in
            appState.settings.factOfDay = on
        }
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
}
