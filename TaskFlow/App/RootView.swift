import SwiftData
import SwiftUI

struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @AppStorage("taskflow.appearance") private var appearance = "system"
    @State private var auth = AuthService()
    @State private var store: TaskFlowStore?
    @State private var isRestoringSession = true

    var body: some View {
        Group {
            if isRestoringSession {
                ProgressView("Loading TaskFlow")
            } else if let user = auth.user, let store {
                MainTabView(store: store, user: user, onSignOut: signOut)
            } else {
                AuthView(auth: auth, onAuthenticated: loadStore)
            }
        }
        .preferredColorScheme(colorScheme)
        .task {
            guard isRestoringSession else { return }
            do {
                try auth.restoreSession()
                if auth.user != nil {
                    loadStore()
                }
            } catch {
                auth.errorMessage = error.localizedDescription
            }
            isRestoringSession = false
        }
    }

    private var colorScheme: ColorScheme? {
        switch appearance {
        case "light": .light
        case "dark": .dark
        default: nil
        }
    }

    private func loadStore() {
        guard let user = auth.user else { return }
        do {
            let newStore = TaskFlowStore(context: modelContext, userID: user.id, role: user.role)
            try newStore.refresh()
            store = newStore
        } catch {
            auth.errorMessage = error.localizedDescription
        }
    }

    private func signOut() {
        do {
            try auth.signOut()
            store = nil
        } catch {
            auth.errorMessage = error.localizedDescription
        }
    }
}

private struct MainTabView: View {
    @Bindable var store: TaskFlowStore
    let user: TaskFlowUser
    let onSignOut: () -> Void
    @State private var selectedTab = 0
    @State private var boardPath: [String] = []

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                DashboardView(store: store)
            }
            .tabItem { Label("Overview", systemImage: "chart.bar.xaxis") }
            .tag(0)

            NavigationStack(path: $boardPath) {
                BoardListView(store: store, user: user)
                    .navigationDestination(for: String.self) { boardID in
                        BoardDetailView(store: store, boardID: boardID, user: user)
                    }
            }
            .tabItem { Label("Boards", systemImage: "square.3.layers.3d") }
            .tag(1)

            NavigationStack {
                InboxView(store: store)
            }
            .tabItem { Label("Activity", systemImage: "bell") }
            .badge(store.unreadActivityCount)
            .tag(2)

            NavigationStack {
                SettingsView(store: store, user: user, onSignOut: onSignOut)
            }
            .tabItem { Label("Settings", systemImage: "gearshape") }
            .tag(3)
        }
        .onOpenURL(perform: openDeepLink)
    }

    private func openDeepLink(_ url: URL) {
        guard url.scheme == "taskflow",
              let component = url.host,
              let identifier = url.pathComponents.dropFirst().first
        else { return }

        let boardID: String?
        switch component {
        case "board":
            boardID = store.boards.first(where: { $0.id == identifier })?.id
        case "card":
            boardID = store.cards.first(where: { $0.id == identifier })?.boardID
        default:
            boardID = nil
        }

        guard let boardID else { return }
        selectedTab = 1
        boardPath = [boardID]
    }
}
