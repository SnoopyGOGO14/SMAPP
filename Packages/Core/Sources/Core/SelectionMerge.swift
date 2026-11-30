// SelectionMerge — what the row order, the switches and the per-app
// targets become when the picker's selection changes. Pure and generic
// (Int stand-ins in tests). Rules: apps still chosen keep their order
// and their switch; apps newly chosen join the end switched ON; apps
// no longer chosen leave the order, the switches and the targets.

import Foundation

public enum SelectionMerge {

    public static func merge<T: Hashable>(
        ordered: [T],
        enabled: [T],
        targets: [(token: T, minutes: Int)],
        available: [T]
    ) -> TokenCleanup.Result<T> {
        let kept = TokenCleanup.cleanup(
            ordered: ordered,
            enabled: enabled,
            targets: targets,
            available: available
        )
        let known = Set(ordered)
        var seen = Set<T>()
        // New apps, once each, in the order the picker gave them.
        let added = available.filter { !known.contains($0) && seen.insert($0).inserted }
        return TokenCleanup.Result(
            ordered: kept.ordered + added,
            enabled: kept.enabled + added,
            targets: kept.targets
        )
    }
}
