# Installing the IPA and signing

## Option A: free, no paid account (start here)

Every run produces `Orbit-unsigned-ipa`. Download it from the run's Artifacts section on GitHub, then install it with a sideloading tool that signs with your own Apple ID:

- **Sideloadly** (Windows or Mac), **AltStore**, or **SideStore**.
- Free Apple IDs can sideload, but the app expires after 7 days and must be re-signed. Limit: 3 sideloaded apps at once.
- The phone needs Developer Mode on (Settings > Privacy & Security > Developer Mode).
- Change the bundle ID if the tool complains it is taken: set a repository variable `BUNDLE_ID` (Settings > Secrets and variables > Actions > Variables).

Local notifications (what Orbit uses) work with free sideloading. No push entitlement is needed.

## Option B: signed IPA in CI (requires paid Apple Developer Program, USD 99/yr)

Needed for ad-hoc distribution to registered devices, TestFlight, or the App Store.

1. In the Apple Developer portal, register an App ID matching your `BUNDLE_ID`.
2. Create an **Apple Distribution** certificate. Without a Mac, generate the CSR with OpenSSL (`openssl req -new -newkey rsa:2048 -nodes -keyout key.pem -out request.csr`), upload it, download the `.cer`, then build the `.p12`:
   `openssl x509 -inform der -in distribution.cer -out cert.pem`
   `openssl pkcs12 -export -inkey key.pem -in cert.pem -out cert.p12`
3. Create a provisioning profile for the App ID (Ad Hoc needs your device UDIDs registered; App Store for TestFlight).
4. Encode: `base64 -i cert.p12 | pbcopy` style, or `base64 cert.p12 > cert.b64` (same for the `.mobileprovision`).
5. Add repository **secrets**:

| Secret | Value |
|---|---|
| `BUILD_CERTIFICATE_BASE64` | base64 of the `.p12` |
| `P12_PASSWORD` | password you set on the `.p12` |
| `BUILD_PROVISION_PROFILE_BASE64` | base64 of the `.mobileprovision` |
| `KEYCHAIN_PASSWORD` | any random string |
| `APPLE_TEAM_ID` | 10-character team ID |
| `PROVISIONING_PROFILE_NAME` | the profile's name in the portal |

6. Add repository **variables**: `ENABLE_SIGNED_BUILD` = `true`, and optionally `EXPORT_METHOD` (`ad-hoc` default, `app-store-connect`, or `development`; it must match the profile type) and `BUNDLE_ID`.

The `signed` job then uploads `Orbit-signed-ipa`.

Before an App Store submission, add real 1024x1024 artwork to `Orbit/Assets.xcassets/AppIcon.appiconset`.
