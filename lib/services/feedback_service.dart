
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/feedback_model.dart';
import '../models/ticket_model.dart';

class FeedbackService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // Submit feedback for a served ticket.
  Future<void> submitFeedback({
    required TicketModel ticket,
    required String providerId,
    required int rating,
    required String comment,
  }) async {

    if (ticket.status != 'Served') {
      throw Exception(
        'Feedback can only be submitted after service is completed.',
      );
    }

    if (rating < 1 || rating > 5) {
      throw Exception('Please select a rating from 1 to 5.');
    }

    DocumentReference<Map<String, dynamic>> feedbackRef =
    _firestore
        .collection('feedback')
        .doc(ticket.ticketId);

    FeedbackModel feedback = FeedbackModel(
      ticketId: ticket.ticketId,
      queueId: ticket.queueId,
      customerId: ticket.customerId,
      providerId: providerId,
      rating: rating,
      comment: comment.trim(),
    );

    // Creating the document with the ticket ID
    // prevents a second review for the same ticket.
    await feedbackRef.set(feedback.toMap());
  }


  // Watch feedback for one ticket.
  Stream<FeedbackModel?> watchTicketFeedback(
      String ticketId,
      ) {
    return _firestore
        .collection('feedback')
        .doc(ticketId)
        .snapshots()
        .map((snapshot) {

      if (!snapshot.exists) {
        return null;
      }

      return FeedbackModel.fromMap(
        snapshot.id,
        snapshot.data()!,
      );
    });
  }


  // Get all feedback belonging to one provider.
  Stream<List<FeedbackModel>> getProviderFeedback(
      String providerId,
      ) {
    return _firestore
        .collection('feedback')
        .where('providerId', isEqualTo: providerId)
        .snapshots()
        .map((snapshot) {

      List<FeedbackModel> feedbackList =
      snapshot.docs.map((doc) {

        return FeedbackModel.fromMap(
          doc.id,
          doc.data(),
        );

      }).toList();

      // Sort newest feedback first.
      feedbackList.sort((a, b) {
        int aTime =
            a.createdAt?.millisecondsSinceEpoch ?? 0;

        int bTime =
            b.createdAt?.millisecondsSinceEpoch ?? 0;

        return bTime.compareTo(aTime);
      });

      return feedbackList;
    });
  }
}
