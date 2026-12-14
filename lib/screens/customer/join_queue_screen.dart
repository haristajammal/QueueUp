import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/queue_model.dart';
import '../../services/ticket_service.dart';

class JoinQueueScreen extends StatefulWidget {
  final QueueModel queue;

  const JoinQueueScreen({super.key, required this.queue});

  @override
  State<JoinQueueScreen> createState() => _JoinQueueScreenState();
}

class _JoinQueueScreenState extends State<JoinQueueScreen> {
  final TicketService _ticketService = TicketService();

  bool isLoading = false;

  Future<void> joinQueue() async {
    // Get currently logged-in customer
    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first')),
      );
      return;
    }

    // Start loading
    setState(() {
      isLoading = true;
    });

    try {
      // Create ticket in Firebase
      final ticket = await _ticketService.createTicket(
        widget.queue.queueId,
        user.uid,
      );

      if (!mounted) return;

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Successfully joined! Your token is ${ticket.tokenNumber}',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to join queue: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: const Text('Join Queue'),
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Queue Details',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Review the service information before joining.',
              style: TextStyle(
                fontSize: 14,
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 25),

            // Service information card
            Card(
              color: colors.surfaceContainer,
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.home_work_outlined,
                          size: 35,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            widget.queue.queueName,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Divider(color: colors.outlineVariant),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Service',
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                        Text(
                          widget.queue.serviceName,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: colors.onSurface,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Currently Serving',
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                        Text(
                          '${widget.queue.currentToken}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: colors.onSurface,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Estimated Waiting Time',
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                        Text(
                          widget.queue.waitingCount == 0
                              ? 'No wait'
                              : '${widget.queue.waitingCount * widget.queue.avgServiceMinutes} minutes',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: colors.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 25),

            // Joining information
            Text(
              'Before You Join',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              color: colors.surfaceContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.confirmation_number_outlined,
                        color: colors.primary,
                      ),
                      title: Text(
                        'Get your unique token',
                        style: TextStyle(color: colors.onSurface),
                      ),
                      subtitle: Text(
                        'Your token will be generated after joining.',
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.people_outline,
                        color: colors.primary,
                      ),
                      title: Text(
                        'Track your position',
                        style: TextStyle(color: colors.onSurface),
                      ),
                      subtitle: Text(
                        'Check how many people are ahead of you.',
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.access_time,
                        color: colors.primary,
                      ),
                      title: Text(
                        'Save your time',
                        style: TextStyle(color: colors.onSurface),
                      ),
                      subtitle: Text(
                        'Avoid waiting in a physical line.',
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Join button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: isLoading ? null : joinQueue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  disabledBackgroundColor: colors.primary.withOpacity(0.5),
                ),
                child: isLoading
                    ? SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.onPrimary,
                  ),
                )
                    : const Text('Confirm & Join Queue'),
              ),
            ),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }
}