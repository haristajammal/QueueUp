
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../models/queue_model.dart';
import '../../models/ticket_model.dart';
import '../../services/queue_service.dart';
import '../../services/ticket_service.dart';

class ManageQueueScreen extends StatefulWidget {
  final QueueModel queue;

  const ManageQueueScreen({
    super.key,
    required this.queue,
  });

  @override
  State<ManageQueueScreen> createState() =>
      _ManageQueueScreenState();
}

class _ManageQueueScreenState
    extends State<ManageQueueScreen> {

  final QueueService _queueService = QueueService();
  final TicketService _ticketService = TicketService();

  bool isLoading = false;

  // Show messages to the provider
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  // Call next customer
  Future<void> callNext() async {
    setState(() {
      isLoading = true;
    });

    try {
      await _ticketService.callNextCustomer(
        widget.queue.queueId,
      );

      if (!mounted) return;

      showMessage('Next customer called successfully');
    } catch (e) {
      if (!mounted) return;

      showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Mark ticket as served
  Future<void> markServed(String ticketId) async {
    setState(() {
      isLoading = true;
    });

    try {
      await _ticketService.markTicketServed(
        widget.queue.queueId,
        ticketId,
      );

      if (!mounted) return;

      showMessage('Customer marked as served');
    } catch (e) {
      if (!mounted) return;

      showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Skip current ticket
  Future<void> skipCurrent(String ticketId) async {
    setState(() {
      isLoading = true;
    });

    try {
      await _ticketService.skipTicket(
        widget.queue.queueId,
        ticketId,
      );

      if (!mounted) return;

      showMessage('Ticket skipped successfully');
    } catch (e) {
      if (!mounted) return;

      showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }
  // RESET QUEUE
  Future<void> resetQueue() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Queue?'),
        content: const Text(
          'This will permanently delete all ticket history '
              'and active tokens. The queue will restart from token 0.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (!mounted || confirm != true) return;

    setState(() {
      isLoading = true;
    });

    try {
      await _queueService.resetQueue(widget.queue.queueId);

      if (!mounted) return;

      showMessage('Queue reset successfully.');
    } catch (e) {
      if (!mounted) return;

      showMessage(
        'Reset failed: ${e.toString().replaceFirst('Exception: ', '')}',
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

// DELETE QUEUE
  Future<void> deleteQueue() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Queue?'),
        content: const Text(
          'This permanently deletes this queue, its tickets, '
              'and active reservations. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (!mounted || confirm != true) return;

    setState(() {
      isLoading = true;
    });

    try {
      await _queueService.deleteQueue(widget.queue.queueId);

      if (!mounted) return;

      // Return to the previous screen after deletion.
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      showMessage(
        'Delete failed: ${e.toString().replaceFirst('Exception: ', '')}',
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
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text('Manage Queue'),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),

      body: StreamBuilder<QueueModel?>(
        stream: _queueService.watchQueue(
          widget.queue.queueId,
        ),

        builder: (context, queueSnapshot) {
          if (queueSnapshot.hasError) {
            return const Center(
              child: Text('Unable to load queue information'),
            );
          }

          final queue = queueSnapshot.data ?? widget.queue;

          return StreamBuilder<List<TicketModel>>(
            stream: _ticketService.getQueueTickets(
              widget.queue.queueId,
            ),

            builder: (context, ticketSnapshot) {
              if (ticketSnapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (ticketSnapshot.hasError) {
                return const Center(
                  child: Text(
                    'Unable to load tickets. Check Firebase permissions.',
                  ),
                );
              }

              final tickets = ticketSnapshot.data ?? [];

              TicketModel? servingTicket;

              for (final ticket in tickets) {
                if (ticket.status == 'Serving') {
                  servingTicket = ticket;
                  break;
                }
              }

              final waitingTickets = tickets.where(
                    (ticket) => ticket.status == 'Waiting',
              ).toList();

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // Queue information
                    Card(
                      color: AppColors.white,

                      child: Padding(
                        padding: const EdgeInsets.all(16),

                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,

                          children: [

                            Text(
                              queue.queueName,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),

                            const SizedBox(height: 6),

                            Text(
                              queue.serviceName,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),

                            const Divider(height: 25),

                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Current Token'),
                                Text(
                                  '${queue.currentToken}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            StreamBuilder<int>(
                              stream: QueueService().watchLastToken(
                                widget.queue.queueId,
                              ),
                              builder: (context, snapshot) {
                                final lastToken = snapshot.data ?? 0;

                                return Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Last Generated Token'),
                                    Text(
                                      '$lastToken',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),

                            const SizedBox(height: 12),

                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Queue Status'),
                                Text(
                                  queue.isActive
                                      ? 'Active'
                                      : 'Inactive',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: queue.isActive
                                        ? AppColors.success
                                        : Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Currently serving
                    const Text(
                      'Currently Serving',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Card(
                      color: AppColors.white,

                      child: Padding(
                        padding: const EdgeInsets.all(16),

                        child: Column(
                          children: [

                            if (servingTicket != null) ...[
                              const Text(
                                'Now Serving',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                'Token #${servingTicket.tokenNumber}',
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),

                              const SizedBox(height: 16),

                              SizedBox(
                                width: double.infinity,

                                child: ElevatedButton(
                                  onPressed: isLoading
                                      ? null
                                      : () => markServed(
                                    servingTicket!.ticketId,
                                  ),

                                  child: const Text(
                                    'Mark as Served',
                                  ),
                                ),
                              ),

                              const SizedBox(height: 8),

                              SizedBox(
                                width: double.infinity,

                                child: OutlinedButton(
                                  onPressed: isLoading
                                      ? null
                                      : () => skipCurrent(
                                    servingTicket!.ticketId,
                                  ),

                                  child: const Text(
                                    'Skip Ticket',
                                  ),
                                ),
                              ),
                            ] else ...[
                              const Icon(
                                Icons.person_outline,
                                size: 45,
                                color: AppColors.textSecondary,
                              ),

                              const SizedBox(height: 8),

                              const Text(
                                'No customer is currently being served',
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Call next customer
                    SizedBox(
                      width: double.infinity,
                      height: 50,

                      child: ElevatedButton.icon(
                        onPressed:
                        isLoading ||
                            servingTicket != null ||
                            !queue.isActive
                            ? null
                            : callNext,

                        icon: const Icon(
                          Icons.campaign_outlined,
                        ),

                        label: const Text(
                          'Call Next Customer',
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // RESET QUEUE BUTTON
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.restart_alt),
                        label: const Text('Reset Queue'),
                        onPressed: isLoading ? null : resetQueue,
                      ),
                    ),

// DELETE QUEUE BUTTON
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.delete_forever),
                        label: const Text('Delete Queue'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: isLoading ? null : deleteQueue,
                      ),
                    ),

                    // Waiting customers
                    Text(
                      'Waiting Tickets (${waitingTickets.length})',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 12),

                    if (waitingTickets.isEmpty)
                      const Card(
                        color: AppColors.white,

                        child: ListTile(
                          leading: Icon(
                            Icons.people_outline,
                            color: AppColors.primary,
                          ),

                          title: Text(
                            'No waiting customers',
                          ),

                          subtitle: Text(
                            'New tickets will appear here.',
                          ),
                        ),
                      ),

                    ...waitingTickets.map((ticket) {
                      return Card(
                        color: AppColors.white,
                        margin: const EdgeInsets.only(bottom: 10),

                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: AppColors.background,

                            child: Icon(
                              Icons.confirmation_number,
                              color: AppColors.primary,
                            ),
                          ),

                          title: Text(
                            'Token #${ticket.tokenNumber}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          subtitle: const Text('Waiting'),

                          trailing: const Icon(
                            Icons.hourglass_empty,
                            color: AppColors.primary,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
