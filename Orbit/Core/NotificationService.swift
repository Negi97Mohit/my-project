import Foundation
import UIKit
import UserNotifications

struct InboxItem: Identifiable, Equatable {
    let id: String
    let title: String
    let body: String
    let date: Date
}

struct ScheduledItem: Identifiable, Equatable {
    enum Kind { case checkIn, reminder }

    let id: String
    let kind: Kind
    let title: String
    let body: String
    let nextFire: Date?
    let repeatsDaily: Bool
    let hour: Int?
    let minute: Int?
}

/// Single source of truth for everything Orbit does with notifications.
/// Only touches Orbit's own notifications: iOS exposes no public API for
/// reading or changing another app's notifications.
@MainActor
final class NotificationService: ObservableObject {
    enum Authorization: Equatable {
        case unknown, notDetermined, denied, allowed
    }

    static let shared = NotificationService()
    static let urlKey = "orbit.launchURL"
    private static let checkInPrefix = "checkin."
    private static let reminderPrefix = "reminder."

    @Published private(set) var authorization: Authorization = .unknown
    @Published private(set) var inbox: [InboxItem] = []
    @Published private(set) var scheduled: [ScheduledItem] = []
    @Published private(set) var hasLoaded = false
    @Published var errorMessage: String?

    private let center = UNUserNotificationCenter.current()

    private init() {}

    // MARK: Loading

    func refresh() async {
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .notDetermined: authorization = .notDetermined
        case .denied: authorization = .denied
        case .authorized, .provisional, .ephemeral: authorization = .allowed
        @unknown default: authorization = .denied
        }

        let delivered = await center.deliveredNotifications()
        inbox = delivered
            .map {
                InboxItem(
                    id: $0.request.identifier,
                    title: $0.request.content.title,
                    body: $0.request.content.body,
                    date: $0.date
                )
            }
            .sorted { $0.date > $1.date }

        let pending = await center.pendingNotificationRequests()
        scheduled = pending.compactMap(Self.makeScheduledItem).sorted {
            ($0.nextFire ?? .distantFuture) < ($1.nextFire ?? .distantFuture)
        }
        hasLoaded = true
    }

    private static func makeScheduledItem(_ request: UNNotificationRequest) -> ScheduledItem? {
        let id = request.identifier
        let kind: ScheduledItem.Kind
        if id.hasPrefix(checkInPrefix) {
            kind = .checkIn
        } else if id.hasPrefix(reminderPrefix) {
            kind = .reminder
        } else {
            return nil
        }

        var next: Date?
        var daily = false
        var hour: Int?
        var minute: Int?
        if let trigger = request.trigger as? UNCalendarNotificationTrigger {
            next = trigger.nextTriggerDate()
            daily = trigger.repeats
            hour = trigger.dateComponents.hour
            minute = trigger.dateComponents.minute
        } else if let trigger = request.trigger as? UNTimeIntervalNotificationTrigger {
            next = trigger.nextTriggerDate()
        }
        return ScheduledItem(
            id: id,
            kind: kind,
            title: request.content.title,
            body: request.content.body,
            nextFire: next,
            repeatsDaily: daily,
            hour: hour,
            minute: minute
        )
    }

    // MARK: Permission

    func requestAuthorization() async {
        do {
            _ = try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            errorMessage = error.localizedDescription
        }
        await refresh()
    }

    func openAppSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    // MARK: Inbox

    func removeFromInbox(_ id: String) async {
        center.removeDeliveredNotifications(withIdentifiers: [id])
        await refresh()
    }

    func clearInbox() async {
        center.removeAllDeliveredNotifications()
        await refresh()
    }

    // MARK: Check-ins (per catalog app)

    func checkIn(for app: CatalogApp) -> ScheduledItem? {
        scheduled.first { $0.id == Self.checkInPrefix + app.id }
    }

    func setCheckIn(_ app: CatalogApp, enabled: Bool, hour: Int = 9, minute: Int = 0) async {
        let id = Self.checkInPrefix + app.id
        center.removePendingNotificationRequests(withIdentifiers: [id])
        if enabled {
            let content = UNMutableNotificationContent()
            content.title = "Time to check \(app.name)"
            content.body = "Tap to open \(app.name)."
            content.sound = .default
            content.userInfo = [Self.urlKey: app.launchURL.absoluteString]
            let trigger = UNCalendarNotificationTrigger(
                dateMatching: DateComponents(hour: hour, minute: minute),
                repeats: true
            )
            do {
                try await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
            } catch {
                errorMessage = error.localizedDescription
            }
        }
        await refresh()
    }

    // MARK: One-off reminders

    func scheduleReminder(title: String, note: String, at date: Date) async -> Bool {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = note
        content.sound = .default
        let interval = max(date.timeIntervalSinceNow, 1)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        let id = Self.reminderPrefix + UUID().uuidString
        do {
            try await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
            await refresh()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func cancelScheduled(_ id: String) async {
        center.removePendingNotificationRequests(withIdentifiers: [id])
        await refresh()
    }
}
