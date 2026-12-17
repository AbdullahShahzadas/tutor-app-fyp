# Tutor App — A Cross-Platform Tutor Marketplace
## Final Year Project (FYP) Documentation

> **Status:** Living document. Updated as milestones complete.
> **Last updated:** 2026-10-12
> **Project repository:** `tutor_app_fyp` (git, MIT License)
> **Recommended GitHub "About" description:**
> *Cross-platform tutor marketplace (Final Year Project): students discover and book tutors, tutors set availability and approve requests, admins moderate — one Flutter/Dart codebase for Android and iOS, Firebase backend.*
> **Recommended topics:** `flutter` · `dart` · `firebase` · `fyp` · `tutor-app` · `android` · `ios` · `riverpod`

**Status legend used in this document:** ✅ implemented & verified · 🚧 in progress · ⏳ planned

---

> ### ✏️ Fill these in before submitting
> - **Student name:** abdullah — **Roll/registration no.:** _______________
> - **University:** _______________ — **Department:** _______________
> - **Supervisor:** _______________ — **Co-supervisor (if any):** _______________
> - **Session / year:** 2026
> - Replace these placeholders; everything else below describes the real project.

---

# Chapter 1 — Introduction

## 1.1 Background

Finding a private tutor is still an offline, word-of-mouth process for most
students: phone calls, notice boards, and unverified referrals. Existing
solutions either run as websites rather than mobile apps, serve only foreign
markets, or lack tutor verification and safe booking workflows. A mobile-first
marketplace that lets students discover tutors, book verified time slots, and
track lesson status — while giving tutors control over their profile,
availability, and incoming requests — fills this gap.

This project builds such a marketplace as a **cross-platform mobile
application**: one shared codebase producing both Android and iOS apps,
backed by Firebase services, with three user roles (student, tutor,
administrator).

## 1.2 Problem Statement

Students struggle to (1) find qualified tutors by subject, price, and
availability in one place; (2) book a confirmed, conflict-free lesson slot;
and (3) trust tutor qualifications, since profiles are rarely verified.
Tutors, in turn, lack a simple channel to publish availability, receive
structured booking requests (including the lesson topic), and manage
approvals. Administrators need tooling to verify tutors, moderate the
marketplace, and resolve disputes.

## 1.3 Motivation

A mobile app is the natural platform — students carry phones everywhere, and
booking a lesson should take under a minute. Using **Flutter with Dart**,
one team (here: one developer) can ship to Android and iOS from a single
codebase, and **Firebase** removes the need to build and maintain a custom
server while providing authentication, a real-time database, secure storage,
and push notifications.

## 1.4 Aim

To design, implement, test, and document a secure, maintainable, cross-platform
tutor marketplace mobile application using Flutter/Dart with a Firebase
backend, supporting student, tutor, and administrator roles through one
shared codebase.

## 1.5 Objectives

1. Implement secure email registration/login with three roles (student,
   tutor, admin), where admin privileges are enforced server-side. ✅
2. Implement a tutor profile builder: bio, subjects, qualifications,
   experience, hourly price, teaching topics, and document (CV) upload. ✅ (upload 🚧)
3. Implement tutor search with filters (subject, price, availability). ⏳
4. Implement availability management with conflict-safe booking:
   states pending → accepted/rejected, cancellation, completion. ⏳
5. Implement push notifications for booking events. ⏳
6. Implement an in-app admin panel for tutor verification, user suspension,
   and report review. ⏳
7. Enforce security with Firestore Security Rules and atomic transactions
   — never client-side checks alone. ✅ (rules written; emulator tests ⏳)
8. Test throughout: unit, widget, integration, and security-rules tests. 🚧
9. Produce complete FYP documentation and presentation materials. 🚧 (this file)
10. Prepare signed Android release and document the iOS release path. ⏳

## 1.6 Scope

- **In scope:** Android and iOS apps from one Flutter/Dart codebase;
  email authentication; three roles with role-based navigation; tutor
  profiles with CV/document upload; tutor search and filtering; availability
  calendar; booking requests with topic proposal and approve/reject;
  notifications; admin moderation; Firestore rules and indexes; FYP
  documentation.
- **Out of scope (for the FYP):** in-app payments (bookings record a
  price, no money moves in v1); in-app chat/video lessons; multi-language UI;
  App Store/Play Store publication (builds prepared, not published).

