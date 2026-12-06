
import 'package:cloud_firestore/cloud_firestore.dart';

class QueueModel {
  final String queueId;
  final String providerId;
  final String queueName;
  final String serviceName;
  final bool isActive;
  final int currentToken;
  final int waitingCount;
  final DateTime? createdAt;

  QueueModel({
    required this.queueId,
    required this.providerId,
    required this.queueName,
    required this.serviceName,
    required this.isActive,
    required this.currentToken,
    this.waitingCount = 0,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'providerId': providerId,
      'queueName': queueName,
      'serviceName': serviceName,
      'isActive': isActive,
      'currentToken': currentToken,
      'waitingCount': waitingCount,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory QueueModel.fromMap(
      String id,
      Map<String, dynamic> map,
      ) {
    return QueueModel(
      queueId: id,
      providerId: map['providerId'] ?? '',
      queueName: map['queueName'] ?? '',
      serviceName: map['serviceName'] ?? '',
      isActive: map['isActive'] ?? false,
      currentToken: map['currentToken'] ?? 0,
      waitingCount: map['waitingCount'] ?? 0,
      createdAt:
      (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
