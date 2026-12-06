
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/ticket_model.dart';

class TicketService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // CREATE TICKET
  Future<TicketModel> createTicket(
      String queueId,
      String customerId,
      ) async {
    final queueRef =
    _firestore.collection('queues').doc(queueId);

    final counterRef =
    _firestore.collection('queue_counters').doc(queueId);

    final reservationRef = _firestore
        .collection('active_tickets')
        .doc(queueId)
        .collection('customers')
        .doc(customerId);

    final ticketRef =
    _firestore.collection('tickets').doc();

    late int newToken;

    await _firestore.runTransaction((transaction) async {
      // READ DOCUMENTS FIRST
      final queueDoc =
      await transaction.get(queueRef);

      final counterDoc =
      await transaction.get(counterRef);

      final reservationDoc =
      await transaction.get(reservationRef);

      if (!queueDoc.exists) {
        throw Exception('Queue does not exist.');
      }

      if (!counterDoc.exists) {
        throw Exception('Queue counter does not exist.');
      }

      if (reservationDoc.exists) {
        throw Exception(
          'You already have an active ticket in this queue.',
        );
      }

      final queueData = queueDoc.data()!;

      if (queueData['isActive'] != true) {
        throw Exception('This queue is not active.');
      }

      // Generate next token
      final lastToken =
          (counterDoc.data()?['lastToken'] as int?) ?? 0;

      newToken = lastToken + 1;

      // UPDATE COUNTER
      transaction.update(counterRef, {
        'lastToken': newToken,
      });

      // UPDATE PUBLIC WAITING COUNT
      transaction.update(queueRef, {
        'waitingCount':
        FieldValue.increment(1),
      });

      // CREATE PRIVATE TICKET
      transaction.set(ticketRef, {
        'queueId': queueId,
        'customerId': customerId,
        'tokenNumber': newToken,
        'status': 'Waiting',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // CREATE ACTIVE RESERVATION
      transaction.set(reservationRef, {
        'queueId': queueId,
        'customerId': customerId,
        'ticketId': ticketRef.id,
        'tokenNumber': newToken,
        'status': 'Waiting',
      });
    });

    return TicketModel(
      ticketId: ticketRef.id,
      queueId: queueId,
      customerId: customerId,
      tokenNumber: newToken,
      status: 'Waiting',
    );
  }

  // GET CUSTOMER'S OWN TICKETS
  Stream<List<TicketModel>> getCustomerTickets(
      String customerId,
      ) {
    return _firestore
        .collection('tickets')
        .where('customerId', isEqualTo: customerId)
        .snapshots()
        .map((snapshot) {
      final tickets = snapshot.docs.map((doc) {
        return TicketModel.fromMap(
          doc.id,
          doc.data(),
        );
      }).toList();

      tickets.sort((a, b) {
        return (b.createdAt ?? DateTime(2000))
            .compareTo(a.createdAt ?? DateTime(2000));
      });

      return tickets;
    });
  }

  // GET TICKETS OF PROVIDER'S QUEUE
  Stream<List<TicketModel>> getQueueTickets(
      String queueId,
      ) {
    return _firestore
        .collection('tickets')
        .where('queueId', isEqualTo: queueId)
        .snapshots()
        .map((snapshot) {
      final tickets = snapshot.docs.map((doc) {
        return TicketModel.fromMap(
          doc.id,
          doc.data(),
        );
      }).toList();

      tickets.sort((a, b) {
        return a.tokenNumber.compareTo(b.tokenNumber);
      });

      return tickets;
    });
  }

  // CALL NEXT CUSTOMER
  Future<void> callNextCustomer(String queueId) async {
    final queueRef =
    _firestore.collection('queues').doc(queueId);

    final controlRef =
    _firestore.collection('queue_controls').doc(queueId);

    // Find waiting tickets
    final waitingSnapshot = await _firestore
        .collection('tickets')
        .where('queueId', isEqualTo: queueId)
        .where('status', isEqualTo: 'Waiting')
        .get();

    if (waitingSnapshot.docs.isEmpty) {
      throw Exception('No waiting customers.');
    }

    final tickets = waitingSnapshot.docs
        .map((doc) => TicketModel.fromMap(
      doc.id,
      doc.data(),
    ))
        .toList();

    tickets.sort((a, b) =>
        a.tokenNumber.compareTo(b.tokenNumber));

    final nextTicket = tickets.first;

    final ticketRef = _firestore
        .collection('tickets')
        .doc(nextTicket.ticketId);

    final reservationRef = _firestore
        .collection('active_tickets')
        .doc(queueId)
        .collection('customers')
        .doc(nextTicket.customerId);

    await _firestore.runTransaction((transaction) async {
      // READ FIRST
      final queueDoc =
      await transaction.get(queueRef);

      final controlDoc =
      await transaction.get(controlRef);

      final ticketDoc =
      await transaction.get(ticketRef);

      final reservationDoc =
      await transaction.get(reservationRef);

      if (!queueDoc.exists ||
          !controlDoc.exists ||
          !ticketDoc.exists) {
        throw Exception('Queue or ticket not found.');
      }

      final queueData = queueDoc.data()!;
      final controlData = controlDoc.data()!;
      final ticketData = ticketDoc.data()!;

      if (queueData['isActive'] != true) {
        throw Exception('Queue is inactive.');
      }

      if (controlData['currentServingTicketId'] != null) {
        throw Exception(
          'Please finish the current customer first.',
        );
      }

      if (ticketData['status'] != 'Waiting') {
        throw Exception('Ticket is no longer waiting.');
      }

      if (!reservationDoc.exists) {
        throw Exception('Active reservation not found.');
      }

      final currentWaiting =
          (queueData['waitingCount'] as int?) ?? 0;

      if (currentWaiting <= 0) {
        throw Exception('No waiting customers.');
      }

      // UPDATE PUBLIC QUEUE
      transaction.update(queueRef, {
        'currentToken': nextTicket.tokenNumber,
        'waitingCount': currentWaiting - 1,
      });

      // UPDATE PRIVATE CONTROL
      transaction.update(controlRef, {
        'currentServingTicketId': nextTicket.ticketId,
      });

      // UPDATE PRIVATE TICKET
      transaction.update(ticketRef, {
        'status': 'Serving',
      });

      // UPDATE RESERVATION
      transaction.update(reservationRef, {
        'status': 'Serving',
      });
    });
  }

  // MARK CURRENT CUSTOMER AS SERVED
  Future<void> markTicketServed(
      String queueId,
      String ticketId,
      ) async {
    await _finishTicket(
      queueId,
      ticketId,
      'Served',
    );
  }

  // SKIP CURRENT CUSTOMER
  Future<void> skipTicket(
      String queueId,
      String ticketId,
      ) async {
    await _finishTicket(
      queueId,
      ticketId,
      'Skipped',
    );
  }
// CUSTOMER CANCELS THEIR OWN WAITING TICKET

  // CUSTOMER CANCELS THEIR OWN WAITING TICKET
  Future<void> cancelTicket(
      String ticketId,
      String customerId,
      ) async {
    final ticketRef =
    _firestore.collection('tickets').doc(ticketId);

    await _firestore.runTransaction((transaction) async {
      // READ TICKET
      final ticketSnapshot = await transaction.get(ticketRef);

      if (!ticketSnapshot.exists) {
        throw Exception('Ticket not found.');
      }

      final ticketData = ticketSnapshot.data()!;

      // CHECK CUSTOMER OWNERSHIP
      if (ticketData['customerId'] != customerId) {
        throw Exception('You cannot cancel another customer ticket.');
      }

      // ONLY WAITING TICKETS CAN BE CANCELLED
      if (ticketData['status'] != 'Waiting') {
        throw Exception('Only waiting tickets can be cancelled.');
      }

      final queueId = ticketData['queueId'] as String;

      final queueRef =
      _firestore.collection('queues').doc(queueId);

      final reservationRef = _firestore
          .collection('active_tickets')
          .doc(queueId)
          .collection('customers')
          .doc(customerId);

      // READ QUEUE AND RESERVATION
      final queueSnapshot = await transaction.get(queueRef);
      final reservationSnapshot =
      await transaction.get(reservationRef);

      if (!queueSnapshot.exists) {
        throw Exception('Queue not found.');
      }

      if (!reservationSnapshot.exists) {
        throw Exception('Active reservation not found.');
      }

      final queueData = queueSnapshot.data()!;
      final reservationData = reservationSnapshot.data()!;

      // VERIFY RESERVATION
      if (reservationData['ticketId'] != ticketId ||
          reservationData['status'] != 'Waiting') {
        throw Exception('Reservation does not match this ticket.');
      }

      final waitingCount =
          (queueData['waitingCount'] as num?)?.toInt() ?? 0;

      if (waitingCount <= 0) {
        throw Exception('Waiting count is already zero.');
      }

      // UPDATE TICKET HISTORY
      transaction.update(ticketRef, {
        'status': 'Cancelled',
      });

      // DELETE ACTIVE RESERVATION
      transaction.delete(reservationRef);

      // DECREASE PUBLIC WAITING COUNT
      transaction.update(queueRef, {
        'waitingCount': waitingCount - 1,
        'lastCancelledTicketId': ticketId,
      });
    });
  }

  // COMMON FUNCTION FOR SERVED AND SKIPPED
  Future<void> _finishTicket(
      String queueId,
      String ticketId,
      String newStatus,
      ) async {
    final queueRef =
    _firestore.collection('queues').doc(queueId);

    final controlRef =
    _firestore.collection('queue_controls').doc(queueId);

    final ticketRef =
    _firestore.collection('tickets').doc(ticketId);

    await _firestore.runTransaction((transaction) async {
      // READ FIRST
      final queueDoc =
      await transaction.get(queueRef);

      final controlDoc =
      await transaction.get(controlRef);

      final ticketDoc =
      await transaction.get(ticketRef);

      if (!queueDoc.exists ||
          !controlDoc.exists ||
          !ticketDoc.exists) {
        throw Exception('Required document not found.');
      }

      final ticketData = ticketDoc.data()!;
      final controlData = controlDoc.data()!;

      if (ticketData['queueId'] != queueId) {
        throw Exception('Ticket belongs to another queue.');
      }

      if (ticketData['status'] != 'Serving') {
        throw Exception('This ticket is not being served.');
      }

      if (controlData['currentServingTicketId'] != ticketId) {
        throw Exception('This is not the current ticket.');
      }

      final customerId = ticketData['customerId'] as String;

      final reservationRef = _firestore
          .collection('active_tickets')
          .doc(queueId)
          .collection('customers')
          .doc(customerId);

      final reservationDoc =
      await transaction.get(reservationRef);

      if (!reservationDoc.exists) {
        throw Exception('Reservation not found.');
      }

      // UPDATE TICKET
      transaction.update(ticketRef, {
        'status': newStatus,
      });

      // CLEAR PRIVATE CONTROL
      transaction.update(controlRef, {
        'currentServingTicketId': null,
      });

      // DELETE ACTIVE RESERVATION
      transaction.delete(reservationRef);
    });
  }
}
