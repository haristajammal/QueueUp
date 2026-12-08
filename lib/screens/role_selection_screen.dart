
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/custom_button.dart';
import 'register_screen.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() =>
      _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {

  // Actual role values used by Firebase.
  String selectedRole = 'customer';

  Widget roleCard(
      String title,
      String description,
      String roleValue,
      IconData icon,
      ) {
    final colors = Theme.of(context).colorScheme;
    final isSelected = selectedRole == roleValue;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedRole = roleValue;
        });
      },

      child: Container(
        padding: const EdgeInsets.all(20),

        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16),

          border: Border.all(
            color: isSelected
                ? colors.primary
                : colors.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
        ),

        child: Row(
          children: [

            Container(
              height: 55,
              width: 55,

              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),

              child: Icon(
                icon,
                color: colors.onPrimaryContainer,
                size: 30,
              ),
            ),

            const SizedBox(width: 15),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    title,
                    style: AppTextStyles.cardHeading.copyWith(
                      color: colors.onSurface,
                      fontSize: 18
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    description,
                    style: AppTextStyles.caption.copyWith(
                      color: colors.onSurfaceVariant,
                      fontSize: 14
                    ),
                  ),
                ],
              ),
            ),

            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,

              color: isSelected
                  ? colors.primary
                  : colors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Your Role'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            const SizedBox(height: 20),

            Text(
              'How will you use QueueUp?',
              style: AppTextStyles.heading.copyWith(
                color: colors.onSurface,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              'Choose your account type to continue.',
              style: AppTextStyles.body.copyWith(
                color: colors.onSurfaceVariant,
                fontSize: 16
              ),
            ),

            const SizedBox(height: 35),

            roleCard(
              'Customer',
              'Join queues and track your tokens.',
              'customer',
              Icons.person_outline,
            ),

            const SizedBox(height: 20),

            roleCard(
              'Service Provider',
              'Create and manage service queues.',
              'provider',
              Icons.business_center_outlined,
            ),

            const Spacer(),

            CustomButton(
              text: 'Continue',

              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => RegisterScreen(
                      selectedRole: selectedRole,
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
