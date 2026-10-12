# Test Plan — Tutor App (FYP)

Plain-English guide to how this app gets tested. If you are new to testing,
read the strategy section first; the big table is the checklist we work
through as features are built.

## 1. Test strategy

We use four kinds of tests. Each one answers a different question.

**Unit tests** — "Does this small piece of logic work on its own?"
They test one function with no app running, no internet, no Firebase.
Example: turning the text `"tutor"` into the role `tutor`.
They are fast (milliseconds) and we write them first.

**Widget tests** — "Does this screen look right and react to taps?"
They build one screen in a fake phone window and check what it shows:
buttons, text fields, error messages. They do NOT call real Firebase —
tapping "Log in" in a test would need a real project, so we only check
that the screen renders correctly for now.

**Integration tests** — "Does the whole flow work end to end?"
They run the real app (on an emulator or test phone) against the
Firebase emulators: register → log in → book a lesson → tutor accepts.
These catch problems where two correct pieces don't fit together.

**Security-rules tests** — "Can a sneaky user break the rules?"
Firestore security rules are the bodyguards of our database. These tests
pretend to be different users (a student, another tutor, a non-admin) and
try forbidden actions: accepting someone else's booking, changing a price,
opening the admin panel. Every attempt must be rejected. If the app's
screens are the front door, these tests check the windows.

Why all four? Unit tests catch logic bugs cheaply, widget tests catch UI
bugs, integration tests catch wiring bugs, and rules tests catch security
holes. No single kind covers everything.

## 2. Test checklist

Status is `passed` only after the test actually ran green. Everything else
is `pending` until its feature is built.

| ID | Feature | Test case | Type | Status |
|---|---|---|---|---|
| T01 | Auth | `parseUserRole` maps "student", "tutor", "admin" correctly | unit | passed |
| T02 | Auth | `parseUserRole` defaults to student for unknown/missing values | unit | passed |
| T03 | Auth | `AppUser.fromMap` reads email, name and role from Firestore data | unit | passed |
| T04 | Auth | `AppUser.fromMap` with missing role defaults to student, never crashes | unit | passed |
| T05 | Auth | Login screen shows email field, password field, Log in button, sign-up link | widget | passed |
| T06 | Home | Home screen shows tagline and Get started button | widget | passed |
| T07 | Auth | Register screen rejects a badly formatted email | widget | pending |
| T08 | Auth | Register screen rejects a password shorter than 6 characters | widget | pending |
| T09 | Auth | Register screen rejects an empty name | widget | pending |
| T10 | Auth | Login with wrong password shows a friendly error message | widget | pending |
| T11 | Auth | New student sign-up creates a `users` document with role=student | integration | pending |
| T12 | Auth | New tutor sign-up creates a `users` document with role=tutor | integration | pending |
| T13 | Auth | Logout clears the session and returns to the login screen | integration | pending |
| T14 | Auth | Admin role cannot be self-assigned at sign-up | unit | pending |
| T15 | Routing | Signed-in student lands on the student dashboard | widget | pending |
| T16 | Routing | Signed-in tutor lands on the tutor dashboard | widget | pending |
| T17 | Routing | Signed-in admin lands on the admin panel | widget | pending |
| T18 | Routing | Non-admin user can never reach the admin panel | integration | pending |
| T19 | Booking | `pending` → `accepted` is allowed | unit | pending |
| T20 | Booking | `pending` → `rejected` is allowed | unit | pending |
| T21 | Booking | `accepted` → `completed` is allowed | unit | pending |
| T22 | Booking | `pending` → `cancelled` is allowed (student, before lesson time) | unit | pending |
| T23 | Booking | `accepted` → `cancelled` is allowed | unit | pending |
| T24 | Booking | Invalid transitions are rejected (e.g. `completed` → `accepted`, `rejected` → `accepted`, `pending` → `completed`) | unit | pending |
| T25 | Booking | Rules: only the booking's tutor can accept or reject it | rules | pending |
| T26 | Booking | Rules: only the booking's student can create or cancel it | rules | pending |
| T27 | Booking | Two simultaneous requests for one slot → only one booking is created | integration | pending |
| T28 | Booking | Rules: a slot with `isBooked=true` cannot be booked again | rules | pending |
| T29 | Security | A student cannot accept their own booking | rules | pending |
| T30 | Security | A tutor cannot change a booking belonging to another tutor | rules | pending |
| T31 | Security | A non-admin cannot read reports, suspend users, or verify tutors | rules | pending |
| T32 | Security | A client cannot change `price` or `role` fields | rules | pending |
| T33 | Validation | Bad email format is rejected at registration | widget | pending |
| T34 | Validation | Short password is rejected at registration | widget | pending |
| T35 | Validation | Negative hourly price is rejected in tutor profile | widget | pending |
| T36 | Validation | Empty lesson topic is rejected at booking | widget | pending |
| T37 | Network | Login with no internet shows a friendly error, not a crash | integration | pending |
| T38 | Network | Failed booking request shows an error and can be retried | integration | pending |
| T39 | Network | Loading spinner appears during sign-in | widget | pending |

Notes for the implementer:
- T19–T24 assume a small pure function like `canTransition(from, to)`
  in the booking model (to be added with the booking feature). Pure means
  no Firebase inside — that's what makes it unit-testable.
- T25–T32, T28 run against `firestore.rules` (Milestone 9), not the app.
- T27 needs the Firebase emulators so two "users" can race safely.

## 3. Current status

**Passed (verified green on 2026-10-12):** T01, T02, T03, T04, T05, T06 —
6 tests across `test/parse_user_role_test.dart` (4 unit tests),
`test/login_screen_test.dart` (1 widget test), and
`test/home_screen_test.dart` (1 widget test).

**Pending:** T07–T39 (33 test cases). They are written into this plan now
and will be implemented alongside their features: validation tests with
the auth/profile screens, booking tests with the booking feature, and
rules tests with the security-rules milestone.

**Known limitations (honest list):**
- Tapping "Log in" is not widget-tested yet — it needs a configured
  Firebase project (waiting on `google-services.json`).
- No integration or rules tests exist yet — they need the Firebase
  emulators, which get set up in a later milestone.
- The app has never run on a real phone or emulator in this environment.

## 4. How to run

Run from the project folder (`~/workspace/tutor_app_fyp`):

```bash
flutter test            # run all unit + widget tests
flutter test --coverage # same, plus a coverage report in coverage/lcov.info
flutter analyze         # static analysis — must report "No issues found"
```

Security-rules tests come later (Milestone 9). The plan:
1. Install the Firebase CLI and Java (the Firestore emulator needs Java).
2. Start the emulators: `firebase emulators:start --only firestore`.
3. Run the rules test suite (Node + `@firebase/rules-unit-testing`)
   against `firestore.rules`. Each test signs in as a different fake
   user and tries an allowed or forbidden action.

Golden rule for this project: a feature is **done** only when its tests
are written and green — not when it merely compiles.
