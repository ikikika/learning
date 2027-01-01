# TaskFlow: Android Native Learning Project Plan

A Kanban and team collaboration app (Trello/Jira Lite) built phase by phase to learn modern native Android development.

## Goals
- Learn Kotlin and Android development by building one realistic, non-trivial app.
- Use Copilot for each phase, then review and refactor by hand.
- Build a native Android app; do not use Angular, WebViews, or a cross-platform UI framework.

## Tech stack
| Concern | Choice |
|---|---|
| Language and build | Kotlin, Gradle Kotlin DSL, version catalogs |
| UI | Jetpack Compose, Material 3, Compose Navigation |
| Architecture | MVVM with repositories, unidirectional data flow, ViewModel and StateFlow |
| Dependency injection | Hilt |
| Local data | Room for app data, DataStore for preferences |
| Networking | Retrofit with Kotlin serialization; start with a fake repository |
| Background work | WorkManager for reliable deferred work and notifications |
| Charts | Vico or Compose Canvas for simple charts |
| Testing | JUnit, kotlinx-coroutines-test, Compose UI tests, MockWebServer |
| CI/CD | GitHub Actions, Gradle; optional Android emulator tests |

Use current stable Android Gradle Plugin, Kotlin, Compose BOM, and AndroidX versions supported by the chosen Android Studio release. Keep dependencies centralized in the version catalog.

## Target features
- Auth: login, register, roles (admin / member / viewer)
- Boards, lists, and cards with drag and drop, labels, due dates, comments, checklists
- Real-time updates across devices when connected to a backend
- Dashboard: burndown, tasks per user, overdue items
- Dark/light theme, search and filters, notifications
- Offline-friendly board viewing and editing, with changes synchronized when connectivity returns

## Target project structure
```
app/src/main/java/<package>/
  core/             # navigation, design system, common UI, dispatchers
  data/
    local/          # Room database, DAOs, entities
    remote/         # API service, DTOs
    repository/     # repository implementations and mappers
  domain/           # business models and use cases, where they add value
  feature/
    auth/
    boards/
    cards/
    dashboard/
    settings/
  MainActivity.kt
```

Keep feature UI, ViewModels, and feature-specific models together where practical. Expose immutable UI state from ViewModels and send user actions back as events; keep Android framework dependencies out of domain logic.

## Phases and tasks

Each phase ends with working, tested code. Each task is a checkbox.

### Phase 1: Scaffold
**Learn:** Kotlin, Gradle, Android project structure, Compose basics.
- [ ] Create a Kotlin Android project in Android Studio with an application module and Compose enabled
- [ ] Set a sensible minimum SDK and use the latest stable target SDK available in the installed toolchain
- [ ] Configure Gradle Kotlin DSL and a version catalog (`gradle/libs.versions.toml`)
- [ ] Create the package structure above
- [ ] Add Compose Material 3 and Navigation Compose
- [ ] Build an app shell with a top app bar, navigation drawer or bottom navigation, and destinations
- [ ] Add light and dark color schemes and a theme preview
- [ ] Configure Kotlin formatting and Android lint checks

### Phase 2: Auth
**Learn:** ViewModels, StateFlow, forms, dependency injection, secure session handling.
- [ ] Add a fake auth repository for local development
- [ ] Create login and register screens with Compose state and validation
- [ ] Implement an `AuthViewModel` exposing immutable `StateFlow` UI state
- [ ] Add navigation decisions for signed-in and signed-out destinations
- [ ] Add role-aware UI and route access rules
- [ ] Store non-secret preferences with DataStore; use Android Keystore-backed storage for tokens if session persistence is implemented
- [ ] Add loading, validation, and server-error states

### Phase 3: Boards CRUD and local data
**Learn:** repositories, Room, coroutines, offline-first data flow.
- [ ] Define domain models for `Board`, `List`, `Card`, `User`, and `Label`
- [ ] Create Room entities, DAOs, and database migrations
- [ ] Implement a boards repository with a fake in-memory source, then back it with Room
- [ ] Build boards list, create, rename, and delete flows
- [ ] Add board detail navigation with typed destinations or a centralized route definition
- [ ] Expose loading, empty, and error UI states
- [ ] Add Hilt modules for database, repositories, and ViewModels

