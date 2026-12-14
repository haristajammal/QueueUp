import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/feedback_model.dart';
import '../../models/queue_model.dart';
import '../../services/feedback_service.dart';
import '../../services/queue_service.dart';

class ProviderAnalyticsScreen extends StatelessWidget {
  ProviderAnalyticsScreen({super.key});

  final QueueService _queueService = QueueService();
  final FeedbackService _feedbackService = FeedbackService();

  Future<_TicketStats> _fetchTicketStats(List<QueueModel> queues) async {
    int total = 0;
    int served = 0;
    int waiting = 0;
    int cancelledOrSkipped = 0;

    final snapshots = await Future.wait(
      queues.map(
            (q) => FirebaseFirestore.instance
            .collection('tickets')
            .where('queueId', isEqualTo: q.queueId)
            .get(),
      ),
    );

    for (final snapshot in snapshots) {
      for (final doc in snapshot.docs) {
        total++;
        final status = doc.data()['status'] as String? ?? '';
        if (status == 'Served') {
          served++;
        } else if (status == 'Waiting' || status == 'Serving') {
          waiting++;
        } else if (status == 'Cancelled' || status == 'Skipped') {
          cancelledOrSkipped++;
        }
      }
    }

    return _TicketStats(
      totalTickets: total,
      servedTickets: served,
      activeTickets: waiting,
      cancelledOrSkipped: cancelledOrSkipped,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final colors = Theme.of(context).colorScheme;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please login first')),
      );
    }

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: const Text('Analytics'),
        backgroundColor: colors.surface,
      ),
      body: StreamBuilder<List<QueueModel>>(
        stream: _queueService.getProviderQueues(user.uid),
        builder: (context, queueSnap) {
          if (queueSnap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (queueSnap.hasError) {
            return Center(
              child: Text('Failed to load queues: ${queueSnap.error}'),
            );
          }

          final queues = queueSnap.data ?? [];
          final activeQueues = queues.where((q) => q.isActive).length;

          return StreamBuilder<List<FeedbackModel>>(
            stream: _feedbackService.getProviderFeedback(user.uid),
            builder: (context, feedbackSnap) {
              final feedbackList = feedbackSnap.data ?? [];
              final avgRating = feedbackList.isEmpty
                  ? 0.0
                  : feedbackList.fold<int>(0, (s, f) => s + f.rating) /
                  feedbackList.length;

              return FutureBuilder<_TicketStats>(
                future: _fetchTicketStats(queues),
                builder: (context, ticketSnap) {
                  if (ticketSnap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final stats = ticketSnap.data ?? const _TicketStats();
                  final dropRate = stats.totalTickets == 0
                      ? 0.0
                      : (stats.cancelledOrSkipped / stats.totalTickets) * 100;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Performance Overview',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Summary across all of your queues and customer reviews.',
                          style: TextStyle(
                            fontSize: 13,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 20),

                        Row(
                          children: [
                            Expanded(
                              child: _statCard(
                                context,
                                title: 'Total Queues',
                                value: '${queues.length}',
                                subtitle: '$activeQueues active',
                                icon: Icons.queue_outlined,
                                color: colors.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _statCard(
                                context,
                                title: 'Total Served',
                                value: '${stats.servedTickets}',
                                subtitle: '${stats.totalTickets} total tickets',
                                icon: Icons.check_circle_outline,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _statCard(
                                context,
                                title: 'Cancel / Skip Rate',
                                value: '${dropRate.toStringAsFixed(1)}%',
                                subtitle:
                                '${stats.cancelledOrSkipped} cancelled/skipped',
                                icon: Icons.trending_down_outlined,
                                color: Colors.orange,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _statCard(
                                context,
                                title: 'Avg. Rating',
                                value: feedbackList.isEmpty
                                    ? 'N/A'
                                    : avgRating.toStringAsFixed(1),
                                subtitle: '${feedbackList.length} reviews',
                                icon: Icons.star_outline,
                                color: Colors.amber.shade700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Card(
                          color: colors.surfaceContainer,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: colors.outlineVariant),
                          ),
                          child: ListTile(
                            leading: Icon(
                              Icons.people_outline,
                              color: colors.primary,
                            ),
                            title: const Text('Currently Waiting / Serving'),
                            trailing: Text(
                              '${stats.activeTickets}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: colors.primary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _statCard(
      BuildContext context, {
        required String title,
        required String value,
        required String subtitle,
        required IconData icon,
        required Color color,
      }) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      color: colors.surfaceContainer,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TicketStats {
  final int totalTickets;
  final int servedTickets;
  final int activeTickets;
  final int cancelledOrSkipped;

  const _TicketStats({
    this.totalTickets = 0,
    this.servedTickets = 0,
    this.activeTickets = 0,
    this.cancelledOrSkipped = 0,
  });
}