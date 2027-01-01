import SwiftData
import SwiftUI

@main
struct TaskFlowApp: App {
    private let modelContainer: ModelContainer?
    private let startupError: String?

    init() {
        do {
            modelContainer = try ModelContainer(
                for: BoardRecord.self,
                ColumnRecord.self,
                TaskCardRecord.self,
                ChecklistItemRecord.self,
                CommentRecord.self,
                ActivityRecord.self
            )
            startupError = nil
        } catch {
            modelContainer = nil
            startupError = error.localizedDescription
        }
    }

    var body: some Scene {
        WindowGroup {
            if let modelContainer {
                RootView()
                    .modelContainer(modelContainer)
            } else {
                StartupErrorView(message: startupError ?? "TaskFlow could not start.")
            }
        }
    }
}

private struct StartupErrorView: View {
    let message: String

    var body: some View {
        ContentUnavailableView(
            "Unable to Open TaskFlow",
            systemImage: "externaldrive.badge.exclamationmark",
            description: Text(message)
        )
    }
}