### Phase 4: Kanban UI
**Learn:** Compose components, gestures, state hoisting, and accessibility.
- [ ] Build a board view with lists as columns, adapting layout for phone screens
- [ ] Add card movement within and between lists using Compose drag gestures
- [ ] Provide accessible alternatives to drag and drop, such as move actions in card menus
- [ ] Create reusable card and list composables with explicit state and callbacks
- [ ] Add a card detail screen or bottom sheet
- [ ] Show labels and due dates
- [ ] Persist ordering with optimistic updates and restore prior ordering if persistence fails

### Phase 5: Forms and collaboration
**Learn:** Compose forms, validation, reusable UI, and relational data.
- [ ] Build a card editor for title, description, assignee, due date, and labels
- [ ] Add checklist items with add, edit, remove, and completion actions
- [ ] Implement reusable form validation and clear field-level errors
- [ ] Add comments and a comment thread to card details
- [ ] Add unit tests for validation and card update behavior

### Phase 6: Search, sync, and notifications
**Learn:** Flow operators, connectivity, background work, and synchronization.
- [ ] Add search with Flow operators such as `debounce`, `distinctUntilChanged`, and `flatMapLatest`
- [ ] Combine filters with board data without putting UI logic in repositories
- [ ] Add a remote data source and synchronize local changes when online
- [ ] Define how conflicting edits are detected and resolved
- [ ] Add WebSocket updates when a backend is available; update local state from incoming events
- [ ] Schedule reliable deferred synchronization with WorkManager
- [ ] Add Android notifications and a notification-permission flow where required by the OS version
- [ ] Show presence indicators when supported by the backend

### Phase 7: Dashboard
**Learn:** derived state, chart UI, and responsive layouts.
- [ ] Calculate counts, overdue items, and per-user totals from repository data
- [ ] Build burndown, tasks-per-user, and status charts using Vico or Compose Canvas
- [ ] Add a date-range filter
- [ ] Ensure dashboard content adapts to different screen sizes and remains usable with large text

### Phase 8: Polish and performance
**Learn:** Material theming, accessibility, lifecycle, and performance.
- [ ] Add a persisted light/dark/system theme preference
- [ ] Review loading, empty, offline, and error states across features
- [ ] Add Compose previews for representative screens and UI states
- [ ] Review recomposition and use stable models and keys for lazy lists
- [ ] Add animations where they improve feedback without obscuring state changes
- [ ] Add accessibility semantics, keyboard/switch navigation, and content descriptions
- [ ] Test phone and tablet layouts, font scaling, and supported Android versions
- [ ] Review app permissions and minimize collected or persisted data

### Phase 9: Testing, CI, and delivery
**Learn:** Android testing strategy and release workflow.
- [ ] Unit-test ViewModels, repositories, mappers, and business rules
- [ ] Test Room DAOs and migrations
- [ ] Add Compose UI tests for login, board creation, card movement, and comments
- [ ] Add API tests with MockWebServer when the remote data source exists
- [ ] Configure GitHub Actions to run Gradle checks, unit tests, and lint
- [ ] Optionally run emulator-based UI tests in CI
- [ ] Build and verify a release APK or Android App Bundle
- [ ] Document signing configuration without committing signing keys or secrets

### Optional Phase 10: Real backend
- [ ] Implement a backend API with PostgreSQL
- [ ] Add secure authentication and role authorization on the server
- [ ] Add WebSocket events for board updates and presence
- [ ] Replace the fake repository with the remote-plus-local implementation
- [ ] Document API contracts and synchronization behavior

## Copilot prompt template per phase
> "Implement Phase N of `Ng-plan.md` for the native Android app. Follow the Kotlin, Compose, architecture, and package conventions in the plan. Keep UI state lifecycle-aware, include loading/error/empty states, and add focused tests for new behavior. After coding, explain each new file and the main design choices."

## Learning checklist (after each phase)
- [ ] I can explain every file Copilot generated
- [ ] I refactored at least one piece myself
- [ ] I asked for an alternative approach and compared the two
- [ ] Tests and Android lint checks pass
- [ ] I committed with a clear message

## Definition of done (project)
- All phases 1–9 checked off
- Gradle build, unit tests, and Android lint checks pass in CI
- Core user flows work on a supported Android device or emulator
- README documents setup, architecture, testing, and trade-offs learned
