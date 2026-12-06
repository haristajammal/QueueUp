
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../models/queue_model.dart';
import '../../services/queue_service.dart';
import 'join_queue_screen.dart';
import 'my_ticket_screen.dart';
import '../../services/auth_service.dart';
import '../welcome_screen.dart';
class CustomerDashboard extends StatelessWidget {
  CustomerDashboard({super.key});

  final QueueService _queueService = QueueService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text(
          'QueueUp',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        backgroundColor: AppColors.white,
        elevation: 0,
        centerTitle: false,
        actions: [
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
              'Welcome Back!',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Find a service and join a queue easily.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 25),

            // My Tickets card
            Card(
              color: AppColors.primary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),

              child: InkWell(
                borderRadius: BorderRadius.circular(16),

                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MyTicketScreen(),
                    ),
                  );
                },

                child: Padding(
                  padding: const EdgeInsets.all(20),

                  child: Row(
                    children: [

                      const Icon(
                        Icons.confirmation_number_outlined,
                        color: AppColors.white,
                        size: 38,
                      ),

                      const SizedBox(width: 15),

                      const Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,

                          children: [

                            Text(
                              'My Tickets',
                              style: TextStyle(
                                color: AppColors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            SizedBox(height: 6),

                            Text(
                              'View your token and waiting position.',
                              style: TextStyle(
                                color: AppColors.white,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Icon(
                        Icons.arrow_forward_ios,
                        color: AppColors.white,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 28),

            // Available queues heading
            const Text(
              'Available Queues',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Choose a service and join its queue.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 15),

            // Firebase queue list
            StreamBuilder<List<QueueModel>>(
              stream: _queueService.getActiveQueues(),

              builder: (context, snapshot) {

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
                            'Unable to load available queues.',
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
                            'No Queues Available',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),

                          SizedBox(height: 6),

                          Text(
                            'Please check again later.',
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

                // Display available queues
                return Column(
                  children: queues.map((queue) {

                    return Card(
                      color: AppColors.white,
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 14),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: AppColors.textSecondary
                              .withOpacity(0.15),
                        ),
                      ),

                      child: Padding(
                        padding: const EdgeInsets.all(17),

                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,

                          children: [

                            // Queue name and icon
                            Row(
                              children: [

                                Container(
                                  padding: const EdgeInsets.all(11),

                                  decoration: BoxDecoration(
                                    color: AppColors.background,
                                    borderRadius:
                                    BorderRadius.circular(12),
                                  ),

                                  child: const Icon(
                                    Icons.queue_outlined,
                                    color: AppColors.primary,
                                    size: 28,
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
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),

                                      const SizedBox(height: 5),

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
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),

                                  decoration: BoxDecoration(
                                    color: AppColors.success
                                        .withOpacity(0.12),
                                    borderRadius:
                                    BorderRadius.circular(20),
                                  ),

                                  child: const Text(
                                    'Active',
                                    style: TextStyle(
                                      color: AppColors.success,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 18),

                            // Current token information
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),

                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(10),
                              ),

                              child: Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,

                                children: [

                                  const Text(
                                    'Currently Serving',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),

                                  Text(
                                    'Token ${queue.currentToken}',
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 15),

                            // Join queue button
                            SizedBox(
                              width: double.infinity,
                              height: 48,

                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          JoinQueueScreen(
                                            queue: queue,
                                          ),
                                    ),
                                  );
                                },

                                icon: const Icon(Icons.add),

                                label: const Text(
                                  'Join Queue',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: AppColors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );

                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 20),

            // Privacy reminder
            const Center(
              child: Text(
                'QueueUp - Simple and Smart Queue Management',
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
}
