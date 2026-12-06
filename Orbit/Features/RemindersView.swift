import SwiftUI

struct RemindersView: View {
    @EnvironmentObject private var service: NotificationService

    @State private var title = ""
    @State private var note = ""
    @State private var fireDate = Date().addingTimeInterval(3600)
    @State private var isScheduling = false

    private var canSchedule: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && fireDate > Date() && !isScheduling
    }

    var body: some View {
        NavigationStack {
            Group {
                if !service.hasLoaded {
                    ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if service.authorization != .allowed {
                    PermissionGate()
                } else {
                    list
                }
            }
            .navigationTitle("Reminders")
        }
    }

    private var list: some View {
        List {
            Section("New reminder") {
                TextField("Title", text: $title)
                TextField("Note (optional)", text: $note)
                DatePicker("When", selection: $fireDate, in: Date()...)
                Button {
                    schedule()
                } label: {
                    Label("Schedule", systemImage: "bell.badge")
                }
                .disabled(!canSchedule)
            }

            Section("Scheduled") {
                if service.scheduled.isEmpty {
                    Text("Nothing scheduled yet.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(service.scheduled) { item in
                        ScheduledRow(item: item)
                            .swipeActions {
                                Button(role: .destructive) {
                                    Task { await service.cancelScheduled(item.id) }
                                } label: {
                                    Label("Cancel", systemImage: "trash")
                                }
                            }
                    }
                }
            }
        }
        .contentMargins(.bottom, 90, for: .scrollContent)
        .scrollDismissesKeyboard(.interactively)
    }

    private func schedule() {
        isScheduling = true
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanNote = note.trimmingCharacters(in: .whitespacesAndNewlines)
        Task {
            let ok = await service.scheduleReminder(title: cleanTitle, note: cleanNote, at: fireDate)
            if ok {
                title = ""
                note = ""
                fireDate = Date().addingTimeInterval(3600)
            }
            isScheduling = false
        }
    }
}

private struct ScheduledRow: View {
    let item: ScheduledItem

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: item.kind == .checkIn ? "arrow.triangle.2.circlepath" : "bell")
                .foregroundStyle(.secondary)
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 1) {
                Text(item.title)
                    .font(.subheadline)
                    .lineLimit(1)
                if let next = item.nextFire {
                    Text(subtitle(next))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
    }

    private func subtitle(_ date: Date) -> String {
        let formatted = item.repeatsDaily
            ? "Daily at " + date.formatted(date: .omitted, time: .shortened)
            : date.formatted(date: .abbreviated, time: .shortened)
        return formatted
    }
}
