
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

class _ManageQueueScreenState extends State<ManageQueueScreen> {

  final QueueService _queueService = QueueService();
  final TicketService _ticketService = TicketService();

  bool isLoading = false;

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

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

    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardColor = colors.surface;
    final textColor = colors.onSurface;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;

    return Scaffold(
      backgroundColor: colors.surfaceContainerLowest,

      appBar: AppBar(
        title: const Text('Manage Queue'),
      ),

      body: StreamBuilder<QueueModel?>(
        stream: _queueService.watchQueue(
          widget.queue.queueId,
        ),

        builder: (context, queueSnapshot) {

          if (queueSnapshot.hasError) {
            return Center(
              child: Text(
                'Unable to load queue information',
                style: TextStyle(color: textColor),
              ),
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
                return Center(
                  child: Text(
                    'Unable to load tickets. Check Firebase permissions.',
                    style: TextStyle(color: textColor),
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

                    // QUEUE INFORMATION
                    Card(
                      color: cardColor,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            Text(
                              queue.queueName,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),

                            const SizedBox(height: 6),

                            Text(
                              queue.serviceName,
                              style: TextStyle(
                                color: secondaryText,
                              ),
                            ),

                            const Divider(height: 25),

                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Current Token',
                                  style: TextStyle(color: textColor),
                                ),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 350),
                                  transitionBuilder: (child, animation) {
                                    return ScaleTransition(
                                      scale: CurvedAnimation(
                                        parent: animation,
                                        curve: Curves.easeOutBack,
                                      ),
                                      child: FadeTransition(
                                        opacity: animation,
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: Text(
                                    '${queue.currentToken}',
                                    key: ValueKey(queue.currentToken),
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: colors.primary,
                                    ),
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
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Last Generated Token',
                                      style: TextStyle(color: textColor),
                                    ),
                                    Text(
                                      '$lastToken',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: textColor,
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
                                Text(
                                  'Queue Status',
                                  style: TextStyle(color: textColor),
                                ),
                                Text(
                                  queue.isActive ? 'Active' : 'Inactive',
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

                    // CURRENTLY SERVING
                    Text(
                      'Currently Serving',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),

                    const SizedBox(height: 12),

                    AnimatedContainer(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeInOut,
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: servingTicket != null
                              ? colors.primary.withValues(alpha: 0.5)
                              : colors.outlineVariant,
                          width: servingTicket != null ? 1.8 : 1,
                        ),
                        boxShadow: servingTicket != null
                            ? [
                          BoxShadow(
                            color: colors.primary.withValues(alpha: 0.12),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                            : const [],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: AnimatedSize(
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeInOut,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 350),
                            switchInCurve: Curves.easeOutBack,
                            switchOutCurve: Curves.easeIn,
                            transitionBuilder: (child, animation) {
                              final slide = Tween<Offset>(
                                begin: const Offset(0, 0.12),
                                end: Offset.zero,
                              ).animate(animation);
                              return FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: slide,
                                  child: child,
                                ),
                              );
                            },
                            child: servingTicket != null
                                ? Column(
                              key: ValueKey(servingTicket.ticketId),
                              children: [
                                Text(
                                  'Now Serving',
                                  style: TextStyle(
                                    color: secondaryText,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TweenAnimationBuilder<double>(
                                  key: ValueKey(
                                      'pulse_${servingTicket.ticketId}'),
                                  tween: Tween(begin: 0.8, end: 1.0),
                                  duration:
                                  const Duration(milliseconds: 450),
                                  curve: Curves.elasticOut,
                                  builder: (context, scale, child) {
                                    return Transform.scale(
                                      scale: scale,
                                      child: child,
                                    );
                                  },
                                  child: Text(
                                    'Token #${servingTicket.tokenNumber}',
                                    style: TextStyle(
                                      fontSize: 30,
                                      fontWeight: FontWeight.bold,
                                      color: colors.primary,
                                    ),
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
                                    child: const Text('Mark as Served'),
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
                                    child: const Text('Skip Ticket'),
                                  ),
                                ),
                              ],
                            )
                                : Column(
                              key: const ValueKey('no_serving'),
                              children: [
                                Icon(
                                  Icons.person_outline,
                                  size: 45,
                                  color: secondaryText,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'No customer is currently being served',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: textColor),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // CALL NEXT CUSTOMER
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: isLoading ||
                            servingTicket != null ||
                            !queue.isActive
                            ? null
                            : callNext,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: isLoading
                              ? const Row(
                            key: ValueKey('calling'),
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 10),
                              Text('Calling Next...'),
                            ],
                          )
                              : const Row(
                            key: ValueKey('idle'),
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.campaign_outlined),
                              SizedBox(width: 8),
                              Text('Call Next Customer'),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 48),

                    // RESET QUEUE
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.restart_alt),
                        label: const Text('Reset Queue'),
                        onPressed: isLoading ? null : resetQueue,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // DELETE QUEUE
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

                    const SizedBox(height: 20),

                    // WAITING TICKETS
                    Text(
                      'Waiting Tickets (${waitingTickets.length})',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),

                    const SizedBox(height: 12),

                    if (waitingTickets.isEmpty)
                      Card(
                        color: cardColor,
                        child: ListTile(
                          leading: Icon(
                            Icons.people_outline,
                            color: colors.primary,
                          ),
                          title: Text(
                            'No waiting customers',
                            style: TextStyle(color: textColor),
                          ),
                          subtitle: Text(
                            'New tickets will appear here.',
                            style: TextStyle(color: secondaryText),
                          ),
                        ),
                      ),

                    ...waitingTickets.map((ticket) {
                      return Card(
                        color: cardColor,
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: colors.primaryContainer,
                            child: Icon(
                              Icons.confirmation_number,
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                          title: Text(
                            'Token #${ticket.tokenNumber}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          subtitle: Text(
                            'Waiting',
                            style: TextStyle(color: secondaryText),
                          ),
                          trailing: Icon(
                            Icons.hourglass_empty,
                            color: colors.primary,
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
