# TaskFlow Android

TaskFlow is a native Android Kanban and team-planning app built with Kotlin, Jetpack Compose, and Room.

## Run

Open this repository in Android Studio with JDK 17 and Android SDK 35 installed, or run:

```sh
./gradlew installDebug
```

On first launch, continue as the demo admin or create a local profile. A sample board is created automatically. Data is stored in the app's local Room database and remains available offline.

## Features

- Local demo profiles with Admin, Member, and Viewer UI roles
- Multiple boards and lists, with card creation, editing, long-press drag-and-drop, and accessible move actions
- Card labels, due dates, assignees, checklists, and comments
- Search cards by title or label
- Dashboard counts, completion progress, and overdue task totals
- Local due-date reminders (notification permission required on Android 13+)
- Persisted dark theme and local board data

## Architecture

- Single-activity Jetpack Compose UI with Navigation Compose
- MVVM state exposed through lifecycle-aware `StateFlow`
- Room is the source of truth for boards, lists, cards, checklists, and comments
- App preferences store the demo profile and theme choice; no passwords or tokens are saved
- Explicit dependency construction keeps the small app's dependency graph visible

## Scope and limitations

Authentication is a local demo flow, not a security boundary. Roles only change client-side UI behavior. The app does not currently synchronize between devices, provide real-time presence, or resolve concurrent edits; those require a backend. The included debug build is for development and is not release-signed.

## Checks

```sh
./gradlew lintDebug testDebugUnitTest assembleDebug
```