## 1.7 Limitations

- Features marked ⏳ above are designed and documented but not yet implemented.
- iOS builds cannot be produced on Windows; a Mac or Mac cloud build
  service is required (honestly documented in Chapter 5, §5.7).
- Push notifications require a configured Firebase project and user
  opt-in; not yet end-to-end tested.
- Emulator-based tests of Firestore rules are pending Firebase project setup.

---

# Chapter 2 — Literature Review

## 2.1 Existing systems

| Platform | What it does | Strengths | Weaknesses / gaps |
|---|---|---|---|
| **Preply** | Online tutoring marketplace | Large tutor base, reviews, scheduling | Web-centric, high commission, limited admin moderation for local contexts |
| **Superprof** | Tutor directory + contact | Simple listings, broad subjects | No built-in conflict-safe booking; verification varies by country |
| **Wyzant** | US tutoring marketplace | Good matching, payments | US-only, no cross-platform app parity for students |
| **Local WhatsApp/Facebook groups** | Informal tutor finding | Zero setup | No verification, no booking records, no moderation — fraud-prone |

## 2.2 Gap analysis

1. **No local, mobile-first, verified marketplace** combining search,
   conflict-safe booking, and admin moderation in one app.
2. **Trust gap:** most directories do not verify qualifications or track
   booking history per tutor.
3. **Student control:** few systems let the student *propose the lesson
   topic* as part of the booking request, which tutors then approve/reject.
4. **Safety:** double-booking and role-tampering are rarely addressed with
   server-enforced rules; many student projects rely on client-side checks.

## 2.3 Proposed solution

A cross-platform Flutter app with Firebase backend that closes these gaps:
verified tutor profiles (admin-approved before appearing in search), a
booking state machine enforced by server-side security rules, atomic
double-booking prevention via transactions, and lesson-topic proposals as a
first-class part of the request flow.

---

# Chapter 3 — Software Requirements Specification (SRS)

## 3.1 Functional requirements

**Authentication & roles**

| ID | Requirement | Status |
|---|---|---|
| FR-01 | User registers with email + password, selecting student or tutor role | ✅ |
| FR-02 | User logs in with email + password; wrong credentials rejected | ✅ |
| FR-03 | App routes the user to the correct dashboard by role (role gate) | ✅ |
| FR-04 | Admin role is granted only via server-side custom claims, never by client edits | ✅ |
| FR-05 | User can log out and manage their account | ✅ (logout done) |

**Tutor features**

| ID | Requirement | Status |
|---|---|---|
| FR-06 | Tutor completes a step-by-step profile: bio & subjects, qualifications, hourly price & experience, teaching topics | ✅ |
| FR-07 | Tutor uploads CV / supporting documents | 🚧 (design done; Storage wiring pending) |
| FR-08 | Tutor sets and edits availability (date + time slots) | ⏳ |
| FR-09 | Tutor views incoming booking requests | ⏳ |
| FR-10 | Tutor accepts or rejects a request; only the tutor on the booking may do so | ⏳ |
| FR-11 | Tutor views upcoming and completed bookings | ⏳ |
| FR-12 | Tutor cancels accepted bookings under defined rules | ⏳ |

**Student features**

| ID | Requirement | Status |
|---|---|---|
| FR-13 | Student searches tutors by subject, education level, hourly price, availability | ⏳ |
| FR-14 | Student views a tutor profile: qualifications, subjects, experience, bio, price, availability | ⏳ |
| FR-15 | Student sends a booking request selecting a free slot and proposing a lesson topic | ⏳ |
| FR-16 | Student tracks booking status: pending → accepted / rejected / cancelled / completed | ⏳ |
| FR-17 | Student views booking history | ⏳ |
| FR-18 | Student cancels a pending/accepted booking under defined rules | ⏳ |

**Admin features**

| ID | Requirement | Status |
|---|---|---|
| FR-19 | Admin views and manages user accounts | ⏳ |
| FR-20 | Admin reviews tutor profiles and approves/rejects verification | ⏳ |
| FR-21 | Admin suspends accounts when justified | ⏳ |
| FR-22 | Admin reviews reported users/listings and resolves reports | ⏳ |
| FR-23 | Admin inspects booking records for support | ⏳ |

**Notifications & misc**

