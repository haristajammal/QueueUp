
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/queue_model.dart';

class QueueService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // CREATE QUEUE, COUNTER AND CONTROL DOCUMENTS
  Future<String> createQueue(QueueModel queue) async {
    final batch = _firestore.batch();

    // Generate one queue ID
    final queueRef = _firestore.collection('queues').doc();

    // Use the SAME ID for all three documents
    final counterRef = _firestore
        .collection('queue_counters')
        .doc(queueRef.id);

    final controlRef = _firestore
        .collection('queue_controls')
        .doc(queueRef.id);

    // Create public queue
    batch.set(queueRef, queue.toMap());

    // Create token counter
    batch.set(counterRef, {
      'lastToken': 0,
    });

    // Create private queue control
    batch.set(controlRef, {
      'providerId': queue.providerId,
      'currentServingTicketId': null,
    });

    await batch.commit();

    return queueRef.id;
  }

  // GET ACTIVE QUEUES
  Stream<List<QueueModel>> getActiveQueues() {
    return _firestore
        .collection('queues')
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return QueueModel.fromMap(
          doc.id,
          doc.data(),
        );
      }).toList();
    });
  }

  // GET PROVIDER QUEUES
  Stream<List<QueueModel>> getProviderQueues(
      String providerId) {
    return _firestore
        .collection('queues')
        .where('providerId', isEqualTo: providerId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return QueueModel.fromMap(
          doc.id,
          doc.data(),
        );
      }).toList();
    });
  }

  // GET ONE QUEUE
  Future<QueueModel?> getQueue(String queueId) async {
    final doc = await _firestore
        .collection('queues')
        .doc(queueId)
        .get();

    if (doc.exists && doc.data() != null) {
      return QueueModel.fromMap(
        doc.id,
        doc.data()!,
      );
    }

    return null;
  }

  // WATCH PUBLIC QUEUE INFORMATION
  Stream<QueueModel?> watchQueue(String queueId) {
    return _firestore
        .collection('queues')
        .doc(queueId)
        .snapshots()
        .map((doc) {
      if (doc.exists && doc.data() != null) {
        return QueueModel.fromMap(
          doc.id,
          doc.data()!,
        );
      }

      return null;
    });
  }
// DELETE ALL DOCUMENTS IN BATCHES

  Future<void> _deleteDocuments(
      List<DocumentReference<Map<String, dynamic>>> references,
      ) async {
    const int batchLimit = 450;

    for (int i = 0; i < references.length; i += batchLimit) {
      final batch = _firestore.batch();

      final end = (i + batchLimit < references.length)
          ? i + batchLimit
          : references.length;

      for (int j = i; j < end; j++) {
        batch.delete(references[j]);
      }

      await batch.commit();
    }
  }


// RESET QUEUE

  Future<void> resetQueue(String queueId) async {
    final queueRef =
    _firestore.collection('queues').doc(queueId);

    final counterRef =
    _firestore.collection('queue_counters').doc(queueId);

    final controlRef =
    _firestore.collection('queue_controls').doc(queueId);

    // CHECK QUEUE
    final queueSnapshot = await queueRef.get();

    if (!queueSnapshot.exists) {
      throw Exception('Queue not found.');
    }

    final wasActive = queueSnapshot.data()?['isActive'] == true;

    // TEMPORARILY DEACTIVATE QUEUE
    await queueRef.update({
      'isActive': false,
    });

    // GET ALL TICKETS
    final ticketsSnapshot = await _firestore
        .collection('tickets')
        .where('queueId', isEqualTo: queueId)
        .get();

    // GET ACTIVE RESERVATIONS
    final reservationsSnapshot = await _firestore
        .collection('active_tickets')
        .doc(queueId)
        .collection('customers')
        .get();

    // DELETE TICKET HISTORY
    await _deleteDocuments(
      ticketsSnapshot.docs.map((doc) => doc.reference).toList(),
    );

    // DELETE ACTIVE RESERVATIONS
    await _deleteDocuments(
      reservationsSnapshot.docs.map((doc) => doc.reference).toList(),
    );

    // RESET QUEUE INFORMATION
    final batch = _firestore.batch();

    batch.update(queueRef, {
      'currentToken': 0,
      'waitingCount': 0,
      'isActive': wasActive,
    });

    batch.set(counterRef, {
      'lastToken': 0,
    });

    batch.update(controlRef, {
      'currentServingTicketId': null,
    });

    await batch.commit();
  }


// DELETE QUEUE PERMANENTLY

  Future<void> deleteQueue(String queueId) async {
    final queueRef =
    _firestore.collection('queues').doc(queueId);

    final counterRef =
    _firestore.collection('queue_counters').doc(queueId);

    final controlRef =
    _firestore.collection('queue_controls').doc(queueId);

    // CHECK QUEUE
    final queueSnapshot = await queueRef.get();

    if (!queueSnapshot.exists) {
      throw Exception('Queue not found.');
    }

    // DEACTIVATE QUEUE FIRST
    await queueRef.update({
      'isActive': false,
    });

    // GET ALL TICKETS
    final ticketsSnapshot = await _firestore
        .collection('tickets')
        .where('queueId', isEqualTo: queueId)
        .get();

    // GET ACTIVE RESERVATIONS
    final reservationsSnapshot = await _firestore
        .collection('active_tickets')
        .doc(queueId)
        .collection('customers')
        .get();

    // DELETE TICKETS
    await _deleteDocuments(
      ticketsSnapshot.docs.map((doc) => doc.reference).toList(),
    );

    // DELETE RESERVATIONS
    await _deleteDocuments(
      reservationsSnapshot.docs.map((doc) => doc.reference).toList(),
    );

    // DELETE QUEUE, COUNTER AND CONTROL
    final batch = _firestore.batch();

    batch.delete(counterRef);
    batch.delete(controlRef);
    batch.delete(queueRef);

    await batch.commit();
  }

  // WATCH LAST TOKEN FROM PRIVATE COUNTER
  Stream<int> watchLastToken(String queueId) {
    return _firestore
        .collection('queue_counters')
        .doc(queueId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return 0;

      return (doc.data()?['lastToken'] as int?) ?? 0;
    });
  }

  // UPDATE QUEUE INFORMATION
  Future<void> updateQueue(
      String queueId,
      Map<String, dynamic> data,
      ) async {
    await _firestore
        .collection('queues')
        .doc(queueId)
        .update(data);
  }
}
