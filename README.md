# Orbit

A floating-menu notification hub for iPhone, built with SwiftUI and no dependencies. It works with what iOS actually allows: it manages Orbit's own notifications and cannot read or control other apps'. See [docs/SCOPE.md](docs/SCOPE.md) for the honest breakdown.

## Build without a Mac

1. Push this folder to a GitHub repository (branch `main`).
2. Open the Actions tab and run **Build IPA** (it also runs on every push).
3. Download the `Orbit-unsigned-ipa` artifact and install it with Sideloadly or AltStore. See [docs/SIGNING.md](docs/SIGNING.md).

The Xcode project is generated from `project.yml` by XcodeGen on the runner, so no `.xcodeproj` is committed.

## Layout

- `Orbit/Core`: notification service, delegate, detectable-app catalog
- `Orbit/Features`: floating menu and the Inbox, Apps and Reminders screens
- `scripts/check_schemes.py`: keeps the app catalog and Info.plist in sync
- `.github/workflows/build-ipa.yml`: unsigned build always, signed build optional
