# Callora — Requirements & Core Features (Phase 2)

**Callora** is a local community coordination and emergency contact mobile application designed for neighborhood mutual aid, rapid incident escalation, and clear role-based stewardship.

---

## 1. Core Features

| # | Feature | Capabilities | Primary Screens |
|---|---|---|---|
| 1 | **Community Management** | Create/join local neighborhood groups via verified invite codes, inspect block/zone coverage, and view verification status. | Community, Dashboard |
| 2 | **Member Profiles** | Maintain resident unit/block metadata, availability status (`Available`, `On Duty`, `Away`, `Needs Check-In`), and optional accessibility/medical notes. | Profile, Community |
| 3 | **Emergency Contacts** | Curated personal & community emergency directory (`Medical`, `Fire & Rescue`, `Neighborhood Watch`, `Family`, `Utility`) with priority pinning and quick-action sheet. | Contacts, Dashboard |
| 4 | **Alerts** | Severity-tiered community alerts (`Critical SOS`, `Urgent`, `Advisory`), status lifecycle (`Active` -> `Acknowledged` -> `Resolved`), and broadcast composer. | Alerts, Dashboard |
| 5 | **Announcements** | Community bulletins (`Safety`, `Maintenance`, `Event`, `General`) with pinned priority notices and author role attribution. | Community, Dashboard |
| 6 | **Location Sharing** | Privacy-first, time-boxed opt-in sharing with selectable precision (`Approximate Zone` vs `Exact Beacon`) and emergency SOS override toggle. | Alerts, Profile, Dashboard |
| 7 | **Role-Based Access (RBAC)** | Enforces clear capabilities across `Resident`, `Block Coordinator`, `Community Admin`, and `Emergency Responder`. | All authenticated screens |

---

## 2. Role-Based Access Matrix

| Permission | Resident | Block Coordinator | Community Admin | Emergency Responder |
|---|:---:|:---:|:---:|:---:|
| View community, contacts, alerts & announcements | Yes | Yes | Yes | Yes |
| Trigger personal emergency SOS / request help | Yes | Yes | Yes | Yes |
| Create standard announcements | No | Yes | Yes | Yes |
| Pin / unpin priority announcements | No | No | Yes | No |
| Broadcast community-wide critical alerts | No | Yes | Yes | Yes |
| Acknowledge / resolve active alerts | No | Yes | Yes | Yes |
| Manage community members & roles | No | No | Yes | No |
| Verify official emergency contacts | No | Yes | Yes | No |
| View exact location beacons during alerts | No | Yes | Yes | Yes |

---

## 3. Navigation Architecture Summary (Phase 3)

- **Pre-shell flow**: `Splash` (`/splash`) -> resolves session & onboarding state -> `Authentication` (`/auth`) or `Onboarding` (`/onboarding`) or `Dashboard` (`/dashboard`).
- **Authenticated shell (4 primary tabs)**: `Dashboard` (`/dashboard`), `Community` (`/community`), `Contacts` (`/contacts`), `Alerts` (`/alerts`).
- **Secondary destinations**: `Profile` (`/profile`) and `Settings` (`/settings`), accessible from the top app bar and dashboard quick controls.
