# Implementation Decisions

This log records choices made on the user's behalf while implementing TaskFlow.

| Decision | Choice | Reason |
|---|---|---|
| App platform | Native iPhone and iPad app using SwiftUI; iOS 17 minimum | Matches the plan's SwiftData and Observation requirements and keeps the UI native and adaptive. |
| App identity | `com.ikikika.taskflow` | A stable, reverse-DNS placeholder that can be changed before distribution. |
| Project format | Self-contained Xcode project without third-party runtime packages | Keeps the app straightforward to open and build in Xcode. |
| Swift language mode | Swift 5 compatibility mode with structured concurrency APIs | Reduces strict-concurrency migration noise at the platform/security API boundaries while keeping the implementation compatible with Xcode 16's Swift compiler. |
| Architecture | Feature-oriented SwiftUI with an observable, main-actor store using injected SwiftData `ModelContext`; authentication uses a repository protocol | Keeps persistence local and testable without duplicating the store behind a redundant repository layer. |
| Persistence | SwiftData for boards and tasks; Keychain for passwords and session tokens | Keeps app data durable while reserving secure storage for authentication secrets. |
| Authentication | Local-only demo accounts with admin/member/viewer roles; no server or account sync | The plan starts with a mock API and defers the real backend. The local role picker demonstrates UI permissions, not production authorization. |
| Collaboration and realtime | Local activity inbox and event updates; cross-device collaboration is deferred until a backend exists | A client-only app cannot securely provide real shared boards or presence. |
| Notifications | Opt-in local due-date reminders; no APNs integration | Local reminders work without a server or developer account. |
| Distribution | GitHub Actions builds and tests on macOS; signing is left to the developer | Signing identities and App Store credentials are user-specific and must not be committed. |
| Validation constraint | This session runs on Linux without `xcodebuild`, `xcrun`, or Swift installed | Native iOS compilation and simulator UI tests cannot be run here; the project includes macOS CI for those checks. |

## Boundaries

The app is intended as a complete local-first learning project. It does not claim production-grade identity, multi-user synchronization, server-side role enforcement, or push notifications. Those require the optional backend phase and deployment credentials.
