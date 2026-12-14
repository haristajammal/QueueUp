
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

import '../../services/user_service.dart';
import '../profile_screen.dart';
import '../settings_screen.dart';
import 'provider_analytics_screen.dart';

class ProviderDashboard extends StatelessWidget {
  ProviderDashboard({super.key});

  final QueueService _queueService = QueueService();

  void _openPlaceholder(BuildContext context, String title, IconData icon) {
    Navigator.pop(context);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProviderMenuPlaceholderScreen(
          title: title,
          icon: icon,
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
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
        SnackBar(content: Text('Logout failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,

      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/app_icon.png',
              height: 28,
              width: 28,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 8),
            Text(
              'QueueUp Admin',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
          ],
        ),
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.star_outline),
            tooltip: 'Customer Feedback',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProviderFeedbackScreen(),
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

      drawer: Drawer(
        backgroundColor: colors.surface,
        child: Column(
          children: [
            // Drawer Header
            user == null
                ? UserAccountsDrawerHeader(
              decoration: BoxDecoration(
                color: colors.primary,
              ),
              accountName: const Text(
                'Service Provider',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              accountEmail: const Text(''),
              currentAccountPicture: CircleAvatar(
                backgroundColor: colors.onPrimary,
                child: Icon(
                  Icons.storefront,
                  size: 35,
                  color: colors.primary,
                ),
              ),
            )
                : FutureBuilder(
              future: UserService().getUserProfile(user.uid),
              builder: (context, snapshot) {
                String name = 'Service Provider';
                String email = user.email ?? '';

                if (snapshot.hasData && snapshot.data!.exists) {
                  final userData = snapshot.data!.data();
                  final fetchedName = userData?['name']?.toString().trim();
                  if (fetchedName != null && fetchedName.isNotEmpty) {
                    name = fetchedName;
                  }
                  final fetchedEmail = userData?['email']?.toString().trim();
                  if (fetchedEmail != null && fetchedEmail.isNotEmpty) {
                    email = fetchedEmail;
                  }
                }

                return UserAccountsDrawerHeader(
                  decoration: BoxDecoration(
                    color: colors.primary,
                  ),
                  accountName: Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  accountEmail: Text(email),
                  currentAccountPicture: CircleAvatar(
                    backgroundColor: colors.onPrimary,
                    child: Icon(
                      Icons.storefront,
                      size: 35,
                      color: colors.primary,
                    ),
                  ),
                );
              },
            ),

            // Dashboard
            ListTile(
              leading: Icon(Icons.dashboard_outlined, color: colors.primary),
              title: const Text('Dashboard'),
              onTap: () => Navigator.pop(context),
            ),

            // Create Queue
            ListTile(
              leading: Icon(Icons.add_business_outlined, color: colors.primary),
              title: const Text('Create Queue'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateQueueScreen(),
                  ),
                );
              },
            ),

            // Customer Feedback
            ListTile(
              leading: Icon(Icons.star_outline, color: colors.primary),
              title: const Text('Customer Feedback'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProviderFeedbackScreen(),
                  ),
                );
              },
            ),

            // Business Profile
            ListTile(
              leading: Icon(Icons.storefront_outlined, color: colors.primary),
              title: const Text('Business Profile'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfileScreen(),
                  ),
                );
              },
            ),

            // Analytics
            ListTile(
              leading: Icon(Icons.analytics_outlined, color: colors.primary),
              title: const Text('Analytics'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProviderAnalyticsScreen(),
                  ),
                );
              },
            ),

            // Settings
            ListTile(
              leading: Icon(Icons.settings_outlined, color: colors.primary),
              title: const Text('Settings'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SettingsScreen(),
                  ),
                );
              },
            ),

            const Spacer(),

            Divider(color: colors.outlineVariant),

            // Logout
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text(
                'Logout',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () {
                Navigator.pop(context);
                _logout(context);
              },
            ),

            const SizedBox(height: 15),
          ],
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            user == null
                ? Text(
              'Welcome, Service Provider!',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            )
                : FutureBuilder(
              future: UserService().getUserProfile(user.uid),
              builder: (context, snapshot) {
                String name = 'Service Provider';

                if (snapshot.hasData && snapshot.data!.exists) {
                  final userData = snapshot.data!.data();
                  final fetchedName = userData?['name']?.toString().trim();
                  if (fetchedName != null && fetchedName.isNotEmpty) {
                    name = fetchedName;
                  }
                }

                return Text(
                  'Welcome, $name!',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                );
              },
            ),

            const SizedBox(height: 8),

            Text(
              'Manage your service queues with QueueUp.',
              style: TextStyle(
                fontSize: 14,
                color: colors.onSurfaceVariant,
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
                      color: Colors.white,
                    ),

                    const SizedBox(height: 13),

                    const Text(
                      'Create New Queue',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 7),

                    const Text(
                      'Create a service queue so customers can '
                          'join and manage their waiting time.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white,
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
                          backgroundColor: Colors.white,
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

            Text(
              'Queue Overview',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'Monitor all queues created by you.',
              style: TextStyle(
                fontSize: 13,
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 15),

            StreamBuilder<List<QueueModel>>(
              stream: user == null
                  ? null
                  : _queueService.getProviderQueues(user.uid),

              builder: (context, snapshot) {
                if (user == null) {
                  return Card(
                    color: colors.surfaceContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        'Please log in to view your queues.',
                        style: TextStyle(color: colors.onSurface),
                      ),
                    ),
                  );
                }

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(25),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Card(
                    color: colors.surfaceContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 35,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Unable to load your queues.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: colors.onSurface),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Card(
                    color: colors.surfaceContainer,
                    elevation: 0,
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.queue_outlined,
                            size: 42,
                            color: AppColors.primary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No Queues Created Yet',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: colors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Create your first queue to get started.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final queues = snapshot.data!;

                final totalQueues = queues.length;
                final activeQueues =
                    queues.where((queue) => queue.isActive).length;
                final inactiveQueues = totalQueues - activeQueues;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            context,
                            'Total',
                            totalQueues.toString(),
                            Icons.queue_outlined,
                            AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildStatCard(
                            context,
                            'Active',
                            activeQueues.toString(),
                            Icons.check_circle_outline,
                            AppColors.success,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildStatCard(
                            context,
                            'Inactive',
                            inactiveQueues.toString(),
                            Icons.pause_circle_outline,
                            colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    Text(
                      'My Queues',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),

                    const SizedBox(height: 12),

                    ...queues.map((queue) {
                      return Card(
                        color: colors.surfaceContainer,
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: colors.outline.withOpacity(0.25),
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    ManageQueueScreen(queue: queue),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: colors.surface,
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
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: colors.onSurface,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            queue.serviceName,
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: colors.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: queue.isActive
                                            ? AppColors.success.withOpacity(0.12)
                                            : colors.onSurfaceVariant
                                            .withOpacity(0.12),
                                        borderRadius:
                                        BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        queue.isActive ? 'Active' : 'Inactive',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: queue.isActive
                                              ? AppColors.success
                                              : colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 16),

                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildQueueInfo(
                                        context,
                                        'Current Token',
                                        queue.currentToken.toString(),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                  ],
                                ),

                                const SizedBox(height: 13),

                                Divider(
                                  height: 1,
                                  color: colors.outline.withOpacity(0.25),
                                ),

                                const SizedBox(height: 12),

                                const Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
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

            Center(
              child: Text(
                'QueueUp - Smart Queue Management',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
      BuildContext context,
      String title,
      String value,
      IconData icon,
      Color color,
      ) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      color: colors.surfaceContainer,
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
            Icon(icon, color: color, size: 25),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQueueInfo(
      BuildContext context,
      String title,
      String value,
      ) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              color: colors.onSurfaceVariant,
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


class ProviderMenuPlaceholderScreen extends StatelessWidget {
  final String title;
  final IconData icon;

  const ProviderMenuPlaceholderScreen({
    super.key,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: colors.surface,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 65,
              color: colors.primary,
            ),
            const SizedBox(height: 15),
            Text(
              title,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$title screen coming soon!',
              style: TextStyle(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}