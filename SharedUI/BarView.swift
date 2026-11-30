// BarView — the design's bar: rounded track, solid fill, optional 3 pt
// marker across the full height. Bars grow from zero on first
// appearance (08 plan §6), once, unless Reduce Motion is on.
// With `bands`, the bar keeps all three traffic-light colours on show
// in their own zones: faint along the track, full strength under the
// fill (the Home card's overall bar).

import SwiftUI
import UIKit
import Core

public struct BarView: View {

    let geometry: Core.BarGeometry
    let fill: Color
    let height: CGFloat
    let bands: [Core.ZoneBand]

    @State private var growth: CGFloat = 0

    public init(geometry: Core.BarGeometry, fill: Color, height: CGFloat, bands: [Core.ZoneBand] = []) {
        self.geometry = geometry
        self.fill = fill
        self.height = height
        self.bands = bands
    }

    public var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let fraction = min(max(geometry.fill, 0), 1) * Double(growth)
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color("BarTrack"))
                    .frame(height: height)
                if bands.isEmpty {
                    Capsule()
                        .fill(fill)
                        .frame(width: max(0, width * fraction), height: height)
                } else {
                    bandStrip(width: width)
                        .opacity(0.28)
                        .clipShape(Capsule())
                    bandStrip(width: width)
                        .mask(alignment: .leading) {
                            Capsule().frame(width: max(0, width * fraction), height: height)
                        }
                }
                if let marker = geometry.marker {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color("PrimaryText"))
                        .frame(width: 3, height: proxy.size.height)
                        .position(x: width * marker, y: proxy.size.height / 2)
                }
            }
        }
        .frame(height: height)
        .onAppear {
            let reduce = UIAccessibility.isReduceMotionEnabled
            withAnimation(.easeOut(duration: reduce ? 0.01 : 0.4)) {
                growth = 1
            }
        }
        .accessibilityHidden(true) // the parent card carries the label
    }

    /// The three zone colours laid edge to edge across the whole bar.
    private func bandStrip(width: CGFloat) -> some View {
        HStack(spacing: 0) {
            ForEach(Array(bands.enumerated()), id: \.offset) { _, band in
                Rectangle()
                    .fill(Self.color(for: band.zone))
                    .frame(width: max(0, width * CGFloat(band.end - band.start)))
            }
        }
        .frame(width: width, height: height, alignment: .leading)
    }

    private static func color(for zone: Core.Zone) -> Color {
        switch zone {
        case .green: return Color(.systemGreen)
        case .amber: return Color(.systemOrange)
        case .red: return Color(.systemRed)
        }
    }
}
