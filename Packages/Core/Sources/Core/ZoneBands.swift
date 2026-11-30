// ZoneBands — where each traffic-light colour sits along a bar that has
// a target marker. The overall bar shows all three at once: green from
// the start to the "getting close" point, amber from there to the
// marker, red past the marker. Fractions are 0…1 of the bar's width.

import Foundation

public struct ZoneBand: Equatable {
    public let start: Double
    public let end: Double
    public let zone: Zone

    public init(start: Double, end: Double, zone: Zone) {
        self.start = start
        self.end = end
        self.zone = zone
    }
}

/// Three bands that tile the bar edge to edge. `marker` is the target
/// line's position (0…1); `amberFraction` is the share of the target at
/// which "getting close" begins. Empty when there is no usable marker.
public func zoneBands(marker: Double?, amberFraction: Double) -> [ZoneBand] {
    guard let marker = marker, marker > 0 else { return [] }
    let line = min(marker, 1)
    let amberAt = line * min(max(amberFraction, 0), 1)
    return [
        ZoneBand(start: 0, end: amberAt, zone: .green),
        ZoneBand(start: amberAt, end: line, zone: .amber),
        ZoneBand(start: line, end: 1, zone: .red)
    ]
}

/// The colour state of one app's bar: green until the app is getting
/// close to its own target, amber up to the marker, red once past it.
/// An app with no target has no marker to pass, so its bar stays green.
public func appBarZone(
    usedMinutes: Double,
    targetMinutes: Int?,
    amberFraction: Double
) -> Zone {
    switch appZone(usedMinutes: usedMinutes, targetMinutes: targetMinutes, amberFraction: amberFraction) {
    case .green, .neutral: return .green
    case .amber: return .amber
    case .red: return .red
    }
}
