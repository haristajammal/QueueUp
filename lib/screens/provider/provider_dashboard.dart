
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../welcome_screen.dart';
import '../../theme/app_colors.dart';
import '../../models/queue_model.dart';
import '../../services/queue_service.dart';
import '../../services/auth_service.dart';
import 'create_queue_screen.dart';
import 'manage_queue_screen.dart';
import 'provider_feedback_screen.dart';

class ProviderDashboard extends StatelessWidget {
  ProviderDashboard({super.key});

  final QueueService _queueService = QueueService();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text(
          'QueueUp Provider',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        backgroundColor: AppColors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.star_outline),
            tooltip: 'Customer Feedback',

            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      ProviderFeedbackScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              try {
                await AuthService().logout();

                if (!context.mounted) return;

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const WelcomeScreen(),
                  ),
                      (route) => false,
                );
              } catch (e) {
                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Logout failed: $e'),
                  ),
                );
              }
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            // Welcome section
            const Text(
              'Welcome, Service Provider!',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Manage your service queues with QueueUp.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 25),

            // Create queue card
            Card(
              color: AppColors.primary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),

              child: Padding(
                padding: const EdgeInsets.all(20),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [

                    const Icon(
                      Icons.add_business_outlined,
                      size: 38,
                      color: AppColors.white,
                    ),

                    const SizedBox(height: 13),

                    const Text(
                      'Create New Queue',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                    ),

                    const SizedBox(height: 7),

                    const Text(
                      'Create a service queue so customers can '
                          'join and manage their waiting time.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.white,
                      ),
                    ),

                    const SizedBox(height: 18),

                    SizedBox(
                      width: double.infinity,
                      height: 48,

                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                              const CreateQueueScreen(),
                            ),
                          );
                        },

                        icon: const Icon(Icons.add),

                        label: const Text(
                          'Create Queue',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.white,
                          foregroundColor: AppColors.primary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 28),

            // My queues heading
            const Text(
              'Queue Overview',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Monitor all queues created by you.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 15),

            // Provider queues from Firebase
            StreamBuilder<List<QueueModel>>(
              stream: user == null
                  ? null
                  : _queueService.getProviderQueues(user.uid),

              builder: (context, snapshot) {

                // User is not logged in
                if (user == null) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'Please log in to view your queues.',
                      ),
                    ),
                  );
                }

                // Loading state
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(25),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                // Error state
                if (snapshot.hasError) {
                  return Card(
                    color: AppColors.white,
                    child: const Padding(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 35,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Unable to load your queues.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // Empty state
                if (!snapshot.hasData ||
                    snapshot.data!.isEmpty) {
                  return Card(
                    color: AppColors.white,
                    elevation: 0,

                    child: const Padding(
                      padding: EdgeInsets.all(22),

                      child: Column(
                        children: [

                          Icon(
                            Icons.queue_outlined,
                            size: 42,
                            color: AppColors.primary,
                          ),

                          SizedBox(height: 12),

                          Text(
                            'No Queues Created Yet',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),

                          SizedBox(height: 6),

                          Text(
                            'Create your first queue to get started.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final queues = snapshot.data!;

                // Calculate statistics
                final totalQueues = queues.length;

                final activeQueues = queues
                    .where((queue) => queue.isActive)
                    .length;

                final inactiveQueues =
                    totalQueues - activeQueues;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [

                    // Statistics cards
                    Row(
                      children: [

                        Expanded(
                          child: _buildStatCard(
                            'Total',
                            totalQueues.toString(),
                            Icons.queue_outlined,
                            AppColors.primary,
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: _buildStatCard(
                            'Active',
                            activeQueues.toString(),
                            Icons.check_circle_outline,
                            AppColors.success,
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: _buildStatCard(
                            'Inactive',
                            inactiveQueues.toString(),
                            Icons.pause_circle_outline,
                            AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    const Text(
                      'My Queues',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Queue cards
                    ...queues.map((queue) {

                      return Card(
                        color: AppColors.white,
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 13),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: AppColors.textSecondary
                                .withOpacity(0.15),
                          ),
                        ),

                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),

                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    ManageQueueScreen(
                                      queue: queue,
                                    ),
                              ),
                            );
                          },

                          child: Padding(
                            padding: const EdgeInsets.all(16),

                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,

                              children: [

                                Row(
                                  children: [

                                    Container(
                                      padding: const EdgeInsets.all(10),

                                      decoration: BoxDecoration(
                                        color: AppColors.background,
                                        borderRadius:
                                        BorderRadius.circular(10),
                                      ),

                                      child: const Icon(
                                        Icons.queue_outlined,
                                        color: AppColors.primary,
                                        size: 27,
                                      ),
                                    ),

                                    const SizedBox(width: 12),

                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,

                                        children: [

                                          Text(
                                            queue.queueName,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),

                                          const SizedBox(height: 4),

                                          Text(
                                            queue.serviceName,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    Container(
                                      padding:
                                      const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 6,
                                      ),

                                      decoration: BoxDecoration(
                                        color: queue.isActive
                                            ? AppColors.success
                                            .withOpacity(0.12)
                                            : AppColors.textSecondary
                                            .withOpacity(0.12),
                                        borderRadius:
                                        BorderRadius.circular(20),
                                      ),

                                      child: Text(
                                        queue.isActive
                                            ? 'Active'
                                            : 'Inactive',

                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: queue.isActive
                                              ? AppColors.success
                                              : AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 16),

                                // Token information
                                Row(
                                  children: [

                                    Expanded(
                                      child: _buildQueueInfo(
                                        'Current Token',
                                        queue.currentToken.toString(),
                                      ),
                                    ),

                                    const SizedBox(width: 10),
                                  ],
                                ),

                                const SizedBox(height: 13),

                                const Divider(height: 1),

                                const SizedBox(height: 12),

                                const Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.end,

                                  children: [

                                    Text(
                                      'Manage Queue',
                                      style: TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),

                                    SizedBox(width: 6),

                                    Icon(
                                      Icons.arrow_forward,
                                      color: AppColors.primary,
                                      size: 17,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                );
              },
            ),

            const SizedBox(height: 20),

            const Center(
              child: Text(
                'QueueUp - Smart Queue Management',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  // Statistics card
  Widget _buildStatCard(
      String title,
      String value,
      IconData icon,
      Color color,
      ) {
    return Card(
      color: AppColors.white,
      elevation: 0,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),

      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 15,
          horizontal: 8,
        ),

        child: Column(
          children: [

            Icon(
              icon,
              color: color,
              size: 25,
            ),

            const SizedBox(height: 8),

            Text(
              value,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Queue token information
  Widget _buildQueueInfo(
      String title,
      String value,
      ) {
    return Container(
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
