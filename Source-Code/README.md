# Source-Code/ — Callora

Flutter application for **Callora**, a mobile application for local community coordination, emergency contacts, safety alerts, announcements, opt-in location sharing, and role-based access control.

## Folder Structure (`lib/`)

```text
lib/
├── main.dart
├── app/                 # Root app widget & session state controller
├── core/
│   ├── constants/       # Feature definitions & RBAC metadata
│   ├── navigation/      # Routes, router & guards
│   └── theme/           # Callora Design System (colors, type, spacing, icons, a11y, light/dark)
├── data/                # Local offline-first seed repositories
├── domain/              # Enums and immutable models for communities, contacts, alerts, roles
├── shared/widgets/      # Reusable Callora buttons, inputs, cards, and navigation shell
└── features/            # Screen modules (splash, auth, onboarding, dashboard, community, contacts, alerts, profile, settings)
```

## Commands

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080
flutter run
flutter build apk --release
```
