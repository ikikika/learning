import SwiftUI

struct SettingsView: View {
    @Bindable var store: TaskFlowStore
    let user: TaskFlowUser
    let onSignOut: () -> Void
    @AppStorage("taskflow.appearance") private var appearance = "system"
    @AppStorage("taskflow.remindersEnabled") private var remindersEnabled = false
    @State private var isSigningOut = false

    var body: some View {
        Form {
            Section("Account") {
                LabeledContent("Name", value: user.name)
                LabeledContent("Email", value: user.email)
                LabeledContent("Role", value: user.role.title)
                Text("This is a local demo account. It does not sync across devices.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("Appearance") {
                Picker("Theme", selection: $appearance) {
                    Text("System").tag("system")
                    Text("Light").tag("light")
                    Text("Dark").tag("dark")
                }
                .pickerStyle(.segmented)
            }

            Section("Reminders") {
                Toggle("Due-date reminders", isOn: $remindersEnabled)
                    .accessibilityIdentifier("settings.reminders")
                    .onChange(of: remindersEnabled) { _, enabled in
                        Task { await updateReminders(enabled: enabled) }
                    }
                Text("TaskFlow can notify you one hour before a card is due.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("About") {
                LabeledContent("Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                Text("Boards and cards are stored on this device.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section {
                Button("Sign Out", role: .destructive) {
                    isSigningOut = true
                }
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("Settings")
        .confirmationDialog("Sign out of TaskFlow?", isPresented: $isSigningOut) {
            Button("Sign Out", role: .destructive, action: onSignOut)
            Button("Cancel", role: .cancel) {}
        }
        .taskFlowErrors(store)
    }

    private func updateReminders(enabled: Bool) async {
        guard enabled else {
            await ReminderScheduler.shared.removeAll()
            return
        }
        do {
            let granted = try await ReminderScheduler.shared.requestAuthorization()
            guard granted else {
                remindersEnabled = false
                store.errorMessage = "Notifications are disabled for TaskFlow. Enable them in Settings to receive reminders."
                return
            }
            for card in store.cards {
                try await ReminderScheduler.shared.schedule(for: card)
            }
        } catch {
            remindersEnabled = false
            store.errorMessage = error.localizedDescription
        }
    }
}
