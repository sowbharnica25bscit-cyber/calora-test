# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [621dc12] - 2026-12-26 10:11:32 IST

- **Progression**: `8030020` --> `e591d7b` --> `621dc12`
- **Old Commit Hash**: `8030020` (changelog commit: `e591d7b`)
- **New Commit Hash**: `621dc12`
- **Timestamp (IST)**: `2026-12-26 10:11:32 IST`
- **Commit Message**: `docs(readme): add Callora overview, features, end users, and technical flow`

### Progression Summary
Replaced the placeholder root README.md with full Callora documentation for the GitHub repository.
Listed the app name, all core features across Phases 1-20 plus privacy, i18n/RTL, error handling/analytics, and release prep.
Documented the four end-user roles, a Mermaid technical flow diagram, repository layout, and quick run/test/build commands.

### Keylogger Report
Checked latest keylog setup/keylogger/Windows/logs/2026-12-24__15-06-58.log (6.8 KB, last written 2026-12-24 15:58:29).
No newer keylogger .log file was recorded for the 2026-12-26 README update request.
README.md was authored directly from the verified repository structure and implemented Callora source files.

---

## [8030020] - 2026-12-26 10:01:31 IST

- **Progression**: `0eece34` --> `2d5c10c` --> `8030020`
- **Old Commit Hash**: `0eece34` (changelog commit: `2d5c10c`)
- **New Commit Hash**: `8030020`
- **Timestamp (IST)**: `2026-12-26 10:01:31 IST`
- **Commit Message**: `feat(callora): add privacy, i18n/RTL, error handling/analytics, tests, and release prep`

### Progression Summary
Added Privacy & Permissions controls for phone, address, location, medical details, notification permissions, and family/community visibility (/privacy).
Added Accessibility & Internationalization with English, Spanish, Arabic (RTL), and Tamil localization plus RTL layout mirroring in CalloraApp and SettingsScreen.
Implemented centralized Error Handling & privacy-conscious Analytics with automatic email/phone redaction, crash reports, event logs (/diagnostics), and shared loading/empty/error state views.
Added unit, widget, and end-to-end integration tests (26/26 passing, zero analyzer issues) and prepared Android/iOS release manifests, signing config template, and release guide.

### Keylogger Report
Checked latest keylog setup/keylogger/Windows/logs/2026-12-24__15-06-58.log (6.8 KB, last written 2026-12-24 15:58:29).
No newer keylogger .log file was recorded for the 2026-12-26 session; all changes in this commit were generated and verified by the assistant.
Verified with flutter analyze (0 issues) and flutter test (26/26 passing); Android release APK build is still running via Gradle.

---

## [0eece34] - 2026-12-24 15:59:29 IST

- **Progression**: `7191aa3` --> `dd3e321` --> `0eece34`
- **Old Commit Hash**: `7191aa3` (changelog commit: `dd3e321`)
- **New Commit Hash**: `0eece34`
- **Timestamp (IST)**: `2026-12-24 15:59:29 IST`
- **Commit Message**: `feat(callora): implement phases 16-20 messaging, map, safety status, admin tools, and offline cache`

### Progression Summary
Added Community Messaging (Phase 16) with private and group threads, image captions, read receipts, timestamps, safety policy banners, and message flagging/moderation.
Added Community Safety Map (Phase 17) displaying the sector boundary polygon and interactive pins for meeting points, shelters, safe locations, and emergency incidents.
Implemented Live Safety Status check-in (Phase 18) with Safe, Need Assistance (auto-escalates Critical SOS), and Unavailable controls, plus Admin & Moderator Tools (Phase 19) for members, invites, warnings, reports, and announcement permissions.
Built Offline & Local Storage cache management (Phase 20) with simulated offline mode, sync, and clear actions; verified with zero analyzer issues and 19/19 passing tests.

### Keylogger Report
Checked latest keylog setup/keylogger/Windows/logs/2026-12-24__15-06-58.log (6.8 KB, last written 2026-12-24 15:58:29).
It covers this session's prompt activity in VS Code requesting Phases 16-20 and resuming completion; unrelated earlier browser activity is omitted for privacy.
All Dart models, controller workflows, UI screens, and widget tests for Phases 16-20 were authored and verified by the assistant using flutter analyze and flutter test.

---

## [7191aa3] - 2026-12-24 15:28:34 IST

- **Progression**: `2addb8f` --> `12f7194` --> `7191aa3`
- **Old Commit Hash**: `2addb8f` (changelog commit: `12f7194`)
- **New Commit Hash**: `7191aa3`
- **Timestamp (IST)**: `2026-12-24 15:28:34 IST`
- **Commit Message**: `feat(callora): implement phases 11-15 contacts, groups, announcements, alerts, and notifications`

