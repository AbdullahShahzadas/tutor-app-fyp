# Firestore Database Design

Beginner idea first: Firestore is a set of **collections** (like folders).
Each collection holds **documents** (like files). Documents have **fields**.
Documents link to each other through IDs.

Rule of thumb: **never trust dates or roles sent by the app** for anything
security-related. Use server timestamps and custom claims instead.

## Collections

### `users` — one document per account (document ID = Firebase Auth UID)

| Field | Type | Who writes it |
|---|---|---|
| email | string | sign-up |
| displayName | string | user (editable) |
| role | string: `student` \| `tutor` \| `admin` | sign-up (`student`/`tutor` only) |
| photoUrl | string, optional | user |
| createdAt | timestamp (server) | sign-up |

Admin role is granted later via **custom claims** (server-side), never by
editing this document from the app.

### `tutorProfiles` — one document per tutor (document ID = UID)

| Field | Type | Notes |
|---|---|---|
| userId | string | links to `users` |
| bio | string | |
| subjects | array of strings | e.g. `["Math", "Physics"]` |
| qualifications | array of maps | `{title, institution, year}` |
| experienceYears | number | |
| hourlyPrice | number | CAD |
| topics | array of strings | student picks lesson topic from these |
| verificationStatus | string: `pending` \| `approved` \| `rejected` | admin decides |
| createdAt / updatedAt | timestamps (server) | |

### `availability` — tutor's bookable time slots (auto document ID)

| Field | Type | Notes |
|---|---|---|
| tutorId | string | links to `tutorProfiles` |
| date | timestamp | the calendar day |
| startTime / endTime | strings `"16:00"` | kept simple for FYP |
| isBooked | boolean | set by booking transaction |

### `bookings` — the heart of the app (auto document ID)

| Field | Type | Notes |
|---|---|---|
| studentId / tutorId | strings | the two parties |
| availabilityId | string | the slot that was booked |
| dateTime | timestamp | when the lesson happens |
| topic | string | what the lesson covers |
| status | string | see state machine below |
| price | number | locked at booking time |
| studentNote / tutorNote | strings, optional | |
| createdAt / updatedAt | timestamps (server) | |

**Booking states:** `pending` → `accepted` | `rejected`
`pending` → `cancelled` (student only, before lesson time)
`accepted` → `cancelled` | `completed`
`completed`, `rejected`, `cancelled` are final.

**Safety rules (enforced server-side, Milestone 9):**
- Only the student in the booking can create/cancel it.
- Only the tutor in the booking can accept/reject it.
- Double-booking is prevented with a Firestore **transaction**:
  the slot's `isBooked` flips to true atomically with booking creation.
- Prices and roles can never be changed by the client.

### `notifications` — (auto document ID)

| Field | Type | Notes |
|---|---|---|
| userId | string | who receives it |
| title / body | strings | |
| type | string | e.g. `booking_requested`, `booking_accepted` |
| bookingId | string, optional | deep link target |
| read | boolean | |
| createdAt | timestamp (server) | |

### `reports` — (auto document ID)

| Field | Type | Notes |
|---|---|---|
| reporterId / reportedUserId | strings | |
| reason / details | strings | |
| status | string: `open` \| `reviewed` \| `resolved` | admin only |
| createdAt | timestamp (server) | |

## Indexes needed (create when queries are added)

- `bookings`: `tutorId` + `status` + `dateTime`
- `bookings`: `studentId` + `createdAt` (descending)
- `availability`: `tutorId` + `date` where `isBooked == false`
- `tutorProfiles`: `verificationStatus` + `hourlyPrice`

Defined in `firestore.indexes.json` (deploy with `firebase deploy --only firestore:indexes`).
Note: in the availability index, equality fields come first (`tutorId`,
`isBooked`), then the ordered field (`date`) — that is the order Firestore
requires.

## Security rules notes (firestore.rules)

Key decisions and why:

1. **Notifications are server-only.** `allow create: if false` on
   `notifications` means no app client can ever create one. Cloud Functions
   use the Admin SDK, which bypasses security rules entirely, so only our
   trusted code can send "booking accepted" alerts. This stops forged
   notifications.

2. **The booking state machine lives in the rules, not in buttons.**
   Updates use `diff().affectedKeys().hasOnly([...])` whitelists per role:
   the tutor may only move `pending → accepted | rejected` (changing just
   `status`, `tutorNote`, `updatedAt`); the student may only move
   `pending | accepted → cancelled`. `price`, `studentId`, `tutorId` can
   never change after creation — no client can rewrite what a lesson cost
   or who is in it.

3. **Timestamps are never trusted from the client.** `createdAt` (and
   `updatedAt` on writes) must equal `request.time`, which only matches
   when the app uses `FieldValue.serverTimestamp()`. Nobody can backdate
   a booking or report.

4. **Admin = custom claim, never a document field.**
   `request.auth.token.admin == true` is set server-side (Firebase console
   or a Cloud Function). Editing the `users` document cannot grant admin —
   the rules also lock the `role` field against owner edits.

5. **Tutors cannot approve themselves.** New `tutorProfiles` must be
   created with `verificationStatus == 'pending'`, and the owner-update
   rule requires that field to stay unchanged. Only admins flip it to
   `approved`, which is what makes the profile visible in search.

6. **Double-booking is a server transaction, not a client write.**
   Students cannot write `availability` at all, so they cannot flip
   `isBooked` themselves. A Cloud Function creates the booking and flips
   the slot atomically (Admin SDK), which is the only race-safe way.

7. **Queries must match the rules.** Example: listing free slots must
   filter `isBooked == false`, because the read rule only allows
   unbooked slots (or the tutor's own). Firestore checks the query
   against the rules — a query without that filter is rejected.