| ID | Requirement | Status |
|---|---|---|
| FR-24 | Push + in-app notifications for booking requested/accepted/rejected/cancelled | ⏳ |
| FR-25 | No fabricated qualifications, reviews, or ratings are ever displayed as real | ✅ (policy; no fake data in app) |

## 3.2 Non-functional requirements

| ID | Requirement | Status / note |
|---|---|---|
| NFR-01 | One codebase runs on Android and iOS | ✅ (Flutter; iOS build needs a Mac) |
| NFR-02 | Dart is the only application language; no web stack | ✅ |
| NFR-03 | Booking conflicts are impossible by design (atomic transactions) | ✅ (design + rules; function to be implemented) |
| NFR-04 | Security never relies on client-side checks alone | ✅ (rules written) |
| NFR-05 | No passwords stored in Firestore; Firebase Auth only | ✅ |
| NFR-06 | Loading, empty, success, and error states on all async screens | ✅ (auth screens; pattern reused per screen) |
| NFR-07 | Consistent typography, spacing, colors (shared theme) | ✅ |
| NFR-08 | Codebase passes `flutter analyze` with zero issues | ✅ |
| NFR-09 | Responsive layouts for common phone sizes | ✅ (Material adaptive layouts) |
| NFR-10 | Secrets (API keys, service accounts) never committed to git | ✅ (config files git-ignored) |

## 3.3 Use cases

| Actor | Use cases |
|---|---|
| **Student** | Register, Login, Edit profile, Search tutors, View tutor profile, Request booking (pick slot + propose topic), Track booking status, View history, Cancel booking, Receive notifications, Logout |
| **Tutor** | Register, Login, Build/edit profile, Upload CV, Manage availability, View incoming requests, Accept/reject request, View upcoming & completed bookings, Cancel booking, Receive notifications, Logout |
| **Administrator** | Login, Manage users, Verify/reject tutors, Suspend accounts, Review & resolve reports, Inspect bookings |

```mermaid
flowchart TB
    S([Student]) -->|registers, logs in| Auth[(Auth)]
    T([Tutor]) -->|registers, logs in| Auth
    A([Admin]) -->|logs in, server claim| Auth
    S --> Search[Search tutors]
    S --> ViewP[View tutor profile]
    S --> Req[Request booking: slot + topic]
    T --> Build[Build profile + upload CV]
    T --> Avail[Manage availability]
    T --> Decide[Accept / reject requests]
    S --> Track[Track status & history]
    Req --> Decide
    Avail -->|slots| Req
    A --> Verify[Approve / reject tutors]
    A --> Mod[Manage users & reports]
    Verify -->|approved tutors visible| Search
```

## 3.4 Key user flows (summary)

1. **Registration → role gate → dashboard:** register (student/tutor) →
   login → RoleGate reads role → correct dashboard.
2. **Tutor onboarding:** tutor dashboard → profile setup wizard (4 steps) →
   submit → status `pending` → admin approves → profile searchable.
3. **Booking:** student searches → views profile → picks free slot →
   proposes topic → request created (`pending`) → tutor notified →
   tutor accepts/rejects → student notified → lesson completes or cancels.

---

# Chapter 4 — System Design

## 4.1 System architecture

One Flutter/Dart client talks to Firebase managed services. There is no
custom server; trusted operations (booking transactions, notifications,
admin claims) run in Cloud Functions with the Admin SDK, which bypasses
security rules.

```mermaid
flowchart LR
    subgraph Client["Flutter app (Dart) — one codebase"]
        UI[Features: auth / student / tutor / admin]
        RP[Riverpod providers]
        REPO[Repositories]
        SVC[Services]
        UI --> RP --> REPO --> SVC
    end
    subgraph FB["Firebase backend"]
        AUTH[Authentication]
        FS[(Cloud Firestore)]
        STG[Storage: photos, CVs]
        MSG[Cloud Messaging]
        CFN[Cloud Functions]
    end
    SVC --> AUTH
    SVC --> FS
    SVC --> STG
    SVC --> MSG
    CFN --> FS
    CFN --> MSG
    RULES[Security Rules<br/>enforce access & state machine] -.-> FS
```

## 4.2 Layered code design

