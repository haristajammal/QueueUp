
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/queue_model.dart';
import '../../services/queue_service.dart';
import '../../theme/app_colors.dart';

class CreateQueueScreen extends StatefulWidget {
  const CreateQueueScreen({super.key});

  @override
  State<CreateQueueScreen> createState() =>
      _CreateQueueScreenState();
}

class _CreateQueueScreenState extends State<CreateQueueScreen> {
  final queueNameController = TextEditingController();
  final serviceNameController = TextEditingController();
  final QueueService _queueService = QueueService();

  bool isLoading = false;

  @override
  void dispose() {
    queueNameController.dispose();
    serviceNameController.dispose();
    super.dispose();
  }

  Future<void> createQueue() async {
    if (queueNameController.text.trim().isEmpty ||
        serviceNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all fields'),
        ),
      );
      return;
    }

    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login first'),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      QueueModel queue = QueueModel(
        queueId: '',
        providerId: user.uid,
        queueName: queueNameController.text.trim(),
        serviceName: serviceNameController.text.trim(),
        isActive: true,
        currentToken: 0,
        waitingCount: 0,
      );

      String queueId = await _queueService.createQueue(queue);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Queue created successfully! ID: $queueId'),
        ),
      );

      Navigator.pop(context);

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to create queue: $e'),
        ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark
        ? AppColors.darkBackground
        : AppColors.background;

    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.white;

    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.textPrimary;

    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;

    final borderColor = isDark
        ? AppColors.darkBorder
        : AppColors.border;

    final infoBackground = isDark
        ? AppColors.darkSurface
        : AppColors.lightBlue;

    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        title: const Text('Create Queue'),
        backgroundColor: surfaceColor,
        foregroundColor: primaryText,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Text(
              'Create a New Queue',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: primaryText,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Provide the details of your service queue.',
              style: TextStyle(
                fontSize: 14,
                color: secondaryText,
              ),
            ),

            const SizedBox(height: 30),

            Text(
              'Queue Name',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: primaryText,
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: queueNameController,
              style: TextStyle(color: primaryText),
              decoration: InputDecoration(
                hintText: 'Example: Hospital Reception',
                prefixIcon: Icon(
                  Icons.queue_outlined,
                  color: secondaryText,
                ),
                filled: true,
                fillColor: surfaceColor,
                hintStyle: TextStyle(color: secondaryText),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: borderColor),
                ),
              ),
            ),

            const SizedBox(height: 25),

            Text(
              'Service Name',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: primaryText,
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: serviceNameController,
              style: TextStyle(color: primaryText),
              decoration: InputDecoration(
                hintText: 'Example: General Services',
                prefixIcon: Icon(
                  Icons.home_work_outlined,
                  color: secondaryText,
                ),
                filled: true,
                fillColor: surfaceColor,
                hintStyle: TextStyle(color: secondaryText),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: borderColor),
                ),
              ),
            ),

            const SizedBox(height: 30),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: infoBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor),
              ),

              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: colors.primary,
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      'Your queue will be visible to customers '
                          'when it is created and activated.',
                      style: TextStyle(color: primaryText),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 35),

            SizedBox(
              width: double.infinity,
              height: 52,

              child: ElevatedButton.icon(
                onPressed: isLoading ? null : createQueue,

                icon: isLoading
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(Icons.add),

                label: Text(
                  isLoading ? 'Creating...' : 'Create Queue',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
