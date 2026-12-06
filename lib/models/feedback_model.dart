
import 'package:cloud_firestore/cloud_firestore.dart';

class FeedbackModel {
  final String ticketId;
  final String queueId;
  final String customerId;
  final String providerId;
  final int rating;
  final String comment;
  final DateTime? createdAt;

  FeedbackModel({
    required this.ticketId,
    required this.queueId,
    required this.customerId,
    required this.providerId,
    required this.rating,
    required this.comment,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'ticketId': ticketId,
      'queueId': queueId,
      'customerId': customerId,
      'providerId': providerId,
      'rating': rating,
      'comment': comment,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory FeedbackModel.fromMap(
      String id,
      Map<String, dynamic> map,
      ) {
    return FeedbackModel(
      ticketId: map['ticketId'] ?? id,
      queueId: map['queueId'] ?? '',
      customerId: map['customerId'] ?? '',
      providerId: map['providerId'] ?? '',
      rating: map['rating'] ?? 0,
      comment: map['comment'] ?? '',
      createdAt:
      (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