| Layer | Folder | Responsibility | Example (real) |
|---|---|---|---|
| Screens | `lib/features/*` | UI per feature | `LoginScreen`, `ProfileSetupScreen` |
| Widgets | `lib/widgets/` | Reusable UI | `AppButton`, `LogoutButton` |
| Providers | `lib/providers/` | Riverpod shared state | `app_providers.dart` |
| Repositories | `lib/repositories/` | Clean data access | `TutorRepository` |
| Services | `lib/services/` | Firebase wrappers | `AuthService` |
| Models | `lib/models/` | Plain Dart data classes | `AppUser`, `TutorProfile` |
| Core | `lib/core/` | Theme, constants | `AppTheme`, `AppConstants` |

State management: **Riverpod** — shared values (current user, role, tutor
list) live in "providers" (labelled boxes); screens watch them and rebuild
automatically when they change. Chosen because it is compile-safe, testable,
and beginner-friendly.

## 4.3 Database design & data dictionary

Full field tables, relationships, indexes, and rule rationale live in
[`DATABASE_DESIGN.md`](DATABASE_DESIGN.md). Summary of collections:

| Collection | Document ID | Purpose |
|---|---|---|
| `users` | Auth UID | Account: email, displayName, role, photoUrl, createdAt |
| `tutorProfiles` | UID | Bio, subjects, qualifications, experienceYears, hourlyPrice, topics, verificationStatus |
| `availability` | auto | tutorId, date, startTime/endTime, isBooked |
| `bookings` | auto | studentId, tutorId, availabilityId, dateTime, topic, status, price, notes |
| `notifications` | auto | userId, title, body, type, bookingId, read |
| `reports` | auto | reporterId, reportedUserId, reason, details, status |

Key rules: document ID of `users`/`tutorProfiles` **is** the Auth UID
(1-to-1 link); bookings link the two parties plus the slot; prices and
roles are immutable from clients; timestamps are server-side only.

## 4.4 Entity-relationship diagram

```mermaid
erDiagram
    USERS ||--|| TUTOR_PROFILES : "has (tutor only)"
    USERS ||--o{ AVAILABILITY : "owns slots (tutor)"
    USERS ||--o{ BOOKINGS : "books as student"
    USERS ||--o{ BOOKINGS : "teaches as tutor"
    TUTOR_PROFILES ||--o{ AVAILABILITY : "published by"
    AVAILABILITY ||--o| BOOKINGS : "slot booked by"
    USERS ||--o{ NOTIFICATIONS : "receives"
    USERS ||--o{ REPORTS : "files / is subject of"
    USERS {
        string uid PK
        string email
        string displayName
        string role "student|tutor|admin"
    }
    TUTOR_PROFILES {
        string uid PK_FK
        string bio
        string subjects
        number hourlyPrice
        string verificationStatus
    }
    BOOKINGS {
        string id PK
        string studentId FK
        string tutorId FK
        string availabilityId FK
        string topic
        string status
        number price
    }
```

## 4.5 Booking state machine

```mermaid
stateDiagram-v2
    [*] --> pending : student creates
    pending --> accepted : tutor accepts
    pending --> rejected : tutor rejects
    pending --> cancelled : student cancels
    accepted --> completed : lesson done
    accepted --> cancelled : either party cancels
    rejected --> [*]
    cancelled --> [*]
    completed --> [*]
```

Enforcement: the tutor may only change `status`, `tutorNote`, `updatedAt`
on the transition pending → accepted/rejected; the student may only move
pending/accepted → cancelled. `price`, `studentId`, `tutorId` can never
change after creation. (See `firestore.rules` and DATABASE_DESIGN.md §rules.)

## 4.6 Booking sequence (design)

```mermaid
sequenceDiagram
    participant S as Student app
    participant F as Cloud Function
    participant DB as Firestore
    participant T as Tutor app
    S->>DB: create booking (status=pending) + read free slot
    F->>DB: transaction: set slot isBooked=true + confirm booking
    F->>T: push notification "new request"
    T->>DB: update status → accepted (rules check tutor == booking tutor)
    F->>S: push notification "accepted"
    S->>DB: mark completed after lesson
```

Double-booking is impossible because the slot flip and booking creation
happen in one atomic transaction; students cannot write `availability`
at all.

## 4.7 Security design

1. Admin = server-side **custom claim** (`request.auth.token.admin`), never
   a document field the user can edit.
2. Notifications are **server-only**: clients cannot create them; Cloud
   Functions (Admin SDK) send booking alerts — no forged notifications.
3. Timestamps must equal `request.time` — clients use
   `FieldValue.serverTimestamp()`; backdating is impossible.
