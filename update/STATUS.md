# App Status — Side Note for the Team

_Last updated: 2026-12-17 by Abdullah Shahzad (via Muse)_

**The app is made. Continue from here — do not restart.**

## Kitna ban gaya hai (how much is done)

Complete Android app from the SRS, FR-01 to FR-18, pushed to `main`.
58 Dart files, `flutter analyze` clean, 20/20 tests pass.

Done:
- Separate student / tutor registration + login (FR-01)
- Student learning profile (FR-02), tutor portfolio with subjects,
  experience, availability, fees in PKR (FR-03, FR-08)
- Qualification evidence upload (FR-04) + admin verification workflow
  with pending/approved/rejected/resubmission status (FR-05)
- Tutor search by subject + filters: city, mode, fee, rating (FR-06)
- Tutor profile page with verification badge, fees, reviews (FR-07)
- AI assistant: recommends only real approved tutors, budget/city/subject
  understanding, clearly labeled AI (FR-09), @TutorID routing (FR-10)
- Direct messaging (FR-11), in-app audio call screens + signaling,
  phone numbers never shown (FR-12 UI/signaling)
- Booking with topic, date/time, negotiable-fee offer, status lifecycle
  pending → accepted → completed (FR-13)
- Payment records (FR-14) + 50% commission on first payment only,
  0% after (FR-15), tutor earnings screen (gross/commission/net)
- Notifications via Cloud Functions (FR-16), reviews + reporting (FR-17)
- Admin panel: verification queue, reports triage, commission oversight
  (FR-18)
- Firestore + Storage security rules, indexes, Cloud Functions code

## Kya nahi hai (what is NOT done yet)

1. **Firebase project not created yet** — until `google-services.json`
   is added and Auth/Firestore/Storage are enabled, the app shows a
   "Firebase setup needed" screen instead of logging in.
   Steps: `WINDOWS_SETUP.md`. This is the #1 next task.
2. **Admin account** — needs Firebase custom claim `admin: true`
   (server-side only).
3. **Call audio** — ringing/accept/decline/mute/timer UI and signaling
   are done; real voice needs a WebRTC/Agora SDK key plugged in.
4. **Real-phone testing** — full flow not yet tested on a physical
   Android phone with live Firebase.
5. FYP report/presentation screenshots from the final app — pending.

## Frontend view (screens)

Material design, indigo theme, English UI, prices in PKR.

**Student:** Login/Register → Home hub (search bar, subject chips, AI
Assistant / My Bookings / Messages / Notifications cards, incoming-call
banner) → Tutor Search with filters → Tutor Profile (verified badge,
fee, qualifications, reviews, Book / Message / Call / Report buttons) →
Booking form (topic, date/time picker, fee offer, commission note) →
My Bookings (cancel, record payment, star review) → Chat list + Chat →
AI Assistant chat with tutor cards → Notifications → Learning Profile.

**Tutor:** Login/Register → Tutor hub (verification status card, your
@TutorID code, fee) → Profile setup wizard (subjects, city, teaching
mode, fee type/amount, availability, evidence photo upload) → Bookings
(accept / reject / complete) → Earnings (gross, commission, net) →
Chat, Calls.

**Admin:** 3 tabs — Verification queue (approve / resubmission /
reject), Reports, Commission oversight.

**Call screens:** outgoing ringing → connected with timer + mute,
incoming accept/decline. Screen shows "phone number stays private".

## Continue kaise karna hai

Read `CONTEXT.md` + `TASKS.md`, pick your task, work on your branch,
open a Pull Request, and log your update in your own file in this folder.
