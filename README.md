# TaskFlow for iOS

TaskFlow is a native SwiftUI Kanban app for iPhone and iPad. It stores boards on-device with SwiftData and includes local demo accounts, card checklists and comments, search and filters, an activity inbox, dashboard charts, deep links, and opt-in due-date reminders.

## Requirements

- macOS with Xcode 16 or later
- iOS 17 or later (deployment target)
- An iOS Simulator or a signed iPhone/iPad for running the app

Open `TaskFlow.xcodeproj`, select the `TaskFlow` scheme, and run on a simulator. No third-party runtime packages or account credentials are required.

From the command line on macOS:

```sh
xcodebuild -project TaskFlow.xcodeproj \
  -scheme TaskFlow \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  CODE_SIGNING_ALLOWED=NO \
  test
```

## First run

Create a local account with any valid email address and a password of at least eight characters. A sample board is created automatically. Passwords and session tokens are stored in Keychain; account profile metadata and appearance/reminder preferences use `UserDefaults`. Boards and cards are stored in SwiftData.

Accounts and boards are local to the device. The included role selection demonstrates admin/member/viewer UI permissions; it is not server-side authorization. There is no account recovery, multi-device synchronization, production authentication, or APNs push service. Due-date reminders are local notifications and require notification permission.

## Features

- Create, search, rename, and delete boards; add, rename, reorder, and delete lists.
- Create and edit cards with descriptions, assignees, due dates, labels, and completion state.
- Move cards by drag and drop or by choosing a list in card details.
- Add checklist items and comments.
- Review board metrics and completion charts; filter cards by text, label, or overdue state.
- Review and clear in-app activity, adjust appearance, and opt in to due-date reminders.
- Open a board or card using `taskflow://board/<id>` or `taskflow://card/<id>`.

## Architecture

- `TaskFlow/App`: app lifecycle, session restoration, tab navigation, and deep links.
- `TaskFlow/Core`: SwiftData models/store, local authentication, Keychain, API client boundary, and reminders.
- `TaskFlow/Features`: SwiftUI screens organized by feature.
- `TaskFlowTests`: isolated store and auth unit tests.
- `TaskFlowUITests`: simulator UI flow.

The app uses a local repository implementation now. `APIClient` provides an injectable `URLSession` boundary for a future backend; the local demo session token is not sent to a server.

## CI and distribution

`.github/workflows/ios.yml` builds and runs unit/UI tests on a macOS runner. App Store or device distribution requires a developer-owned Apple signing identity and provisioning profile; those credentials must be configured as CI secrets and must not be committed.
