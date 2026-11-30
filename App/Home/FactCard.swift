// FactCard — the Apps tab's fact of the day: one line from
// Core.FactBank, the same all day, with the study's label beside it
// (Documented, Reported, Arithmetic or Claimed). A tap steps on to
// another line. Shown only while Settings → Facts → Fact of the day
// is on.

import SwiftUI
import Core

struct FactCard: View {

    /// Taps since the card appeared; the day's own line is offset 0.
    @State private var offset = 0

    var body: some View {
        if let fact = current {
            Button {
                offset += 1
            } label: {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(offset == 0 ? "Fact of the day" : "Another fact")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Color("SecondaryText"))
                        Spacer()
                        Text(fact.label.rawValue)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(Color("SecondaryText"))
                    }
                    Text(fact.text)
                        .font(.subheadline)
                        .foregroundStyle(Color("PrimaryText"))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color("Card"), in: RoundedRectangle(cornerRadius: 24))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("fact-card")
            .accessibilityHint("Shows another fact")
        }
    }

    private var current: Core.FactBank.Fact? {
        #if DEBUG
        // Demo captures start from the bank's first line every day.
        if DemoMode.isEnabled {
            let all = Core.FactBank.all
            return all.isEmpty ? nil : all[offset % all.count]
        }
        #endif
        return Core.FactBank.factOfDay(offset: offset)
    }
}
