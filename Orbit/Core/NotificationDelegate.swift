import UIKit
import UserNotifications

/// Receives callbacks from the system for Orbit's own notifications.
final class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationDelegate()

    /// Show banners even while Orbit is in the foreground.
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        Task { @MainActor in await NotificationService.shared.refresh() }
        return [.banner, .list, .sound]
    }

    /// A tap on a check-in notification opens the target app.
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        let urlString = response.notification.request.content.userInfo[NotificationService.urlKey] as? String
        await MainActor.run {
            if let urlString, let url = URL(string: urlString) {
                UIApplication.shared.open(url)
            }
        }
        await NotificationService.shared.refresh()
    }
}
