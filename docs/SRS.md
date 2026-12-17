# Tutor Finder — Software Requirements Specification (SRS)

> Text copy of `Tutor_Finder_SRS.docx` ("Initial Requirements & Application
> Workflow", initial working draft, v0.1 — 22 October 2026), kept in the repo
> so the whole team can read it without Word.
>
> **Update (17 Dec 2026):** the app is now **Android only**. Where this SRS
> says "iOS and Android", read "Android". Everything else stands.

---

TUTOR FINDER

Initial Requirements & Application Workflow

Final Year Project (FYP) — BS Software Engineering

Platform: iOS and Android mobile applicationStatus: Initial working draftPrepared from the requirements currently shared by the project owner

1. Document Purpose

This document captures the current vision, initial workflow, functional requirements, non-functional requirements, business rules, and open decisions for Tutor Finder. It is a living draft: new requirements can be added and existing ones refined as the FYP progresses. Unconfirmed design choices are explicitly marked as proposed or pending confirmation.

2. Project Overview

Tutor Finder is a proposed mobile marketplace that helps students and parents discover tutors, review tutor profiles and qualifications, discuss learning needs, and contact a suitable tutor. Tutors can register, describe their subject specializations, upload qualification evidence, and set their teaching fees. The planned application includes an AI assistant, direct tutor messaging, in-app audio calling without exposing personal phone numbers, and a commission model.

2.1 Project Objectives

Provide a single platform for student/parent and tutor registration.

Help students discover tutors by subject, specialization, location, availability, and budget.

Improve trust through tutor portfolios and qualification verification.

Support hourly, per-lecture, and negotiable fee arrangements.

Offer both AI-assisted tutor discovery and direct communication with a selected tutor.

Support in-app audio calls while protecting users’ personal phone numbers.

Define transparent booking, payment, and first-connection commission rules.

Prepare the project for applicable app-store policies and relevant software quality/security practices.

3. Stakeholders and User Roles

Role

Main responsibilities / capabilities

Student / Parent

Register and manage a profile; search and filter tutors; view tutor profiles and verification status; ask the AI assistant; message or call a tutor; discuss fees; book or confirm a learning arrangement; submit feedback.

Tutor / Teacher

Register; create a portfolio; list subjects and specializations; add experience, availability, and fees; upload degree/qualification documents; respond to messages; accept or decline learning requests; manage profile information.

Administrator

Review tutor accounts and qualification documents; approve, reject, or request resubmission; manage users, reports, complaints, and platform settings; review bookings, payments, and commission records.

AI Assistant

Answer supported platform/tutor-discovery questions; help narrow tutor searches; distinguish AI replies from messages sent by a real tutor; route a user to a selected tutor when requested.

4. Proposed End-to-End Workflow

1. Open application: User sees welcome screen and chooses Log in, Register as Student/Parent, or Register as Tutor.

2. Create account: User provides required details and completes the chosen authentication method.

3. Complete profile: Student enters learning needs; tutor adds subjects, specializations, experience, fee options, availability, and portfolio details.

4. Tutor verification: Tutor submits degree/qualification evidence. Admin reviews it and assigns a status such as Pending, Verified, Rejected, or Resubmission Required.

5. Search and discovery: Student searches by subject and can filter by relevant criteria such as location, level, fees, experience, and availability.

6. Review tutor profile: Student checks tutor biography, listed subjects, experience, fee structure, and verification status.

7. Ask or contact: Student uses the AI assistant for discovery questions or starts a direct conversation with a selected tutor.

8. Discuss learning and fees: Student and tutor clarify the learning requirements and agree on hourly, per-lecture, or negotiated pricing.

9. Booking and payment: If payment is handled in-app, the system records the booking, payment status, and applicable platform commission. The exact payment flow remains to be confirmed.

10. Learn and provide feedback: The student receives the agreed tutoring service and may submit a rating/review if this feature is enabled.

5. Functional Requirements

ID

Requirement

Description

FR-01

Registration and authentication

The system shall support separate registration and login flows for students/parents and tutors.

FR-02

Student profile

The system shall allow a student/parent to manage profile details and learning requirements.

FR-03

Tutor profile

The system shall allow a tutor to create and update a portfolio, teaching subjects, specializations, experience, availability, and fee details.

FR-04

Qualification upload

The system shall allow tutors to submit degree or qualification evidence for review.

FR-05

Verification workflow

The system shall allow authorized administrators to review submitted documents and record a verification status.

FR-06

Tutor search

The system shall allow students to search for tutors by subject and use agreed filters.

FR-07

Tutor profile viewing

The system shall display tutor details and a clear qualification-verification status.

FR-08

Fee options

The system shall support per-hour fees, per-lecture fees, and a negotiable fee option.

FR-09

AI tutor assistant

The system shall provide an AI assistant for supported tutor-discovery and platform questions.

FR-10

Tutor-specific routing

The proposed chat interface shall support a tutor identifier format such as @TutorID to help select or route to a specific tutor.

FR-11

Direct messaging

The system shall allow a student and selected tutor to exchange in-app messages, subject to access and safety rules.

FR-12

In-app audio calls

The system shall support audio calls without displaying personal phone numbers to the other party, subject to technical feasibility and permissions.

FR-13

Booking/learning arrangement

The system should record an agreed tutoring arrangement and its status; detailed booking rules require confirmation.

FR-14

Payment records

If in-app payments are used, the system shall record payment status, transaction reference, amount, and related booking.

FR-15

Commission

The system shall calculate the agreed platform commission on the qualifying first transaction/connection, once the exact rule is approved.

FR-16

Notifications

The system should notify users about relevant messages, booking changes, verification updates, and payment status.

FR-17

Reviews and reporting

The system may provide post-session reviews and a way to report suspicious or inappropriate behavior; scope to be confirmed.

FR-18

Administration

The system shall provide authorized administrative functions for user support, verification, reports, and commission oversight.

6. AI Assistant and Direct Tutor Communication

6.1 AI Assistant Mode

A student can ask general questions such as which tutors teach a subject or which listed tutors fit a stated budget. The assistant should use available, current tutor-listing data when making recommendations and should not invent tutor profiles, credentials, prices, or availability.

6.2 Tutor-Specific Mode

A proposed identifier syntax such as @T102 can help a student select a tutor. The interface must make it clear whether a reply comes from the AI assistant or from the real tutor. Typing an identifier alone should not imply that a real tutor has received a message; the app should confirm the selected recipient and message delivery status.

6.3 Calls and Privacy

The intended feature is an in-app audio call, similar to calling within a service app, without exposing personal phone numbers. Implementation will require a suitable calling service/SDK, call permissions, consent, secure signaling, and decisions about call history and abuse reporting. Video calling is not currently specified.

7. Proposed Fee and Commission Rules

Fee types requested so far:

Per-hour: tutor lists a rate for one hour.

Per-lecture: tutor lists a rate for one lecture/session.

Negotiable: student and tutor discuss and agree on a price.

Initial commission concept supplied by the project owner: the platform receives 50% of the qualifying first payment/connection when a student finds a tutor through the app; later payments to the same tutor are intended not to incur this commission. This is a proposed business rule, not yet a fully specified payment requirement.

Decision needed

Why it matters

What does “first time” mean?

First message, first accepted booking, first completed lesson, or first successful payment lead to different rules.

What amount is commission based on?

The full lesson price, first package, booking deposit, or another amount must be defined.

Who collects the payment?

In-app payment, cash/direct transfer, or an external payment provider affects commission tracking.

How is commission enforced?

If users pay outside the app, the platform may not be able to reliably detect or collect commission.

Refunds/cancellations

Rules are needed for refunds, failed payments, cancelled sessions, and disputes.

8. Non-Functional Requirements

ID

Area

Initial requirement

NFR-01

Security

Protect accounts and sensitive data with appropriate authentication, authorization, secure storage, and encrypted communication.

NFR-02

Privacy

Collect only necessary personal data; define access, retention, deletion, and consent rules for profiles, degrees, messages, and call records.

NFR-03

Usability

Provide a clear, accessible, human-friendly interface for students, parents, and tutors.

NFR-04

Performance

Set measurable targets for search response time, screen loading, and message delivery during later design.

NFR-05

Reliability

Handle network failures and payment/call errors gracefully and avoid duplicate transaction records.

NFR-06

Maintainability

Use a documented architecture, readable code, version control, and automated tests where feasible.

NFR-07

Scalability

Design services and data structures to support growth in users, tutors, subjects, and messages.

NFR-08

Compatibility

Support the agreed minimum iOS and Android versions, to be decided during technology selection.

NFR-09

Compliance

Review applicable Google Play and Apple App Store policies, privacy rules, and payment requirements before release.

NFR-10

Quality standards

Consider relevant standards such as ISO/IEC 25010 for product quality and ISO/IEC 27001 for information-security management; applicability and evidence must be confirmed.

9. Suggested Starting Screens

Screen

Purpose

Welcome / onboarding

Brief explanation of the service and role selection.

Login / registration

Separate Student/Parent and Tutor paths.

Student home

Search bar, subject categories, recent searches, and AI assistant entry point.

Tutor search results

Tutor cards with subject, fee type/range, location/online status if applicable, and verification label.

Tutor profile

Portfolio, subjects, experience, qualification status, fee options, availability, and contact actions.

Tutor dashboard

Profile completion, document verification, subject/fee management, requests, and messages.

AI / chat screen

Clearly separated AI and real-tutor conversation modes.

Audio call screen

Call status, mute/end controls, and permission/error states.

Booking/payment

Agreed service, fee, commission disclosure where applicable, payment status, cancellation/refund rules.

Admin dashboard

Tutor document review, user reports, and operational oversight.

10. Standards and App-Store Considerations

The project owner has requested Google Play policy compliance, iOS distribution, and ISO-aligned practices. These should be treated as design and release constraints, not as a claim that the application is already compliant or certified.

Google Play: review current policies relevant to user-generated content, user data, account deletion, permissions, child safety (if minors may use the app), and payments.

Apple App Store: review current App Review Guidelines, privacy disclosures, account management, user-generated content, and payment rules.

ISO/IEC 25010: use as a reference when defining measurable software quality characteristics.

ISO/IEC 27001: relevant if the organization establishes an information-security management system; implementing a feature does not itself provide certification.

Privacy and safeguarding: determine whether minors can register, whether parent/guardian consent is required, and how users can block/report others.

The exact applicable rules should be checked against the official, current platform documentation during implementation and before submission.

11. Open Questions / Decisions Pending

ID

Decision area

Question to resolve

OD-01

Teaching mode

Online lessons, in-person home tutoring, or both?

OD-02

Initial launch area

Pakistan-wide, one city first, or another market?

OD-03

User age

Can students under 18 create accounts, and what parental consent/safeguards will apply?

OD-04

Tutor verification

Will documents be manually checked by an admin, checked through an institution, or both?

OD-05

Payments

Will payments happen inside the app or outside it? Which payment provider/currency?

OD-06

Commission trigger

What exactly counts as the first qualifying transaction, and how is 50% calculated?

OD-07

Booking

Will users select session times and confirm bookings inside the app?

OD-08

Calling

Audio only, or audio and video? Will calls be recorded? (Recording is not currently requested.)

OD-09

Chatbot

Which languages should the AI support, and can it access tutor listings and availability?

OD-10

Technology stack

Framework, backend, database, hosting, chat, and calling provider are not decided yet.

OD-11

Tutor identity

Will tutor IDs be generated automatically, and how will @TutorID routing work?

OD-12

Ratings and moderation

Are reviews, blocking, reporting, and dispute resolution included in the first release?

12. Recommended FYP Work Plan

Phase

Main output

Phase 1 — Requirements

Confirm scope, stakeholders, functional/non-functional requirements, business rules, and use cases.

Phase 2 — Analysis and design

Create use-case diagrams, activity diagrams, wireframes, architecture diagram, and database ERD.

Phase 3 — Core development

Build authentication, student/tutor profiles, tutor portfolio, document verification, and search.

Phase 4 — Communication

Implement AI-assisted discovery, direct messaging, and private audio calls.

Phase 5 — Booking and payment

Implement agreed fee handling, bookings, payment status, and the approved commission rule.

Phase 6 — Quality assurance

Test functionality, security, usability, compatibility, and failure scenarios; prepare release compliance checklist.

Phase 7 — Documentation and demo

Prepare SRS, design documentation, test report, user guide, and final FYP demonstration.

13. Change Log

Version

Date

Change

0.1

22 October 2026

Initial draft based on the project owner's currently shared Tutor Finder requirements.

14. Current Scope Summary

Confirmed from the requirements shared so far: iOS and Android application; student/parent and tutor registration; tutor portfolios with degree evidence; subject specialization and tutor search; hourly, per-lecture, and negotiable pricing; AI assistant plus direct tutor messaging; intended private in-app audio calls; a proposed 50% commission on a qualifying first transaction/connection; and consideration of app-store policies and relevant ISO standards. Items identified as pending remain open for confirmation and should not be treated as finalized.