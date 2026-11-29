// PlaceholderViews — same-size placeholders while a report loads, and the
// plain "No time recorded" empty state (spec visual rules).

import SwiftUI

public struct ReportPlaceholder: View {
    let height: CGFloat

    public init(height: CGFloat) {
        self.height = height
    }

    public var body: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(Color("Card"))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color("Divider"), style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
            )
            .frame(height: height)
            .accessibilityLabel("Loading")
    }
}

public struct NoTimeRecordedView: View {
    public init() {}

    public var body: some View {
        Text("No time recorded")
            .font(.subheadline)
            .foregroundStyle(Color("SecondaryText"))
            .frame(maxWidth: .infinity, minHeight: 60, alignment: .center)
            .accessibilityElement(children: .combine)
    }
}

/// A one-line note in a card, for a page with nothing to draw yet
/// (Summary with no apps chosen — the live capture was a blank page).
public struct EmptyNoteCard: View {
    let text: String

    public init(text: String) {
        self.text = text
    }

    public var body: some View {
        Text(text)
            .font(.subheadline)
            .foregroundStyle(Color("SecondaryText"))
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(24)
            .background(Color("Card"), in: RoundedRectangle(cornerRadius: 24))
    }
}
