# TaskFlow: Swift iOS Learning Project Plan

A Kanban and team collaboration app (Trello/Jira Lite) built phase by phase to learn native iOS development with Swift.

## Goals
- Learn modern Swift and native iOS development by building one realistic, non-trivial app.
- Use Copilot for each phase, then review and refactor by hand.
- Build an iPhone-first app with native navigation, accessibility, persistence, and platform conventions.

## Tech stack
| Concern | Choice |
|---|---|
| Language and IDE | Swift (Swift 6), Xcode (latest stable) |
| UI | SwiftUI; use UIKit only when a platform API or interaction needs it |
| Architecture | Feature-oriented MVVM with Observation (`@Observable`) and dependency injection |
| State and concurrency | Swift concurrency (`async`/`await`, actors); keep UI state on `@MainActor` |
| Local persistence | SwiftData (iOS 17+); use Keychain for credentials and tokens |
| Networking | `URLSession`, `Codable`, and an injectable API client; begin with a mock repository |
| Charts | Swift Charts |
| Testing | Swift Testing or XCTest for unit tests; XCTest UI tests |
| CI/CD | GitHub Actions with `xcodebuild`; signing and App Store distribution configured separately |

## Target features
- Auth: login, register, roles (admin / member / viewer)
- Boards, lists, and cards with drag and drop, labels, due dates, comments, and checklists
- Real-time updates across devices when connected to a backend
- Dashboard: burndown, tasks per user, overdue items
- Dark/light theme, search and filters, notifications

## Target folder structure
```
TaskFlow/
  App/             # app entry point, dependency container, app-level routing
  Core/
    Models/
    Networking/
    Persistence/
    Security/      # Keychain access
    Utilities/
  Shared/
    Components/
    Extensions/
  Features/
    Auth/
    Boards/
    Cards/
    Dashboard/
    Settings/
  Resources/       # assets, localization, configuration
TaskFlowTests/
TaskFlowUITests/
```

Organize each feature around its models, views, view models, and services. Keep app-wide infrastructure in `Core`, and avoid introducing layers that do not solve a current need.

## Phases and tasks

Each phase ends with working, tested code. Each task is a checkbox.

### Phase 1: Scaffold
**Learn:** Swift basics, Xcode project settings, SwiftUI app lifecycle.
- [ ] Create an iOS app project in Xcode using SwiftUI and a deployment target of iOS 17 or later
- [ ] Set bundle identifier, supported devices, app display name, and asset catalog
- [ ] Create the folder structure above and configure app-wide dependencies
- [ ] Build an app shell with a navigation title, tab or split navigation, and placeholder feature screens
- [ ] Add a shared color and typography foundation that supports light and dark appearances
- [ ] Configure Swift formatting and linting (for example, SwiftFormat and SwiftLint) if appropriate for the project

### Phase 2: Auth
**Learn:** Observation, forms, dependency injection, secure storage.
- [ ] Define an authentication repository protocol and an in-memory mock implementation
- [ ] Create an auth model and observable view model for user, login state, and role
- [ ] Build login and registration screens with native form controls and validation
- [ ] Add an injectable `URLSession` API client and a placeholder for a bearer-token request adapter
- [ ] Store credentials or tokens in Keychain, never `UserDefaults`
- [ ] Restore the session during app startup and route between signed-in and signed-out views
- [ ] Present errors accessibly using inline messages or native alerts

### Phase 3: Boards CRUD
**Learn:** SwiftData, navigation, asynchronous loading.
- [ ] Define `Board`, `List`, `Card`, `User`, and `Label` models
- [ ] Persist local board data with SwiftData behind a repository protocol
- [ ] Build a boards screen with create, rename, and delete flows
- [ ] Navigate to board details using `NavigationStack` and typed routes
- [ ] Handle loading, empty, and failure states explicitly
- [ ] Add pull-to-refresh and async loading where they make sense

