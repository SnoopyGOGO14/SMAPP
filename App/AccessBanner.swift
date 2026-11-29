// AccessBanner — one line and one button when Screen Time access is off
// or no apps are chosen. Shown on every tab (overlaid at the top).

import SwiftUI

struct AccessBanner: View {

    let message: String
    let actionTitle: String
    let action: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text(message)
                .font(.footnote)
                .foregroundStyle(Color("PrimaryText"))
                .frame(maxWidth: .infinity, alignment: .leading)
            // Compact and only as wide as it needs: the full-size
            // primary button dwarfed the message.
            Button(actionTitle, action: action)
                .buttonStyle(.primaryActionCompact)
                .frame(width: 112)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color("Card"), in: RoundedRectangle(cornerRadius: 16))
        .padding(.top, 4)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("access-banner")
    }
}
