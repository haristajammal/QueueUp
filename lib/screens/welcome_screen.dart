import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/custom_button.dart';
import 'login_screen.dart';
import 'role_selection_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colors.surface,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              const Spacer(),

              Image.asset(
                'assets/app_icon.png',
                width: 215,
                height: 215,
                fit: BoxFit.contain,
              ),

              SizedBox(height: 10),

              Text(
                'QueueUp',
                textAlign: TextAlign.center,

                style: AppTextStyles.heading.copyWith(
                  fontSize: 32,
                  color: colors.onSurface,
                ),
              ),

              SizedBox(height: 25),

              Text(
                'Smart Queue Management System',
                textAlign: TextAlign.center,

                style: AppTextStyles.body.copyWith(
                  fontSize: 20,
                  color: colors.onSurface,
                ),
              ),

              SizedBox(height: 20),

              Text(
                'Skip the waiting. Manage your time better. '
                'Join queues and track your turn easily.',
                textAlign: TextAlign.center,
                style: AppTextStyles.caption.copyWith(
                  fontSize: 14,
                  color: colors.onSurfaceVariant,
                ),
              ),

              const Spacer(),

              CustomButton(
                text: 'Get Started',
                icon: Icons.arrow_forward,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const RoleSelectionScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 15),

              OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                },

                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                  foregroundColor: colors.primary,
                  side: BorderSide(color: colors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),

                child: const Text('Already have an account? Login'),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
