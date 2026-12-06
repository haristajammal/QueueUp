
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
    // Step 1: Validate fields
    if (queueNameController.text.trim().isEmpty ||
        serviceNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all fields'),
        ),
      );
      return;
    }

    // Step 2: Get logged-in provider
    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login first'),
        ),
      );
      return;
    }

    // Step 3: Start loading
    setState(() {
      isLoading = true;
    });

    try {
      // Step 4: Create Queue Model
      QueueModel queue = QueueModel(
        queueId: '',
        providerId: user.uid,
        queueName: queueNameController.text.trim(),
        serviceName: serviceNameController.text.trim(),
        isActive: true,
        currentToken: 0,
        waitingCount: 0,
      );

      // Step 5: Save queue in Firestore
      String queueId = await _queueService.createQueue(queue);

      if (!mounted) return;

      // Step 6: Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Queue created successfully! ID: $queueId'),
        ),
      );

      // Step 7: Return to Provider Dashboard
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
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text('Create Queue'),
        backgroundColor: AppColors.white,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Text(
              'Create a New Queue',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Provide the details of your service queue.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              'Queue Name',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: queueNameController,
              decoration: const InputDecoration(
                hintText: 'Example: Hospital Reception',
                prefixIcon: Icon(Icons.queue_outlined),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Service Name',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: serviceNameController,
              decoration: const InputDecoration(
                hintText: 'Example: General Services',
                prefixIcon: Icon(Icons.home_work_outlined),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 30),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: AppColors.lightBlue,
                borderRadius: BorderRadius.circular(12),
              ),

              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: AppColors.primary,
                  ),

                  SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      'Your queue will be visible to customers '
                          'when it is created and activated.',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                      ),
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
