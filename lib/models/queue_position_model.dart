
class QueuePositionModel {
  final String ticketId;
  final int tokenNumber;
  final String status;

  QueuePositionModel({
    required this.ticketId,
    required this.tokenNumber,
    required this.status,
  });

  factory QueuePositionModel.fromMap(
      String id,
      Map<String, dynamic> map,
      ) {
    return QueuePositionModel(
      ticketId: id,
      tokenNumber: map['tokenNumber'] ?? 0,
      status: map['status'] ?? 'Waiting',
    );
  }
}
