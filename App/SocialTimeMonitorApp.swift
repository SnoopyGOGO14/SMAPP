// SocialTimeMonitorApp — entry point. Routes between onboarding and the
// tabs, overlays the access banner, re-checks authorisation on every
// return to the foreground, and rebuilds filters at midnight rollover.

import SwiftUI
import FamilyControls
import Core

@main
struct SocialTimeMonitorApp: App {

    @State private var appState = AppState()
    @Environment(\.scenePhase) private var scenePhase
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            content
                // The one listener for the picker, on every route:
                // on Home's apps card it was absent whenever no apps
                // were chosen, so a first choice was never saved.
                .onChange(of: appState.selection) { _, _ in
                    appState.syncFromSelection()
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        #if DEBUG
        if DemoMode.isEnabled {
            demoContent
        } else if DemoMode.screen != nil || DemoMode.skipOnboarding {
            // Part 2.2: live-path routing (no demo data).
            liveRoutedContent
        } else {
            mainContent
        }
        #else
        mainContent
        #endif
    }

    // MARK: - Demo routing (F1): screens open directly, no onboarding,
    // no access banner, and every branch gets the environment.

    #if DEBUG
    @ViewBuilder
    private var demoContent: some View {
        switch DemoMode.screen {
        case "onboarding":
            // Choosing a target completes onboarding onto Home.
            if appState.showOnboarding {
                OnboardingFlow(startingCard: (DemoMode.card ?? 1) - 1)
                    .environment(appState)
            } else {
                demoRoot
            }
        case "detail":
            NavigationStack {
                DemoDetailScreen()
            }
            .environment(appState)
        case "settings":
            NavigationStack {
                SettingsScreen()
            }
            .environment(appState)
        #if DEBUG
        case "diagnostics":
            NavigationStack {
                DiagnosticsScreen()
            }
            .environment(appState)
        #endif
        default:
            demoRoot
        }
    }

    /// Home/All apps/Target in demo mode, with the access banner only in
    /// the noaccess state (Part 2).
    private var demoRoot: some View {
        // The banner sits above the tabs and takes its own space —
        // overlaid, it covered every page title (live capture, 29 Nov).
        VStack(spacing: 0) {
            if DemoMode.state == .noaccess {
                AccessBanner(
                    message: "Screen Time access is off",
                    actionTitle: "Allow",
                    action: {}
                )
                .padding(.horizontal, 20)
            }
            RootTabs(initialTab: tabForScreen(DemoMode.screen))
        }
        .environment(appState)
        .background(Color("Ground").ignoresSafeArea())
    }

    private func tabForScreen(_ screen: String?) -> Int {
        switch screen {
        case "allapps", "summary": return 1
        case "target": return 2
        default: return 0
        }
    }
    #endif

    #if DEBUG
    /// Part 2.2: live-path routing — `-screen` selects the initial
    /// screen without demo data.
    @ViewBuilder
    private var liveRoutedContent: some View {
        switch DemoMode.screen {
        case "settings":
            NavigationStack { SettingsScreen() }
                .environment(appState)
        case "diagnostics":
            NavigationStack { DiagnosticsScreen() }
                .environment(appState)
        default:
            mainContent
        }
    }
    #endif

    /// Part 2.2: the live run's initial tab (0 without arguments).
    var liveInitialTabForRun: Int {
        #if DEBUG
        return tabForScreen(DemoMode.screen)
        #else
        return 0
        #endif
    }

    private var mainContent: some View {
        // The banner sits above the tabs and takes its own space.
        VStack(spacing: 0) {
            #if DEBUG
            if !DemoMode.isEnabled && appState.showAccessBanner {
                AccessBanner(
                    message: appState.bannerMessage,
                    actionTitle: appState.bannerActionTitle,
                    action: { appState.runBannerAction() }
                )
                .padding(.horizontal, 20)
            }
            #else
            if appState.showAccessBanner {
                AccessBanner(
                    message: appState.bannerMessage,
                    actionTitle: appState.bannerActionTitle,
                    action: { appState.runBannerAction() }
                )
                .padding(.horizontal, 20)
            }
            #endif
            if appState.showOnboarding {
                OnboardingFlow()
            } else {
                RootTabs(initialTab: liveInitialTabForRun)
                    // A new day rebuilds the tabs and their filters.
                    .id(appState.dayStamp)
            }
        }
        .environment(appState)
        .background(Color("Ground").ignoresSafeArea())
        .preferredColorScheme(nil)
        .task {
            appState.refreshAuthorizationStatus()
            appState.startDayRolloverWatch()
            // F4: no unconditional monitoring restart on launch; only
            // top up a missing activity.
            MonitoringScheduler.shared.topUpIfMissing()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                appState.refreshAuthorizationStatus()
                appState.refreshDay()
            }
        }
    }
}