### Phase 4: Kanban UI
**Learn:** Composable SwiftUI views and native drag and drop.
- [ ] Build a board view with lists as columns, adapting layout for iPhone and iPad
- [ ] Support moving cards within and between lists, and reordering lists
- [ ] Create a reusable card view with clear view-model inputs and user actions
- [ ] Show card details in a sheet or navigation destination
- [ ] Display labels and due dates with accessible status cues
- [ ] Persist ordering with optimistic updates and restore the previous order if saving fails

### Phase 5: Forms and validation
**Learn:** State-driven editing, validation, and reusable controls.
- [ ] Build a card editor for title, description, assignee, due date, and labels
- [ ] Add a checklist with create, edit, reorder, and remove actions
- [ ] Implement reusable synchronous and asynchronous validation
- [ ] Create a reusable label picker or lightweight rich-text editor if needed
- [ ] Add a comment thread to cards
- [ ] Support keyboard navigation, focus management, and appropriate input types

### Phase 6: Real-time and concurrency
**Learn:** structured concurrency, actors, and event-driven updates.
- [ ] Add a `RealtimeService` using `URLSessionWebSocketTask`, or use a local mock event source until a backend exists
- [ ] Merge incoming events into board state without blocking the UI
- [ ] Add debounced search and combine it with board filters
- [ ] Use actors or other isolation where shared mutable state requires it
- [ ] Show presence indicators when the backend supports them
- [ ] Add an in-app notification stream and badge

### Phase 7: Dashboard
**Learn:** derived state, Swift Charts, and adaptive layouts.
- [ ] Derive counts, overdue items, and per-user metrics from board data
- [ ] Build burndown, tasks-per-user, and status charts with Swift Charts
- [ ] Add a date-range filter
- [ ] Verify charts and summaries adapt to Dynamic Type and accessibility settings

### Phase 8: Polish and performance
**Learn:** iOS UX, accessibility, and platform integration.
- [ ] Add light/dark appearance support and a persisted in-app theme preference
- [ ] Review view identity and state ownership; optimize only where profiling indicates a need
- [ ] Add small reusable view modifiers or controls where they remove duplication
- [ ] Add navigation and interaction animations that respect Reduce Motion
- [ ] Optimize long lists and large data sets; verify scrolling performance on a simulator or device
- [ ] Complete an accessibility pass (VoiceOver labels, Dynamic Type, contrast, focus, and drag/drop alternatives)
- [ ] Add deep links for boards and cards
- [ ] Add localization support
- [ ] Add local notifications; use push notifications only after a backend and APNs setup exist

### Phase 9: Testing, CI, and distribution
**Learn:** test strategy and iOS delivery.
- [ ] Unit-test repositories, view models, validation, and derived metrics
- [ ] Test SwiftData persistence and network behavior with isolated test configurations
- [ ] Add UI tests for login, board creation, moving a card, and commenting
- [ ] Configure GitHub Actions to build and run tests with `xcodebuild` on a macOS runner
- [ ] Document simulator and device setup, code signing, and archive/export steps
- [ ] Review app launch time, accessibility, and performance before distribution

### Optional Phase 10: Real backend
- [ ] Build an API with PostgreSQL and authenticated role-based access
- [ ] Add secure token issuance and authorization checks on the server
- [ ] Add a WebSocket endpoint and push notification support if needed
- [ ] Replace the mock repository with the live API while preserving the repository interface

## Copilot prompt template per phase
> "Implement Phase N of `Ng-plan.md` for the native iOS app. Follow the feature-oriented structure and existing SwiftUI, Observation, and concurrency conventions. Keep credentials in Keychain and UI state on the main actor. After coding, explain each new file and why you chose that pattern. Add focused tests for the new logic."

## Learning checklist (after each phase)
- [ ] I can explain every file Copilot generated
- [ ] I refactored at least one piece myself
- [ ] I asked for an alternative approach and compared the two
- [ ] Tests pass and formatting/lint checks are clean
- [ ] I committed with a clear message

## Definition of done (project)
- All phases 1–9 checked off
- The app builds and runs on a supported iOS simulator
- Unit and UI tests pass in CI
- README documents setup, architecture, platform requirements, and trade-offs learned
