# What Orbit can and cannot do on iOS

Your brief asked for an app that reads other apps' notifications, lists installed apps, toggles their notifications, and floats a menu over the phone. iOS does not permit most of that to third-party apps. Orbit implements the closest legitimate version.

## What iOS blocks

| Requested | Reality | What Orbit does instead |
|---|---|---|
| Read notifications from other apps | No public API. Apple DTS has stated that the notification system exposes no API for managing its data. | The Inbox shows notifications Orbit itself delivered (`getDeliveredNotifications`). |
| Detect installed apps | No list is available. The only public technique is `canOpenURL` for schemes declared in `LSApplicationQueriesSchemes`, capped at 50. | A built-in list of 24 popular apps is checked. Unlisted apps are invisible. An installed app that doesn't answer to its scheme shows as "Not detected". |
| Enable or disable other apps' notifications | Not possible. Only the user can, in Settings > Notifications. | Orbit offers a per-app daily check-in (Orbit's own notification that opens the app). The Apps screen links to Settings and says where to go. |
| Floating menu over other apps | iOS has no system overlay for third-party apps. | A draggable floating menu inside Orbit that serves as its navigation. |
| Real app icons for other apps | Not accessible. | SF Symbols. No fake artwork. |

Notification Forwarding (iOS 26.3+) exists because of EU Digital Markets Act rules. It forwards notifications to one accessory device at a time, is aimed at hardware makers, and is not a way for an on-phone app to read other apps' notifications. Orbit does not use it.

## What works

- Permission flow with explanations for not-determined and denied states, and a direct route to Settings.
- Inbox of Orbit's delivered notifications: swipe to remove, clear all, pull to refresh, empty and permission states.
- Apps: detection plus a per-app daily check-in with an adjustable time. State is read from the system's pending requests, so the toggles always reflect reality.
- Reminders: one-off notifications with title, note and time, plus a list of everything scheduled, cancellable by swipe.
- Foreground banners, and tapping a check-in opens the target app.

## Architecture

`NotificationService` (single `@MainActor` source of truth, wraps `UNUserNotificationCenter`) -> SwiftUI views through `@EnvironmentObject`. `NotificationDelegate` handles foreground presentation and taps. `AppCatalog` holds the detectable apps. No third-party dependencies. iOS 17+, Swift 5 language mode.

## Not verified

This was written without access to a Swift compiler or Xcode. The first GitHub Actions run is the first real compile. If it fails, the `build-log` artifact has the errors. Send it back and I'll fix them. Also untested: layout on device, and the app icon (a placeholder slot with no artwork).
