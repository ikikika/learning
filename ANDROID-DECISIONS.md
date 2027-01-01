# TaskFlow Android implementation decisions

These choices were made on the user's behalf to keep implementation focused on a working native Android app without blocking on product questions.

## Platform and architecture

- **Native Android with Kotlin and Jetpack Compose:** This follows the requested Android-native direction and avoids a WebView or cross-platform UI. Compose with Material 3 is the project's UI foundation.
- **Pinned toolchain baseline:** Use Gradle 8.10.2, Android Gradle Plugin 8.8.2, Kotlin 2.0.21, JDK 17, and compile/target SDK 35. These are a known-compatible stable baseline instead of floating versions; update them together after validating the Android Studio and SDK toolchain.
- **Single-activity, MVVM, and unidirectional state flow:** A single activity hosts feature navigation; ViewModels expose screen state and receive user actions. This keeps the app lifecycle-aware and separates UI from persistence.
- **Room as the source of truth:** Boards, columns, cards, checklist items, and comments are stored locally so core flows work offline and survive process restarts.
- **Manual dependency wiring instead of Hilt:** The first release has a small, fixed dependency graph and one application process. Explicit construction avoids annotation-processing and plugin overhead while keeping dependencies injectable and replaceable.
- **Preferences kept separately from board data:** Theme and demo-session choices use `SharedPreferences`, which is sufficient for this small set of local settings; no credentials or authentication tokens are persisted.

## Product scope

- **Local demo authentication:** Provide a clearly identified demo account and a local profile/role flow. This makes the app immediately usable without a server. It is not production authentication and does not protect data from a device owner.
- **Admin, member, and viewer roles:** Include basic UI-level permissions so the roles can be explored. Server-side authorization is out of scope until a backend exists.
- **Offline-first, single-device collaboration:** Board edits persist locally. Real-time cross-device updates, presence, remote login, and conflict resolution require the optional backend phase and are not simulated as if they were real.
- **Local due-date reminders:** Schedule Android notifications with `AlarmManager` and request notification permission on Android 13+. This app has no server-driven notification stream.
- **AlarmManager instead of WorkManager:** The app schedules only one-shot device-local due-date reminders and has no periodic or network-retry work. A server-backed sync worker can be introduced with the optional backend.
- **Prioritize complete core workflows:** Board creation and selection, lists, card creation/editing/movement, labels, due dates, checklists, comments, search/filtering, dashboard, and theme settings are in scope. Production deployment and a real backend are not prerequisites for a working local app.
- **Use system-supported Android behavior:** Prefer platform date/time and notification APIs and support accessible non-drag actions, since drag gestures alone are not sufficient for all users.

## Build and validation

- **Use Gradle Kotlin DSL and a version catalog** with stable mutually compatible Android, Kotlin, and Compose versions.
- **Do not commit signing credentials.** A debug build is sufficient for local installation; release signing is configured outside the repository.
- **Validation target:** Build and test with Gradle where the available Android SDK/toolchain permits; if the session lacks that toolchain, report the limitation rather than claiming an Android build passed.
