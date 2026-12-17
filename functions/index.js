/**
 * Cloud Functions for Tutor Finder.
 *
 * Why these exist: firestore.rules forbids clients from creating
 * notifications (so nobody can fake a "booking accepted" alert).
 * Only these server-side functions create them (SRS FR-16).
 *
 * Deploy:  cd functions && npm install && firebase deploy --only functions
 * (Needs the Blaze plan for outbound triggers in production; the app
 * itself works without them, notifications just stay empty.)
 */
const { onDocumentCreated, onDocumentUpdated } =
  require("firebase-functions/v2/firestore");
const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();

async function notify(userId, type, title, body) {
  if (!userId) return;
  await db.collection("notifications").add({
    userId,
    type,
    title,
    body,
    read: false,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });
}

// New booking request -> notify the tutor.
exports.onBookingCreated = onDocumentCreated(
  "bookings/{bookingId}",
  async (event) => {
    const booking = event.data.data();
    await notify(
      booking.tutorId,
      "booking",
      "New booking request",
      `${booking.studentName || "A student"} wants ${booking.subject}: ${booking.topic}`
    );
  }
);

// Booking status change -> notify the other party.
exports.onBookingUpdated = onDocumentUpdated(
  "bookings/{bookingId}",
  async (event) => {
    const before = event.data.before.data();
    const after = event.data.after.data();
    if (before.status === after.status) return;
    const messages = {
      accepted: "Your booking was accepted.",
      rejected: "Your booking request was declined.",
      cancelled: "A booking was cancelled.",
      completed: "Lesson marked completed. You can review your tutor.",
    };
    const body = messages[after.status];
    if (!body) return;
    const recipient =
      after.status === "cancelled" ? after.tutorId : after.studentId;
    await notify(recipient, "booking", "Booking update", body);
  }
);

// New message -> notify the other participant.
exports.onMessageCreated = onDocumentCreated(
  "conversations/{conversationId}/messages/{messageId}",
  async (event) => {
    const message = event.data.data();
    const conversationSnap = await db
      .collection("conversations")
      .doc(event.params.conversationId)
      .get();
    const conversation = conversationSnap.data();
    if (!conversation) return;
    const recipient = (conversation.participants || []).find(
      (uid) => uid !== message.senderId
    );
    await notify(
      recipient,
      "message",
      "New message",
      (message.text || "").slice(0, 120)
    );
  }
);

// Verification decision -> notify the tutor.
exports.onVerificationChanged = onDocumentUpdated(
  "tutorProfiles/{tutorId}",
  async (event) => {
    const before = event.data.before.data();
    const after = event.data.after.data();
    if (before.verificationStatus === after.verificationStatus) return;
    const messages = {
      approved: "Your documents were approved. You now show a Verified badge.",
      rejected: "Your verification was rejected. Please contact support.",
      resubmission: "Please re-upload clearer qualification documents.",
    };
    const body = messages[after.verificationStatus];
    if (!body) return;
    await notify(event.params.tutorId, "verification", "Verification update", body);
  }
);

// Payment recorded -> notify the tutor with the net amount.
exports.onPaymentCreated = onDocumentCreated(
  "payments/{paymentId}",
  async (event) => {
    const payment = event.data.data();
    const net = payment.amount - (payment.commissionAmount || 0);
    await notify(
      payment.tutorId,
      "payment",
      "Payment recorded",
      `Rs ${Math.round(net)} for a completed booking` +
        (payment.isFirstPayment
          ? " (after first-payment commission)."
          : ".")
    );
  }
);

// New review -> refresh the tutor's average rating on their profile.
exports.onReviewCreated = onDocumentCreated(
  "reviews/{bookingId}",
  async (event) => {
    const review = event.data.data();
    const reviewsSnap = await db
      .collection("reviews")
      .where("tutorId", "==", review.tutorId)
      .get();
    const ratings = reviewsSnap.docs.map((doc) => doc.data().rating || 0);
    if (ratings.length === 0) return;
    const average = ratings.reduce((a, b) => a + b, 0) / ratings.length;
    await db.collection("tutorProfiles").doc(review.tutorId).update({
      ratingAverage: average,
      ratingCount: ratings.length,
    });
  }
);
