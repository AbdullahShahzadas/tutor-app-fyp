# Project Context — Tutor Finder FYP

_Last updated: 2026-12-17 by Abdullah Shahzad (via Muse)_

## What this is

**Tutor Finder** — an AI-assisted tutor discovery and booking mobile app.
Final Year Project, Riphah International University (Faisalabad),
BS Software Engineering. Supervisor: **Mr. Anjum Ali**.

Team:
- Abdullah Shahzad — CMS 28753 (repo owner)
- Hafiz Abdullah Muzaffar — CMS 29874
- Saim Abbas — CMS 29707

## Locked decisions

- **Android only** (decided 2026-12-17). No iOS.
- Stack: **Flutter + Dart**, backend **Firebase** (Auth, Firestore,
  Storage, Cloud Functions). Package name: `com.as3.tutorfinder`.
- Fees in **PKR**: per-hour, per-lecture, or negotiable.
- **Commission: 50% of the first payment** between a student–tutor pair,
  0% on later payments to the same tutor.
- AI assistant recommends only real, admin-approved tutors (never invents
  listings) and is clearly labeled AI. `@TutorID` codes route to a tutor.
- In-app audio calls never show personal phone numbers.
- Repo is public to view (2026-12-17); only the 3 team members can edit.

## Current status (2026-12-17)

The complete app is built from the SRS (FR-01 to FR-18) and pushed to
`main`: student search/filters, tutor profiles + verification badge,
booking lifecycle, payments + commission, AI assistant, direct messaging,
call signaling + UI, notifications, reviews, reporting, admin panel
(verification queue, reports, commission oversight).
`flutter analyze` clean, 20/20 tests pass.

## Pending / next steps

1. **Firebase project** — create it, add Android app
   (`com.as3.tutorfinder`), put `google-services.json` in `android/app/`,
   enable Auth (Email/Password) + Firestore + Storage, deploy
   `firestore.rules` + `storage.rules`. Steps in `WINDOWS_SETUP.md`.
   Without this, the app shows a setup screen instead of logging in.
2. **Admin account** — set Firebase custom claim `admin: true` server-side
   for the admin user (never from the app).
3. **Call audio transport** — invite/accept/decline/end UI + signaling are
   done; plug a WebRTC/Agora SDK key into the call screen for real audio.
4. Team members accept GitHub invites, clone the repo, run the app.

## Key docs in this repo

- `docs/SRS.md` — requirements (FR-01..FR-18, NFR-01..NFR-10)
- `docs/DATABASE_DESIGN.md`, `docs/TEST_PLAN.md`, `docs/FYP_DOCUMENTATION.md`
- `README.md` — features mapped to SRS + how to run
- `WINDOWS_SETUP.md` — beginner setup + Firebase steps
