import Foundation
import UserNotifications

@MainActor
final class ReminderScheduler {
    static let shared = ReminderScheduler()

    private let center = UNUserNotificationCenter.current()

    func requestAuthorization() async throws -> Bool {
        try await center.requestAuthorization(options: [.alert, .sound, .badge])
    }

    func schedule(for card: TaskCardRecord) async throws {
        await cancel(cardID: card.id)
        guard let dueDate = card.dueDate, !card.isCompleted else { return }

        let reminderDate = dueDate.addingTimeInterval(-60 * 60)
        guard reminderDate > .now else { return }
        let content = UNMutableNotificationContent()
        content.title = "Task due soon"
        content.body = card.title
        content.sound = .default
        content.userInfo = ["cardID": card.id, "boardID": card.boardID]

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: reminderDate
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: card.id, content: content, trigger: trigger)
        try await center.add(request)
    }

    func cancel(cardID: String) async {
        center.removePendingNotificationRequests(withIdentifiers: [cardID])
    }

    func removeAll() async {
        center.removeAllPendingNotificationRequests()
    }
}
