import SwiftUI

/// Full-screen explanation shown when notifications are not yet allowed.
struct PermissionGate: View {
    @EnvironmentObject private var service: NotificationService

    var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: symbol)
        } description: {
            Text(message)
        } actions: {
            switch service.authorization {
            case .notDetermined:
                Button("Allow Notifications") {
                    Task { await service.requestAuthorization() }
                }
                .buttonStyle(.borderedProminent)
            case .denied:
                Button("Open Settings") { service.openAppSettings() }
                    .buttonStyle(.borderedProminent)
            default:
                EmptyView()
            }
        }
    }

    private var title: String {
        service.authorization == .denied ? "Notifications are off" : "Allow notifications"
    }

    private var symbol: String {
        service.authorization == .denied ? "bell.slash.fill" : "bell.badge.fill"
    }

    private var message: String {
        switch service.authorization {
        case .denied:
            "Orbit can only deliver reminders and check-ins if notifications are enabled. In Settings, open Orbit and turn on Allow Notifications."
        default:
            "Orbit needs permission to send you the reminders and app check-ins you create. It never reads notifications from other apps."
        }
    }
}

/// Compact version used inside lists.
struct PermissionBanner: View {
    @EnvironmentObject private var service: NotificationService

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(
                service.authorization == .denied ? "Notifications are off for Orbit" : "Notifications not allowed yet",
                systemImage: "bell.slash.fill"
            )
            .font(.subheadline.weight(.semibold))

            Button(service.authorization == .denied ? "Open Settings" : "Allow Notifications") {
                if service.authorization == .denied {
                    service.openAppSettings()
                } else {
                    Task { await service.requestAuthorization() }
                }
            }
            .buttonStyle(.bordered)
        }
        .padding(.vertical, 4)
    }
}
