import SwiftUI

struct AppsView: View {
    @EnvironmentObject private var service: NotificationService
    @Environment(\.scenePhase) private var scenePhase
    @State private var installed: Set<String> = []

    private var detected: [CatalogApp] { AppCatalog.all.filter { installed.contains($0.id) } }
    private var others: [CatalogApp] { AppCatalog.all.filter { !installed.contains($0.id) } }

    var body: some View {
        NavigationStack {
            List {
                if service.hasLoaded && service.authorization != .allowed {
                    Section { PermissionBanner() }
                }

                Section {
                    Text("iOS doesn't let apps see other apps' notifications or change their settings. Orbit can detect some popular apps and send you a daily check-in that opens them.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Button {
                        service.openAppSettings()
                    } label: {
                        Label("Open Settings", systemImage: "gearshape")
                    }
                } footer: {
                    Text("To manage notifications for other apps, go back to Settings and choose Notifications.")
                }

                if !detected.isEmpty {
                    Section("Detected") {
                        ForEach(detected) { app in
                            DetectedRow(app: app)
                        }
                    }
                }

                Section {
                    ForEach(others) { app in
                        HStack(spacing: 12) {
                            AppIcon(symbol: app.symbol, dimmed: true)
                            Text(app.name)
                                .font(.body)
                                .lineLimit(1)
                                .foregroundStyle(.secondary)
                            Spacer(minLength: 0)
                            Text("Not detected")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                                .lineLimit(1)
                        }
                    }
                } header: {
                    Text("Not detected")
                } footer: {
                    Text("Detection only works for apps in Orbit's built-in list.")
                }
            }
            .navigationTitle("Apps")
            .contentMargins(.bottom, 90, for: .scrollContent)
            .onAppear { installed = AppCatalog.installedIDs() }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { installed = AppCatalog.installedIDs() }
            }
        }
    }
}

private struct DetectedRow: View {
    @EnvironmentObject private var service: NotificationService
    let app: CatalogApp

    private var item: ScheduledItem? { service.checkIn(for: app) }
    private var canToggle: Bool { service.authorization == .allowed }

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 12) {
                AppIcon(symbol: app.symbol, dimmed: false)
                VStack(alignment: .leading, spacing: 1) {
                    Text(app.name).font(.body).lineLimit(1)
                    Text("Daily check-in")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 8)
                Toggle(
                    "Daily check-in for \(app.name)",
                    isOn: Binding(
                        get: { item != nil },
                        set: { on in Task { await service.setCheckIn(app, enabled: on) } }
                    )
                )
                .labelsHidden()
                .disabled(!canToggle)
            }

            if let item {
                HStack {
                    Text("Remind me at")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Spacer()
                    DatePicker(
                        "Time",
                        selection: Binding(
                            get: { date(hour: item.hour ?? 9, minute: item.minute ?? 0) },
                            set: { newValue in
                                let parts = Calendar.current.dateComponents([.hour, .minute], from: newValue)
                                Task {
                                    await service.setCheckIn(
                                        app, enabled: true,
                                        hour: parts.hour ?? 9, minute: parts.minute ?? 0
                                    )
                                }
                            }
                        ),
                        displayedComponents: .hourAndMinute
                    )
                    .labelsHidden()
                }
            }
        }
        .padding(.vertical, 2)
    }

    private func date(hour: Int, minute: Int) -> Date {
        Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: Date()) ?? Date()
    }
}

private struct AppIcon: View {
    let symbol: String
    let dimmed: Bool

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(dimmed ? Color.secondary : Color.white)
            .frame(width: 32, height: 32)
            .background(
                dimmed ? Color(.tertiarySystemFill) : Color.accentColor,
                in: RoundedRectangle(cornerRadius: 8, style: .continuous)
            )
    }
}