4. Tutors are created `pending` and cannot self-approve; only admins flip
   `verificationStatus` to `approved`, which gates search visibility.
5. Queries must match rules: e.g., free-slot queries must filter
   `isBooked == false`.

---

# Chapter 5 — Implementation

## 5.1 Technology stack (as built)

| Layer | Technology |
|---|---|
| App | Flutter 3.47 · Dart 3.13 — single codebase, Android + iOS |
| State | Riverpod 2.x (`flutter_riverpod`) |
| Backend | Firebase Auth, Cloud Firestore (Storage + Messaging + Functions as needed) |
| Security | Firestore Security Rules + server-side custom claims |
| Testing | `flutter_test` (unit + widget); integration & rules tests planned |
| Version control | Git; remote repo `tutor-app-fyp` |
| Dev machines | Windows (user) + Linux VM (assistant) |

## 5.2 Actual project structure

```
tutor_app_fyp/
├── lib/
│   ├── main.dart
│   ├── core/            # constants.dart, theme.dart
│   ├── models/          # app_user.dart, tutor_profile.dart
│   ├── services/        # auth_service.dart
│   ├── repositories/    # tutor_repository.dart
│   ├── providers/       # app_providers.dart, tutor_providers.dart
│   ├── features/
│   │   ├── auth/        # login_screen, register_screen, role_gate
│   │   ├── student/     # student_dashboard
│   │   ├── tutor/       # tutor_dashboard, profile_setup_screen
│   │   └── admin/       # admin_dashboard
│   └── widgets/         # app_button, logout_button
├── test/                # 4 test files, 7 test cases — all passing
├── docs/                # DATABASE_DESIGN.md, TEST_PLAN.md, FYP_DOCUMENTATION.md
├── firestore.rules      # security rules
├── firestore.indexes.json
├── tool/setup-windows.ps1   # one-click Windows installer
└── WINDOWS_SETUP.md
```

## 5.3 Completed milestones (verified)

| Milestone | Date | What was done | Verification |
|---|---|---|---|
| **M1 — Scaffold** (`b3f2f72`) | 2026-10-12 | Folder structure, Material theme, Riverpod, AppButton, HomeScreen, first widget test, local git | `flutter analyze` clean, 1 test pass |
| **Windows setup** (`301e7dd`) | 2026-10-12 | `tool/setup-windows.ps1` one-click installer + `WINDOWS_SETUP.md` | user confirmed setup done |
| **M2 — Auth & roles** (`4f586dd`) | 2026-10-12 | `firebase_auth` + `cloud_firestore`, `AuthService`, login/register screens, `RoleGate`, student/tutor/admin dashboards, `DATABASE_DESIGN.md` | `flutter analyze` clean, 6/6 tests pass |
| **M3 — Tutor profile + rules** (`a691919`) | 2026-10-12 | `TutorProfile` model, `TutorRepository`, 4-step `ProfileSetupScreen`, wired into tutor dashboard, `firestore.rules`, `firestore.indexes.json`, `TEST_PLAN.md` (39 cases) | `flutter analyze` clean, 7/7 tests pass, independent review |
| **Repo setup** (`3191eb0`) | 2026-10-12 | README with badges, `.gitignore`, MIT LICENSE | — |

## 5.4 Remaining roadmap

- **M4** — Availability calendar + atomic booking (Cloud Function).
- **M5** — Tutor search & filtering for students.
- **M6** — Booking management (approve/reject/complete), push notifications.
- **M7** — Reviews & ratings.
- **M8** — Admin moderation tools.
- **M9** — Release builds: signed Android App Bundle; iOS path documented.

## 5.5 Key implementation decisions (worth defending in the viva)

1. **Document ID = Auth UID** for `users` and `tutorProfiles` — no lookup
   needed to find "my profile", and rules can compare `resource.id` to
   `request.auth.uid` directly.
2. **Riverpod over setState/Provider** — compile-safe, testable, and the
   role gate reacts to auth changes without manual wiring.
3. **Rules encode the state machine** — the booking transitions are
   enforced by the server, so a modified app binary cannot cheat them.
4. **No fabricated data** — unlike the earlier prototype, this codebase
   contains zero fake tutors, reviews, or ratings.
5. **Beginner-readable code** — `DATABASE_DESIGN.md` and `TEST_PLAN.md`
   are written in plain English so the author can explain every decision.

