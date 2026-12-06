import SwiftUI

enum OrbitSection: String, CaseIterable, Identifiable {
    case inbox, apps, reminders

    var id: String { rawValue }

    var title: String {
        switch self {
        case .inbox: "Inbox"
        case .apps: "Apps"
        case .reminders: "Reminders"
        }
    }

    var symbol: String {
        switch self {
        case .inbox: "tray.fill"
        case .apps: "square.grid.2x2.fill"
        case .reminders: "bell.badge.fill"
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var service: NotificationService
    @State private var section: OrbitSection = .inbox

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            Group {
                switch section {
                case .inbox: InboxView()
                case .apps: AppsView()
                case .reminders: RemindersView()
                }
            }
            .transition(.opacity)

            FloatingOrbit(selection: $section, badge: service.inbox.count)
        }
        .animation(.easeInOut(duration: 0.2), value: section)
        .alert(
            "Something went wrong",
            isPresented: Binding(
                get: { service.errorMessage != nil },
                set: { if !$0 { service.errorMessage = nil } }
            ),
            actions: { Button("OK", role: .cancel) {} },
            message: { Text(service.errorMessage ?? "") }
        )
    }
}
