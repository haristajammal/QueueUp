import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class TicketCard extends StatelessWidget {
  final String tokenNumber;
  final String status;
  final int peopleAhead;
  final int estimatedWait;

  const TicketCard({
    super.key,
    required this.tokenNumber,
    required this.status,
    required this.peopleAhead,
    required this.estimatedWait,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor = status == 'Served'
        ? AppColors.success
        : status == 'Waiting'
        ? AppColors.warning
        : AppColors.primary;

    return Card(
      color: AppColors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),

      child: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Text('YOUR QUEUE TICKET', style: AppTextStyles.caption),

            const SizedBox(height: 12),

            Text(
              tokenNumber,
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                const Text('Status:', style: AppTextStyles.body),

                const SizedBox(width: 8),

                Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const Divider(height: 24),

            Text('People ahead: $peopleAhead', style: AppTextStyles.body),

            const SizedBox(height: 8),

            Text(
              'Estimated wait: $estimatedWait minutes',
              style: AppTextStyles.body,
            ),
          ],
        ),
      ),
    );
  }
}
