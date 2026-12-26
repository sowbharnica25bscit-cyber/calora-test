# Callora Release Preparation Guide (Android & iOS)

## 1. App Branding & Identifiers
- **App Name:** Callora
- **Bundle / Application ID:** `com.callora.app.callora`
- **Version:** `1.0.0+1` (`versionName: 1.0.0`, `versionCode: 1`)
- **Supported Locales:** English (`en`), Spanish (`es`), Arabic (`ar`, RTL), Tamil (`ta`)

## 2. Store Metadata Draft
- **Short Description (Play Store / Subtitle):** Local community coordination, emergency contacts & safety alerts.
- **Full Description:**
  Callora helps neighborhoods coordinate safely before, during, and after emergencies. Manage verified emergency contacts with offline access, organize family and volunteer groups, broadcast severity-tiered alerts with clear instructions, view shelters and incident pins on your community map, check in with live safety status, and protect personal data with granular privacy controls.
- **Category:** Social / Lifestyle / Emergency & Safety Utility
- **Privacy Summary:** Offline-first architecture. Emails and phone numbers are redacted before entering local diagnostic logs. Location beacons remain approximate unless explicitly upgraded or triggered by SOS.

## 3. Permissions
### Android (`android/app/src/main/AndroidManifest.xml`)
- `INTERNET` — sync announcements, alerts, and messaging
- `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION` — zone sharing & SOS beacon
- `POST_NOTIFICATIONS` — emergency alert & group push delivery
- `CALL_PHONE` — one-tap emergency dialing (with `tel:` / `smsto:` `<queries>`)

### iOS (`ios_release/Info.plist.template`)
- `NSLocationWhenInUseUsageDescription`
- `NSLocationAlwaysAndWhenInUseUsageDescription`
- `NSContactsUsageDescription`
- `NSCameraUsageDescription`
- `NSPhotoLibraryUsageDescription`

## 4. Signing Configuration
- **Android:** Copy `android/key.properties.example` to `android/key.properties` and point `storeFile` to your upload keystore. Do **not** commit `key.properties` or `.jks` files. `build.gradle.kts` falls back to debug signing locally if `key.properties` is absent.
- **iOS:** Open `ios/Runner.xcworkspace` on macOS in Xcode, select your Apple Developer Team, and configure automatic or manual provisioning for `com.callora.app.callora`.

## 5. Build Commands
```powershell
# Android Release APK
cd Source-Code
flutter build apk --release

# Android App Bundle (Play Store)
flutter build appbundle --release
```
```bash
# iOS Release IPA (requires macOS + Xcode + Apple Developer signing)
cd Source-Code
flutter build ipa --release
```

## 6. Final Smoke Test Checklist
- [ ] Cold launch resolves Splash -> Auth / Onboarding / Dashboard cleanly.
- [ ] Email, Phone OTP, and Google Sign-In flows handle validation & errors.
- [ ] Community joining via invite code/link, search, and creation work offline.
- [ ] Emergency contacts reorder, show offline badges, and offer Call/SMS actions.
- [ ] Announcements support media previews, scheduling, pinning, and read tracking.
- [ ] Alerts include severity, location, instructions, affected member, and receipt confirmation.
- [ ] Privacy toggles restrict phone, address, location, medical notes, and notifications.
- [ ] Language switcher flips Arabic (`ar`) into RTL mirroring cleanly.
- [ ] Error diagnostics screen captures errors without leaking emails or phone numbers.