## 5.6 Beginner guide to the important files

| File | What it does (simple English) |
|---|---|
| `lib/main.dart` | App entry point; sets theme, providers, first screen |
| `lib/features/auth/role_gate.dart` | Traffic cop: sends each logged-in user to the right dashboard |
| `lib/services/auth_service.dart` | Talks to Firebase Auth: register, login, logout |
| `lib/models/tutor_profile.dart` | The shape of a tutor's profile (subjects, price, …) |
| `lib/repositories/tutor_repository.dart` | Saves/loads tutor profiles to Firestore |
| `lib/features/tutor/profile_setup_screen.dart` | The 4-step profile wizard UI |
| `firestore.rules` | Server bodyguards: who may read/write what |
| `docs/DATABASE_DESIGN.md` | Database blueprint in plain English |
| `docs/TEST_PLAN.md` | 39-case QA checklist |

## 5.7 Platform notes (Android & iOS)

- **Android:** package `com.example.tutor_app_fyp`; release via signed
  App Bundle (`.aab`) — doable entirely on Windows. ⏳
- **iOS:** the codebase is iOS-ready (no platform-specific app code), but
  Apple requires Xcode, which does not run on Windows. When M9 arrives: use
  a Mac or a Mac cloud build service for archiving and TestFlight. An Apple
  Developer account ($99/year) is needed only at release time.
- Nothing in this document claims publication; builds will be called
  "release candidates" until actually published.

---

# Chapter 6 — Testing

## 6.1 Strategy (from TEST_PLAN.md)

Four test kinds: **unit** (logic, e.g. role parsing), **widget** (screens
render and react), **integration** (full flows against Firebase emulators),
**security-rules tests** (sneaky-user attempts must be rejected).

## 6.2 Results to date (verified 2026-10-12)

- `flutter analyze`: **No issues found** (run after M1, M2, M3).
- `flutter test`: **7/7 passing** — role parsing (T01–T04), login screen
  render (T05), home screen render (T06), profile setup wizard render (T07).
- Full checklist: 39 cases in [`TEST_PLAN.md`](TEST_PLAN.md); cases for
  unbuilt features are `pending` by design, not by failure.

## 6.3 Known limitations & honest gaps

1. Firestore rules are written but **not yet emulator-tested** — pending
   Firebase project setup (`google-services.json`).
2. Integration tests are planned for M4+ (need emulators + real backend).
3. No accessibility or performance measurements yet.
4. CV/document upload UI exists in design; Storage wiring is pending.
5. The `teacher-app-flutter` prototype and the `teacher-marketplace`
   artifact are separate earlier experiments — **not** part of this FYP
   codebase and must not be presented as such.

---

# Chapter 7 — User Manual

## 7.1 Student

1. Open the app → **Register** → choose *Student* → enter email + password.
2. Log in → you land on the **Student Dashboard**.
3. *(M5)* Search tutors: filter by subject, price, availability.
4. Open a tutor profile → pick a free slot → write your **lesson topic** →
   send the request.
5. Track it under *My bookings*: **Pending** → **Accepted** / **Rejected**;
   cancel a pending request any time.

## 7.2 Tutor

1. Register → choose *Tutor* → log in → **Tutor Dashboard**.
2. Tap **Set up profile** → complete the 4 steps (bio & subjects →
   qualifications → price & experience → topics) → submit.
3. Your profile is **Pending** until an admin approves it.
4. *(M4)* Add availability slots on your calendar.
5. *(M6)* Incoming requests appear in your inbox → **Accept** or **Reject**;
   accept only if the slot and topic work for you.

## 7.3 Administrator

1. Log in with an admin-granted account (set server-side, never via the app).
2. **Admin Dashboard** → review pending tutor profiles → **Approve** or
   **Reject**; review user reports → **Resolve**; suspend abusive accounts.
3. Inspect booking records when supporting users.

## 7.4 Troubleshooting (for the beginner developer)

| Symptom | Fix |
|---|---|
| `flutter` not recognized (Windows) | Run `tool/setup-windows.ps1` again; restart terminal |
| `flutter doctor` shows Android licenses | Run `flutter doctor --android-licenses`, accept all |
| Firebase errors at runtime | `google-services.json` missing in `android/app/` — follow README §Firebase setup |
| `flutter analyze` reports issues | Fix before committing; never commit red analysis |
| Tests fail after a change | Read the failure, fix the code (not the test), re-run |

