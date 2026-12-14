
import 'package:flutter/material.dart';

import '../../models/queue_model.dart';
import '../../services/queue_service.dart';
import 'join_queue_screen.dart';
import 'my_ticket_screen.dart';
import '../../services/auth_service.dart';
import '../welcome_screen.dart';

import 'package:firebase_auth/firebase_auth.dart';
import '../../services/user_service.dart';

import '../profile_screen.dart';
import '../settings_screen.dart';

class CustomerDashboard extends StatelessWidget {
  CustomerDashboard({super.key});

  final QueueService _queueService = QueueService();

  void _openPlaceholder(BuildContext context, String title, IconData icon) {
    Navigator.pop(context);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MenuPlaceholderScreen(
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
              'QueueUp',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
          ],
        ),
        backgroundColor: colors.surface,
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
                'Customer',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              accountEmail: const Text(''),
              currentAccountPicture: CircleAvatar(
                backgroundColor: colors.onPrimary,
                child: Icon(
                  Icons.person,
                  size: 35,
                  color: colors.primary,
                ),
              ),
            )
                : FutureBuilder(
              future: UserService().getUserProfile(user.uid),
              builder: (context, snapshot) {
                String name = 'Customer';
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
                      Icons.person,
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

            // My Tickets
            ListTile(
              leading: Icon(Icons.confirmation_number_outlined, color: colors.primary),
              title: const Text('My Tickets'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MyTicketScreen(),
                  ),
                );
              },
            ),

            // My Profile
            ListTile(
              leading: Icon(Icons.person_outline, color: colors.primary),
              title: const Text('My Profile'),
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

            // Welcome section
            Text(
              'Welcome Back!',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Find a service and join a queue easily.',
              style: TextStyle(
                fontSize: 14,
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 25),

            // My Tickets card
            Card(
              color: colors.primary,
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

                      Icon(
                        Icons.confirmation_number_outlined,
                        color: colors.onPrimary,
                        size: 38,
                      ),

                      const SizedBox(width: 15),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [

                            Text(
                              'My Tickets',
                              style: TextStyle(
                                color: colors.onPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 6),

                            Text(
                              'View your token and waiting position.',
                              style: TextStyle(
                                color: colors.onPrimary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Icon(
                        Icons.arrow_forward_ios,
                        color: colors.onPrimary,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 28),

            // Available queues heading
            Text(
              'Available Queues',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'Choose a service and join its queue.',
              style: TextStyle(
                fontSize: 13,
                color: colors.onSurfaceVariant,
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
                            'Unable to load available queues.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: colors.onSurface,
                            ),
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
                    color: colors.surfaceContainer,
                    elevation: 0,

                    child: Padding(
                      padding: const EdgeInsets.all(22),

                      child: Column(
                        children: [

                          Icon(
                            Icons.queue_outlined,
                            size: 42,
                            color: colors.primary,
                          ),

                          const SizedBox(height: 12),

                          Text(
                            'No Queues Available',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: colors.onSurface,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            'Please check again later.',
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

                // Display available queues
                return Column(
                  children: queues.map((queue) {

                    return Card(
                      color: colors.surfaceContainer,
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 14),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: colors.outlineVariant,
                        ),
                      ),

                      child: Padding(
                        padding: const EdgeInsets.all(17),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [

                            // Queue name and icon
                            Row(
                              children: [

                                Container(
                                  padding: const EdgeInsets.all(11),

                                  decoration: BoxDecoration(
                                    color: colors.primaryContainer,
                                    borderRadius:
                                    BorderRadius.circular(12),
                                  ),

                                  child: Icon(
                                    Icons.queue_outlined,
                                    color: colors.onPrimaryContainer,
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
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                          color: colors.onSurface,
                                        ),
                                      ),

                                      const SizedBox(height: 5),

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
                                    horizontal: 10,
                                    vertical: 6,
                                  ),

                                  decoration: BoxDecoration(
                                    color: colors.tertiaryContainer,
                                    borderRadius:
                                    BorderRadius.circular(20),
                                  ),

                                  child: Text(
                                    'Active',
                                    style: TextStyle(
                                      color: colors.onTertiaryContainer,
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
                                color: colors.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(10),
                              ),

                              child: Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,

                                children: [

                                  Text(
                                    'Currently Serving',
                                    style: TextStyle(
                                      color: colors.onSurfaceVariant,
                                      fontSize: 13,
                                    ),
                                  ),

                                  Text(
                                    'Token ${queue.currentToken}',
                                    style: TextStyle(
                                      color: colors.primary,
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
                                  backgroundColor: colors.primary,
                                  foregroundColor: colors.onPrimary,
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
            Center(
              child: Text(
                'QueueUp - Simple and Smart Queue Management',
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
}


class MenuPlaceholderScreen extends StatelessWidget {
  final String title;
  final IconData icon;

  const MenuPlaceholderScreen({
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