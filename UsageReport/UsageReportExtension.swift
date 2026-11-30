// UsageReportExtension — the report extension entry point. One scene per
// context; all computation happens in makeConfiguration via Aggregator +
// Core + SharedSettings, and the views only render configurations.
// Each zone-coloured view is given the stored amber point (it used to
// fall back to 75% whatever Settings said).

import DeviceActivity
import SwiftUI

@main
struct UsageReportExtension: DeviceActivityReportExtension {

    var body: some DeviceActivityReportScene {
        HomeTotalScene { configuration in
            HeroCardView(configuration: configuration, amberFraction: SharedSettings().amberFraction)
        }
        AppRowScene { configuration in
            AppRowReportView(configuration: configuration, amberFraction: SharedSettings().amberFraction)
        }
        AppDetailScene { configuration in
            AppDetailCardView(configuration: configuration, amberFraction: SharedSettings().amberFraction)
        }
        SummaryScene { configuration in
            SummaryView(configuration: configuration)
        }
        #if DEBUG
        // Diagnostics is debug-only: excluded from release builds.
        DiagnosticsScene { configuration in
            DiagnosticsReportView(configuration: configuration)
        }
        #endif
    }
}