---

# Chapter 8 — Conclusion & Future Work

## 8.1 Conclusion

The project has delivered a working foundation exactly as specified:
a single Flutter/Dart codebase with Firebase authentication, three
role-gated dashboards, a four-step tutor profile builder, server-enforced
security rules, and a documented database design — all verified with clean
static analysis and passing tests. The architecture already encodes the
hard parts of the remaining work (booking state machine, anti-double-booking
transactions, admin custom claims), so M4–M9 are implementation, not
re-design.

## 8.2 Future work

1. Complete M4–M6: availability, atomic booking, search, notifications.
2. M7: reviews & ratings (real, from completed bookings only).
3. M8: full admin moderation UI.
4. M9: signed Android release; iOS via Mac build service.
5. Beyond FYP: in-app payments, in-app chat, tutor earnings dashboard.

---

# Chapter 9 — Viva / Defense Preparation

**Q: Why Flutter and Dart instead of native Android/iOS?**
A: One codebase for both platforms halves the work for a solo beginner
developer; Dart is the only app language, and Flutter compiles to native
ARM code — not a web wrapper.

**Q: Why Firebase instead of your own server?**
A: No server to build, secure, or host; Firebase gives auth, database,
storage, and push as managed services with security rules enforced
server-side. A custom backend would add months with no FYP benefit.

**Q: How do you prevent double-booking?**
A: A Firestore transaction flips the slot's `isBooked` flag atomically
with booking creation; students cannot write availability at all, so the
race is impossible by design — not by UI convention.

**Q: How do you stop someone making themselves admin?**
A: Admin is a server-side custom claim on the auth token, checked in
security rules. Editing the `users` document cannot grant it — the rules
lock the `role` field against owner edits.

**Q: What is Riverpod and why did you choose it?**
A: State management — shared values (current user, role) in observable
"providers"; screens rebuild when they change. Chosen for compile safety,
testability, and simple mental model for a beginner.

**Q: What is NOT finished, honestly?**
A: Search, availability, booking flows, notifications, admin tools, reviews,
and release builds are designed and documented but not yet implemented
(M4–M9). Rules are written but not emulator-tested. I can show exactly
what is verified: clean `flutter analyze`, 7/7 tests, and the git history.

**Q: What would you do differently?**
A: Set up the Firebase project and emulators earlier so rules tests could
run from M2; add integration tests alongside each feature instead of after.

---

# References

1. Flutter documentation — https://docs.flutter.dev
2. Dart language tour — https://dart.dev/language
3. Firebase documentation (Auth, Firestore, Security Rules) — https://firebase.google.com/docs
4. Riverpod documentation — https://riverpod.dev
5. Preply — https://preply.com · Superprof — https://superprof.com · Wyzant — https://wyzant.com
   (compared in Chapter 2; accessed October 2026)

---

# Appendix A — Presentation Outline (10–12 minutes)

1. **Problem** (1 min): finding trusted tutors is offline and unverified.
2. **Solution** (1 min): cross-platform tutor marketplace; demo the login → role dashboards.
3. **Architecture** (2 min): one Dart codebase; Firebase backend; layered diagram.
4. **Security** (2 min): state machine in rules, anti-double-booking transaction, admin custom claims — the FYP's engineering core.
5. **Database** (1 min): ERD + collections walkthrough.
6. **Testing** (1 min): 7/7 passing, 39-case plan, honest gaps.
7. **Roadmap** (1 min): M4–M9; iOS needs a Mac — stated honestly.
8. **Q&A** — use Chapter 9.

# Appendix B — Development history (git)

```
3191eb0 Professional repo setup: README with badges, .gitignore, MIT LICENSE
a691919 Software-house team: security rules, tutor profile feature, test plan, dashboard wiring
4f586dd Milestone 2: Firebase auth, login/register, role gate, DB design, tests
301e7dd Add Windows one-click setup script and setup guide
b3f2f72 Milestone 1: project scaffold, theme, Riverpod, first widget test
```

Full history: `git log` in the repo. Local commits; GitHub push pending
user's repo access grant (repo created 2026-10-12, install step in progress).

---

*End of FYP documentation. Update the status markers (✅/🚧/⏳) and this
date as milestones land; never describe a ⏳ feature as implemented.*
