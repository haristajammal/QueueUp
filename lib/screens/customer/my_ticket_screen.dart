
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/ticket_model.dart';
import '../../models/queue_model.dart';
import '../../services/ticket_service.dart';
import '../../services/queue_service.dart';
import '../../theme/app_colors.dart';
import 'feedback_screen.dart';

class MyTicketScreen extends StatelessWidget {
  MyTicketScreen({super.key});

  final TicketService _ticketService = TicketService();
  final QueueService _queueService = QueueService();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please login first'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tickets'),
      ),

      body: StreamBuilder<List<TicketModel>>(
        stream: _ticketService.getCustomerTickets(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final tickets = snapshot.data ?? [];

          if (tickets.isEmpty) {
            return const Center(
              child: Text(
                'You have not generated any tickets yet.',
              ),
            );
          }

          if (tickets.isEmpty) {
            return const Center(
              child: Text(
                'You have not generated any tickets yet.',
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: tickets.length,
            itemBuilder: (context, index) {
              final ticket = tickets[index];

              return StreamBuilder<QueueModel?>(
                stream: _queueService.watchQueue(ticket.queueId),
                builder: (context, queueSnapshot) {
                  if (queueSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    );
                  }

                  if (queueSnapshot.hasError) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'Unable to load queue information.',
                        ),
                      ),
                    );
                  }

                  final queue = queueSnapshot.data;

                  if (queue == null) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Queue not found'),
                      ),
                    );
                  }

                  int peopleAhead = 0;

                  if (ticket.status == 'Waiting') {
                    final tokenGap =
                    (ticket.tokenNumber - queue.currentToken - 1)
                        .clamp(0, 999999);
                    // Cap by actual waitingCount so cancelled/skipped tokens don't inflate the estimate
                    peopleAhead = tokenGap < queue.waitingCount
                        ? tokenGap
                        : queue.waitingCount;
                  }

                  final int estimatedWait =
                      peopleAhead * queue.avgServiceMinutes;

                  return _buildTicketCard(
                    context,
                    ticket,
                    queue,
                    peopleAhead,
                    estimatedWait,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildTicketCard(
      BuildContext context,
      TicketModel ticket,
      QueueModel queue,
      int peopleAhead,
      int estimatedWait,
      ) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.surface,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              queue.queueName,
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              queue.serviceName,
              style: TextStyle(
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 20),

            // NOW SERVING
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    'NOW SERVING',
                    style: TextStyle(
                      color: colors.onPrimaryContainer,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    '${queue.currentToken}',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // YOUR TOKEN
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    'YOUR TOKEN',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    '${ticket.tokenNumber}',
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            _buildInfoRow(
              context,
              'Ticket Status',
              ticket.status,
            ),

            if (ticket.status == 'Waiting')
              ElevatedButton.icon(
                icon: const Icon(Icons.delete_outline),
                label: const Text('Cancel My Token'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.error,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Cancel Token?'),
                      content: const Text(
                        'Are you sure you want to cancel your token?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context, false);
                          },
                          child: const Text('No'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context, true);
                          },
                          child: const Text('Yes, Cancel'),
                        ),
                      ],
                    ),
                  );

                  if (confirm != true) return;

                  try {
                    await TicketService().cancelTicket(
                      ticket.ticketId,
                      FirebaseAuth.instance.currentUser!.uid,
                    );

                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Your token has been cancelled.'),
                      ),
                    );
                  } catch (e) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Could not cancel token: $e'),
                      ),
                    );
                  }
                },
              ),

            // RATE SERVICE BUTTON
            if (ticket.status == 'Served')
              Padding(
                padding: const EdgeInsets.only(top: 15),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FeedbackScreen(
                            ticket: ticket,
                            queue: queue,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.star),
                    label: const Text('Rate Service'),
                  ),
                ),
              ),

            const Divider(height: 24),

            _buildInfoRow(
              context,
              'Total Customers Waiting',
              '${queue.waitingCount}',
            ),

            const Divider(height: 24),

            _buildInfoRow(
              context,
              'People Ahead (Approx.)',
              '$peopleAhead',
            ),

            const Divider(height: 24),

            _buildInfoRow(
              context,
              'Estimated Waiting Time',
              '$estimatedWait minutes',
            ),

            const SizedBox(height: 15),

            if (ticket.status == 'Waiting')
              const Text(
                'Please wait for your token to be called.',
                textAlign: TextAlign.center,
              ),

            if (ticket.status == 'Serving')
              const Text(
                'It is your turn. Please proceed to the service counter.',
                textAlign: TextAlign.center,
              ),

            if (ticket.status == 'Served')
              const Text(
                'Your service has been completed. Thank you!',
                textAlign: TextAlign.center,
              ),

            if (ticket.status == 'Skipped')
              const Text(
                'Your ticket was skipped.',
                textAlign: TextAlign.center,
              ),

            if (!queue.isActive)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text(
                  'This queue is currently inactive.',
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }


  Widget _buildInfoRow(
      BuildContext context,
      String title,
      String value,
      ) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 14,
            ),
          ),
        ),

        const SizedBox(width: 10),

        Text(
          value,
          style: TextStyle(
            color: colors.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

}
