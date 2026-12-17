# Tutor Finder — AI-Assisted Tutor Discovery & Booking (Android)

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore%20%7C%20Storage-DD2C00?logo=firebase)
![Platform](https://img.shields.io/badge/Platform-Android-34A853)
![License](https://img.shields.io/badge/License-MIT-green)

**Final Year Project** — Riphah International University, BS Software Engineering.
Supervisor: Mr. Anjum Ali. Team: Hafiz Abdullah Muzaffar (29874),
Abdullah Shahzad (28753), Saim Abbas (29707).

Tutor Finder is an **Android-only** mobile marketplace (decision: 17 Dec 2026)
where students/parents discover verified tutors, discuss learning needs,
message or call tutors in-app without exposing phone numbers, book lessons,
and record payments. Tutors build portfolios with subjects, specializations,
experience, availability, and fee options, and upload qualification evidence
for admin verification. An AI assistant helps students find tutors from real
listings and routes them to a specific tutor via `@TutorID` codes.

Built with **Flutter + Dart**, backed by **Firebase** (Authentication,
Cloud Firestore, Storage, Cloud Functions).

## Features (mapped to the SRS)

| SRS | Feature | Status |
|-----|---------|--------|
| FR-01 | Separate student/parent and tutor registration & login | ✅ |
| FR-02 | Student learning profile (level, subjects, city, budget, goals) | ✅ |
| FR-03 | Tutor portfolio: subjects, specializations, experience, availability, fees | ✅ |
| FR-04 | Qualification evidence upload (Firebase Storage) | ✅ |
| FR-05 | Admin verification workflow (approve / reject / resubmission) | ✅ |
| FR-06 | Tutor search + filters (subject, city, mode, max fee) | ✅ |
| FR-07 | Tutor profile with clear verification badge | ✅ |
| FR-08 | Per-hour, per-lecture, and negotiable fees (PKR) | ✅ |
| FR-09 | AI assistant over real approved listings (never invents tutors) | ✅ |
| FR-10 | `@TutorID` routing in the assistant | ✅ |
| FR-11 | Direct in-app messaging | ✅ |
| FR-12 | In-app audio calls, numbers stay private (signaling + UI; media SDK plugs in) | ✅* |
| FR-13 | Booking requests with status lifecycle | ✅ |
| FR-14 | Payment records | ✅ |
| FR-15 | 50% commission on first student–tutor payment, 0% after | ✅ |
| FR-16 | In-app notifications (Cloud Functions create them) | ✅ |
| FR-17 | Post-session reviews + user reporting | ✅ |
| FR-18 | Admin panel: verification, reports, commission oversight | ✅ |

\* Call invite/accept/decline/end, mute, and timer are complete; the audio
transport needs a WebRTC/Agora SDK key plugged into the call screen.

## Tech stack

| Layer | Technology |
|-------|------------|
| App | Flutter 3.x · Dart 3.x (Android only, minSdk 26) |
| State | Riverpod 2.x |
| Backend | Firebase Auth, Cloud Firestore, Storage, Cloud Functions |
| Security | Firestore + Storage rules enforce roles, booking state machine, and privacy server-side |

## Project structure

```
lib/
  core/          theme + constants (subjects, cities, commission rate)
  models/        AppUser, TutorProfile, Booking, Conversation, PaymentRecord, ...
  repositories/  Firestore/Storage access per feature
  services/      AuthService, AssistantService (AI discovery)
  providers/     Riverpod providers
  features/      auth, student, tutor, admin, search, booking, chat,
                 assistant, call, notifications
  widgets/       shared UI (TutorCard, VerificationBadge, ...)
android/         Android app (applicationId com.as3.tutorfinder)
functions/       Cloud Functions: notifications + rating updates
docs/            SRS, database design, test plan, FYP documentation
firestore.rules  server-side security rules
storage.rules    qualification-evidence rules
```

## Run it (Android)

1. Install Flutter + Android Studio — see [WINDOWS_SETUP.md](WINDOWS_SETUP.md).
2. Create a Firebase project, add an Android app with package name
   **`com.as3.tutorfinder`**, and put `google-services.json` in `android/app/`.
3. In Firebase Console enable **Authentication (Email/Password)**,
   **Cloud Firestore**, and **Storage**.
4. Deploy the rules: `firebase deploy --only firestore:rules,storage`
   (or paste `firestore.rules` / `storage.rules` in the console).
5. `flutter pub get` then `flutter run` on an Android emulator/device.

Without `google-services.json` the app shows a setup screen instead of
crashing. Admin role is granted server-side via a Firebase custom claim
(`admin: true`) — never from the app.

## Tests

```
flutter analyze   # no issues
flutter test      # 20 tests: commission rule, assistant parsing,
                  # search filters, fee labels, screens
```

## Docs

- [docs/SRS.md](docs/SRS.md) — Software Requirements Specification (text copy)
- [docs/DATABASE_DESIGN.md](docs/DATABASE_DESIGN.md)
- [docs/TEST_PLAN.md](docs/TEST_PLAN.md)
- [docs/FYP_DOCUMENTATION.md](docs/FYP_DOCUMENTATION.md)
