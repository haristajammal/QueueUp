import 'package:cloud_firestore/cloud_firestore.dart';

class QueueModel {
  final String queueId;
  final String providerId;
  final String queueName;
  final String serviceName;
  final bool isActive;
  final int currentToken;
  final int waitingCount;
  final int avgServiceMinutes;
  final int maxCapacity;
  final DateTime? createdAt;

  QueueModel({
    required this.queueId,
    required this.providerId,
    required this.queueName,
    required this.serviceName,
    required this.isActive,
    required this.currentToken,
    this.waitingCount = 0,
    this.avgServiceMinutes = 5,
    this.maxCapacity = 0,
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
      'avgServiceMinutes': avgServiceMinutes,
      'maxCapacity': maxCapacity,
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
      currentToken: (map['currentToken'] as num?)?.toInt() ?? 0,
      waitingCount: (map['waitingCount'] as num?)?.toInt() ?? 0,
      avgServiceMinutes: (map['avgServiceMinutes'] as num?)?.toInt() ?? 5,
      maxCapacity: (map['maxCapacity'] as num?)?.toInt() ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}