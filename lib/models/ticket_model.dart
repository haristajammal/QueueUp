
import 'package:cloud_firestore/cloud_firestore.dart';

class TicketModel {
  final String ticketId;
  final String queueId;
  final String customerId;
  final int tokenNumber;
  final String status;
  final DateTime? createdAt;

  TicketModel({
    required this.ticketId,
    required this.queueId,
    required this.customerId,
    required this.tokenNumber,
    required this.status,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'queueId': queueId,
      'customerId': customerId,
      'tokenNumber': tokenNumber,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory TicketModel.fromMap(
      String id,
      Map<String, dynamic> map,
      ) {
    return TicketModel(
      ticketId: id,
      queueId: map['queueId'] ?? '',
      customerId: map['customerId'] ?? '',
      tokenNumber: map['tokenNumber'] ?? 0,
      status: map['status'] ?? 'Waiting',
      createdAt:
      (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
