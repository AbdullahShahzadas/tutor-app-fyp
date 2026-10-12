# Tutor App — Find & Book Tutors

![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.13-0175C2?logo=dart)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore%20%7C%20Storage-DD2C00?logo=firebase)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-34A853)
![License](https://img.shields.io/badge/License-MIT-green)

A tutor marketplace mobile app — my **Final Year Project**. Students discover
tutors, propose a lesson topic and book sessions. Tutors build rich profiles
(CV, subjects, qualifications, availability, hourly price) and approve or reject
requests. Administrators moderate the marketplace.

One **Flutter/Dart** codebase ships to **Android and iOS**, backed by
**Firebase** (Authentication, Firestore, Storage, Cloud Messaging).

## Features

**Students**
- Search and filter tutors by subject, price and rating
- Propose a lesson topic when requesting a booking
- Track request status: pending → accepted / rejected → completed

**Tutors**
- Step-by-step profile builder: bio & subjects, qualifications,
  hourly price & experience, teaching topics
- Upload CV / supporting documents
- Set availability and hourly price
- Approve or reject incoming lesson requests

**Administrators**
- Role dashboard with server-enforced admin privileges
- User and content moderation (in progress)

## Tech stack

| Layer        | Technology                                                        |
|--------------|-------------------------------------------------------------------|
| App          | Flutter 3.47 · Dart 3.13 (single codebase, Android + iOS)         |
| State        | Riverpod 2.x                                                      |
| Backend      | Firebase Auth, Cloud Firestore, Firebase Storage, Cloud Messaging |
| Security     | Firestore Security Rules + server-side custom claims for admin    |
| Testing      | `flutter_test` widget & unit tests                                |

## Architecture

Clean feature-first layout with a repository layer between Firebase and the UI:

```
lib/
├── core/          # theme, constants
├── models/        # AppUser (roles), TutorProfile, ...
├── services/      # Firebase wrappers (AuthService, ...)
├── repositories/  # data access (TutorRepository, ...)
├── providers/     # Riverpod shared state
├── features/      # one folder per feature
│   ├── auth/      # login, register, role gate
│   ├── student/   # dashboards, search (in progress)
│   ├── tutor/     # profile setup wizard, dashboard
│   └── admin/     # admin dashboard
└── widgets/       # reusable UI (AppButton, ...)
```

Firestore design is documented in [`docs/DATABASE_DESIGN.md`](docs/DATABASE_DESIGN.md)
and the QA plan in [`docs/TEST_PLAN.md`](docs/TEST_PLAN.md).

## Getting started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.47+
- Android Studio (Android SDK) and/or Xcode (iOS, macOS only)
- A Firebase project (see below)

### Install & run

```bash
git clone https://github.com/AbdullahShahzadas/tutor-app-fyp.git
cd tutor-app-fyp
flutter pub get
flutter analyze
flutter test
flutter run
```

> **Windows users:** run the one-click installer first —
> `tool/setup-windows.ps1` (see [`WINDOWS_SETUP.md`](WINDOWS_SETUP.md)).

### Firebase setup (~10 minutes)

1. [console.firebase.google.com](https://console.firebase.google.com) → create
   project `tutor-app-fyp` (Analytics off).
2. **Build → Authentication** → enable **Email/Password**.
3. **Build → Firestore Database** → production mode, nearest region.
4. **Project Overview → Android app** → package `com.example.tutor_app_fyp` →
   download `google-services.json` → place in `android/app/`.
5. Deploy the security rules: `firebase deploy --only firestore:rules`
   (rules: [`firestore.rules`](firestore.rules)).

## Testing

```bash
flutter analyze   # static analysis — must be clean
flutter test      # unit + widget tests
```

Current status: **7/7 tests passing**, `flutter analyze` clean.
Full QA plan (39 cases): [`docs/TEST_PLAN.md`](docs/TEST_PLAN.md).

## Roadmap

- [x] **M1** — Project scaffold, theme, Riverpod, first widget test
- [x] **M2** — Firebase Auth, login/register, role gate (student/tutor/admin)
- [x] **M3** — Tutor profile builder (4-step wizard), Firestore security rules
- [ ] **M4** — Availability calendar + atomic booking (Cloud Function)
- [ ] **M5** — Tutor search & filtering for students
- [ ] **M6** — Booking management (approve/reject/complete), push notifications
- [ ] **M7** — Reviews & ratings
- [ ] **M8** — Admin moderation tools
- [ ] **M9** — Release builds (Play Store / App Store)

## Contributing

This is a university Final Year Project maintained by a single developer.
Bug reports and suggestions are welcome via
[Issues](https://github.com/AbdullahShahzadas/tutor-app-fyp/issues).

## License

MIT — see [LICENSE](LICENSE).

## Author

**abdullah** ([@AbdullahShahzadas](https://github.com/AbdullahShahzadas))
Final Year Project, 2026.
