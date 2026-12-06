import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/custom_button.dart';
import 'role_selection_screen.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import 'customer/customer_dashboard.dart';
import 'provider/provider_dashboard.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool hidePassword = true;

  final AuthService _authService = AuthService();
  bool isLoading = false;
  final UserService _userService = UserService();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();

    super.dispose();
  }



  Future<void> loginUser() async {
    // Step 1: Check empty fields
    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter email and password'),
        ),
      );
      return;
    }

    // Step 2: Validate email
    if (!emailController.text.trim().contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid email address'),
        ),
      );
      return;
    }

    // Step 3: Start loading
    setState(() {
      isLoading = true;
    });

    try {
      // Step 4: Login with Firebase
      final user = await _authService.loginUser(
        emailController.text.trim(),
        passwordController.text,
      );

      if (user == null) {
        throw Exception('Login failed. Please try again.');
      }

      // Step 5: Get user role from Firestore
      final role = await _userService.getUserRole(user.uid);

      if (!mounted) return;

      // Step 6: Navigate according to role
      if (role == 'customer') {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => CustomerDashboard(),
          ),
              (route) => false,
        );
      } else if (role == 'provider') {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => ProviderDashboard(),
          ),
              (route) => false,
        );
      } else {
        throw Exception('User role not found. Please contact support.');
      }

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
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
      appBar: AppBar(title: const Text('Login')),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const SizedBox(height: 35),

            Center(
              child: Container(
                height: 85,
                width: 85,

                decoration: BoxDecoration(
                  color: AppColors.lightBlue,
                  borderRadius: BorderRadius.circular(25),
                ),

                child: const Icon(
                  Icons.confirmation_number_outlined,
                  size: 45,
                  color: AppColors.primary,
                ),
              ),
            ),

            const SizedBox(height: 30),

            const Text('Welcome Back!', style: AppTextStyles.heading),

            const SizedBox(height: 10),

            const Text(
              'Login to continue using QueueUp.',
              style: AppTextStyles.body,
            ),

            const SizedBox(height: 35),

            const Text('Email Address'),

            const SizedBox(height: 8),

            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,

              decoration: const InputDecoration(
                hintText: 'Enter your email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),

            const SizedBox(height: 20),

            const Text('Password'),

            const SizedBox(height: 8),

            TextField(
              controller: passwordController,
              obscureText: hidePassword,

              decoration: InputDecoration(
                hintText: 'Enter your password',
                prefixIcon: const Icon(Icons.lock_outline),

                suffixIcon: IconButton(
                  icon: Icon(
                    hidePassword ? Icons.visibility_off : Icons.visibility,
                  ),

                  onPressed: () {
                    setState(() {
                      hidePassword = !hidePassword;
                    });
                  },
                ),
              ),
            ),

            const SizedBox(height: 30),

            CustomButton(
              text: 'Login',
              icon: Icons.login,
              isLoading: isLoading,
              onPressed: loginUser,
            ),

            const SizedBox(height: 20),

            Center(
              child: TextButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const RoleSelectionScreen(),
                    ),
                  );
                },

                child: const Text("Don't have an account? Register"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
