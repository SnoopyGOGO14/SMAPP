// AppState+Banner — the access banner's wording and action (Block I2),
// split out to keep AppState under 250 lines.

import Foundation

extension AppState {

    static let openAppPicker = Notification.Name("openAppPicker")
    static let openTargetTab = Notification.Name("openTargetTab")

    var showAccessBanner: Bool {
        if showOnboarding { return false }
        return !hasAccess || orderedTokens.isEmpty
    }

    var bannerMessage: String {
        if !hasAccess { return "Screen Time access is off" }
        return "No apps chosen"
    }

    var bannerActionTitle: String {
        if !hasAccess { return "Allow" }
        return "Choose apps"
    }

    func runBannerAction() {
        if hasAccess {
            NotificationCenter.default.post(name: Self.openAppPicker, object: nil)
        } else {
            Task { await requestAuthorization() }
        }
    }
}
