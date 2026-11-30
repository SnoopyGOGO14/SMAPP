// NotificationManager — requests notification permission on the first
// switch-on, and owns the tab-routing notification name. Apple
// frameworks only. (Recaps are parked; docs/later.md.)

import Foundation
import UserNotifications

final class NotificationManager {

    static let shared = NotificationManager()
    static let openAppsTab = Notification.Name("openAppsTab")

    private let center = UNUserNotificationCenter.current()

    /// Asks if not yet asked; true when iOS has refused notifications
    /// for this app (alerts cannot arrive until Settings allows them).
    func isDeniedAfterAsking() async -> Bool {
        var status = await center.notificationSettings().authorizationStatus
        if status == .notDetermined {
            _ = try? await center.requestAuthorization(options: [.alert, .sound])
            status = await center.notificationSettings().authorizationStatus
        }
        return status == .denied
    }

    func requestPermissionIfNeeded() {
        Task {
            let settings = await center.notificationSettings()
            switch settings.authorizationStatus {
            case .notDetermined:
                _ = try? await center.requestAuthorization(options: [.alert, .sound])
            default:
                break
            }
        }
    }
}
