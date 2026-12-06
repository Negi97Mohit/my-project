import SwiftUI

struct InboxView: View {
    @EnvironmentObject private var service: NotificationService
    @State private var confirmClear = false

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Inbox")
                .toolbar {
                    if !service.inbox.isEmpty {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Clear") { confirmClear = true }
                        }
                    }
                }
                .confirmationDialog("Remove all notifications from Orbit?", isPresented: $confirmClear, titleVisibility: .visible) {
                    Button("Clear All", role: .destructive) {
                        Task { await service.clearInbox() }
                    }
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        if !service.hasLoaded {
            ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if service.authorization != .allowed {
            PermissionGate()
        } else if service.inbox.isEmpty {
            ContentUnavailableView(
                "All clear",
                systemImage: "tray",
                description: Text("Notifications Orbit has delivered will appear here. iOS does not let any app read notifications from other apps.")
            )
        } else {
            List {
                ForEach(service.inbox) { item in
                    VStack(alignment: .leading, spacing: 3) {
                        HStack {
                            Text(item.title)
                                .font(.subheadline.weight(.semibold))
                                .lineLimit(1)
                            Spacer(minLength: 8)
                            Text(item.date, style: .relative)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        if !item.body.isEmpty {
                            Text(item.body)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                    }
                    .padding(.vertical, 2)
                    .swipeActions {
                        Button(role: .destructive) {
                            Task { await service.removeFromInbox(item.id) }
                        } label: {
                            Label("Remove", systemImage: "trash")
                        }
                    }
                }
            }
            .contentMargins(.bottom, 90, for: .scrollContent)
            .refreshable { await service.refresh() }
        }
    }
}