### Progression Summary
Upgraded Emergency Contacts (Phase 11) with priority reordering, phone and SMS actions, member assignments, and offline cache toggles.
Added admin-managed Contact Groups (Phase 12) for Neighbourhood, Family, Building, and Volunteer coordination inside the Contacts screen.
Enhanced Announcements (Phase 13) with media/image previews, scheduling, category filters, and read/unread tracking, and expanded Emergency Alerts (Phase 14) with instructions, affected members, and receipt confirmation.
Integrated Push Notifications (Phase 15) with an inbox, unread badge, channel preferences, and simulated delivery triggers; verified with zero analyzer issues and 17/17 passing tests.

### Keylogger Report
Checked latest keylog setup/keylogger/Windows/logs/2026-12-24__15-06-58.log (3.8 KB, last written 2026-12-24 15:24:32).
It covers this session's prompt activity in VS Code requesting Phases 11-15; unrelated browser activity earlier in the log is omitted for privacy.
All Dart models, controller workflows, UI screens, and widget tests for Phases 11-15 were authored and verified by the assistant using flutter analyze and flutter test.

---

## [2addb8f] - 2026-12-24 15:13:51 IST

- **Progression**: `630804b` --> `4616f0e` --> `2addb8f`
- **Old Commit Hash**: `630804b` (changelog commit: `4616f0e`)
- **New Commit Hash**: `2addb8f`
- **Timestamp (IST)**: `2026-12-24 15:13:51 IST`
- **Commit Message**: `feat(callora): implement phases 6-10 onboarding, auth, community setup, profiles, and dashboard`

### Progression Summary
Upgraded the 3-step onboarding flow (Phase 6) with detailed local coordination, emergency contact management, and safety alert/privacy walkthroughs.
Implemented multi-method authentication (Phase 7) covering email/password, phone OTP, and Google sign-in with validation, loading states, password recovery, and error handling.
Added Community Onboarding (Phase 8) to join via invite code, invitation link, or search, or create a new hub, plus editable Member Profiles with privacy settings (Phase 9) and an expanded Dashboard with quick actions and status controls (Phase 10).
Verified zero analyzer issues and 14/14 passing widget tests across all Callora screens and flows.

### Keylogger Report
Checked latest keylog setup/keylogger/Windows/logs/2026-12-24__15-06-58.log (1.8 KB, last written 2026-12-24 15:11:52).
It records unrelated browser sign-in activity (omitted for privacy) followed by the user typing 'continue the resumed process of phase 6-10' in VS Code.
All Dart source, model, screen, and test changes for Phases 6-10 were authored and verified by the assistant using flutter analyze and flutter test.

---

## [630804b] - 2026-12-24 14:44:57 IST

- **Progression**: `f72830f` --> `27b71fb` --> `630804b`
- **Old Commit Hash**: `f72830f` (changelog commit: `27b71fb`)
- **New Commit Hash**: `630804b`
- **Timestamp (IST)**: `2026-12-24 14:44:57 IST`
- **Commit Message**: `feat(callora): implement phases 1-5 app structure, design system, navigation, and splash`

### Progression Summary
Scaffolded the Callora Flutter project (Android and Web) in Source-Code/ and defined all seven core community coordination features and RBAC permissions.
Implemented the Material 3 Callora design system with light, dark, and high-contrast palettes, typography, spacing, icons, accessibility helpers, and reusable components.
Created the 9-screen navigation architecture (splash, auth, onboarding, dashboard, community, contacts, alerts, profile, settings) with route guards and responsive shell navigation.
Built the animated SplashScreen resolving auth and onboarding status, verified by zero analyzer issues and 9 passing tests.

### Keylogger Report
Checked latest keylog setup/keylogger/Windows/logs/2026-12-24__14-21-27.log (46 bytes, last written 2026-12-24 14:24:11).
It records earlier user approval prompts ('what i have to do next', 'yes commit') with no newer keystrokes captured for the 14:43 commit instruction.
All Callora Flutter code, documentation, and widget tests in Source-Code/ were generated and verified by the assistant with flutter analyze and flutter test.

---

## [f72830f] - 2026-12-24 14:28:51 IST

- **Progression**: `337ed7d` --> `f72830f`
- **Old Commit Hash**: `337ed7d`
- **New Commit Hash**: `f72830f`
- **Timestamp (IST)**: `2026-12-24 14:28:51 IST`
- **Commit Message**: `chore(template): add Common-Template baseline at repo root`

### Progression Summary
Moved the Common-Template scaffolding folders (Source-Code, apk, assets, setup) and root config files (opencode.json, PROMPT.md, .gitignore) to the repository root.
Removed the nested Common-Template directories and nested .git metadata so all template wiring lives cleanly in calora-test.
Preserved the root README.md and keylogger runtime logs locally while tracking setup/keylogger/Windows/logs/.gitkeep.

### Keylogger Report
Checked latest keylog setup/keylogger/Windows/logs/2026-12-24__14-21-27.log (46 bytes).
It records the user typing 'what i have to do next' and confirming with 'yes commit' to approve the baseline template commit.
No direct source edits were typed by hand; changes reflect relocating the template files to the root and wiring setup/.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
