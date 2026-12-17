import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_notification.dart';
import '../models/booking.dart';
import '../models/call_invite.dart';
import '../models/conversation.dart';
import '../models/payment_record.dart';
import '../models/report.dart';
import '../models/review.dart';
import '../models/student_profile.dart';
import '../models/tutor_profile.dart';
import '../repositories/booking_repository.dart';
import '../repositories/call_repository.dart';
import '../repositories/chat_repository.dart';
import '../repositories/notification_repository.dart';
import '../repositories/payment_repository.dart';
import '../repositories/report_repository.dart';
import '../repositories/review_repository.dart';
import '../repositories/student_repository.dart';
import '../services/assistant_service.dart';
import 'tutor_providers.dart';

// ---- repositories (one shared instance each) ----

final bookingRepositoryProvider =
    Provider<BookingRepository>((ref) => BookingRepository());
final chatRepositoryProvider =
    Provider<ChatRepository>((ref) => ChatRepository());
final paymentRepositoryProvider =
    Provider<PaymentRepository>((ref) => PaymentRepository());
final reviewRepositoryProvider =
    Provider<ReviewRepository>((ref) => ReviewRepository());
final reportRepositoryProvider =
    Provider<ReportRepository>((ref) => ReportRepository());
final notificationRepositoryProvider =
    Provider<NotificationRepository>((ref) => NotificationRepository());
final studentRepositoryProvider =
    Provider<StudentRepository>((ref) => StudentRepository());
final callRepositoryProvider =
    Provider<CallRepository>((ref) => CallRepository());

final assistantServiceProvider = Provider<AssistantService>(
  (ref) => AssistantService(ref.watch(tutorRepositoryProvider)),
);

// ---- live data streams ----

/// Approved tutors for search + assistant (FR-06).
final approvedTutorsProvider = StreamProvider<List<TutorProfile>>((ref) {
  return ref.watch(tutorRepositoryProvider).watchApprovedTutors();
});

/// Bookings for a student / tutor (FR-13).
final studentBookingsProvider =
    StreamProvider.family<List<Booking>, String>((ref, studentId) {
  return ref.watch(bookingRepositoryProvider).watchStudentBookings(studentId);
});
final tutorBookingsProvider =
    StreamProvider.family<List<Booking>, String>((ref, tutorId) {
  return ref.watch(bookingRepositoryProvider).watchTutorBookings(tutorId);
});

/// Conversations + messages (FR-11).
final conversationsProvider =
    StreamProvider.family<List<Conversation>, String>((ref, userId) {
  return ref.watch(chatRepositoryProvider).watchConversations(userId);
});
final messagesProvider =
    StreamProvider.family<List<ChatMessage>, String>((ref, conversationId) {
  return ref.watch(chatRepositoryProvider).watchMessages(conversationId);
});

/// Notifications (FR-16).
final notificationsProvider =
    StreamProvider.family<List<AppNotification>, String>((ref, userId) {
  return ref.watch(notificationRepositoryProvider).watchNotifications(userId);
});

/// Payments: tutor earnings / student payments / admin oversight.
final tutorPaymentsProvider =
    StreamProvider.family<List<PaymentRecord>, String>((ref, tutorId) {
  return ref.watch(paymentRepositoryProvider).watchTutorPayments(tutorId);
});
final allPaymentsProvider = StreamProvider<List<PaymentRecord>>((ref) {
  return ref.watch(paymentRepositoryProvider).watchAllPayments();
});

/// Reviews on a tutor profile (FR-17).
final tutorReviewsProvider =
    StreamProvider.family<List<Review>, String>((ref, tutorId) {
  return ref.watch(reviewRepositoryProvider).watchTutorReviews(tutorId);
});

/// Admin: verification queue + reports (FR-05, FR-18).
final pendingVerificationProvider =
    StreamProvider<List<TutorProfile>>((ref) {
  return ref.watch(tutorRepositoryProvider).watchPendingVerification();
});
final reportsProvider = StreamProvider<List<UserReport>>((ref) {
  return ref.watch(reportRepositoryProvider).watchReports();
});

/// Student learning profile (FR-02).
final studentProfileProvider =
    FutureProvider.family<StudentProfile?, String>((ref, uid) {
  return ref.watch(studentRepositoryProvider).getProfile(uid);
});

/// Incoming ringing calls for the signed-in user (FR-12).
final incomingCallsProvider =
    StreamProvider.family<List<CallInvite>, String>((ref, userId) {
  return ref.watch(callRepositoryProvider).watchIncomingCalls(userId);
});
final callStatusProvider =
    StreamProvider.family<CallInvite?, String>((ref, callId) {
  return ref.watch(callRepositoryProvider).watchCall(callId);
});
