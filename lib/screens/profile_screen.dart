import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/user_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _userService = UserService();
  final _nameController = TextEditingController();
  final _businessNameController = TextEditingController();
  final _businessCategoryController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  bool _isSendingVerification = false;
  String _role = 'customer';
  String _email = '';
  bool _emailVerified = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _businessNameController.dispose();
    _businessCategoryController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      await user.reload();
      final refreshedUser = FirebaseAuth.instance.currentUser;
      final doc = await _userService.getUserProfile(user.uid);
      final data = doc.data();

      if (!mounted) return;

      setState(() {
        _email = refreshedUser?.email ?? data?['email'] ?? '';
        _emailVerified = refreshedUser?.emailVerified ?? false;
        _role = (data?['role'] as String?) ?? 'customer';
        _nameController.text = (data?['name'] as String?) ?? '';
        _businessNameController.text =
            (data?['businessName'] as String?) ?? '';
        _businessCategoryController.text =
            (data?['businessCategory'] as String?) ?? '';
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load profile: $e')),
      );
    }
  }

  Future<void> _saveProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Display name cannot be empty')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await _userService.updateUserProfile(
        uid: user.uid,
        name: _nameController.text.trim(),
        businessName:
        _role == 'provider' ? _businessNameController.text.trim() : null,
        businessCategory: _role == 'provider'
            ? _businessCategoryController.text.trim()
            : null,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _sendVerificationEmail() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _isSendingVerification = true);

    try {
      await user.sendEmailVerification();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Verification email sent. Please check your inbox.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not send email: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSendingVerification = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isProvider = _role == 'provider';

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: Text(isProvider ? 'Business Profile' : 'My Profile'),
        backgroundColor: colors.surface,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: colors.primaryContainer,
                child: Icon(
                  isProvider ? Icons.storefront : Icons.person,
                  size: 40,
                  color: colors.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Email & Verification Card
            Card(
              color: colors.surfaceContainer,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: colors.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Email Address',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _email,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: colors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Chip(
                          label: Text(
                            _emailVerified ? 'Verified' : 'Unverified',
                            style: TextStyle(
                              fontSize: 12,
                              color: _emailVerified
                                  ? Colors.green.shade800
                                  : colors.error,
                            ),
                          ),
                          backgroundColor: _emailVerified
                              ? Colors.green.withValues(alpha: 0.12)
                              : colors.error.withValues(alpha: 0.12),
                          side: BorderSide.none,
                        ),
                      ],
                    ),
                    if (!_emailVerified) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _isSendingVerification
                                  ? null
                                  : _sendVerificationEmail,
                              icon: const Icon(
                                  Icons.mark_email_read_outlined),
                              label: Text(_isSendingVerification
                                  ? 'Sending...'
                                  : 'Verify Email'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: 'Refresh verification status',
                            onPressed: _loadProfile,
                            icon: const Icon(Icons.refresh),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 22),

            Text(
              'Display Name',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                hintText: 'Enter your name',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),

            if (isProvider) ...[
              const SizedBox(height: 20),
              Text(
                'Business Name',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _businessNameController,
                decoration: const InputDecoration(
                  hintText: 'Example: City Care Clinic',
                  prefixIcon: Icon(Icons.storefront_outlined),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Business Category',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _businessCategoryController,
                decoration: const InputDecoration(
                  hintText: 'Example: Healthcare / Banking / Salon',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
              ),
            ],

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _saveProfile,
                icon: _isSaving
                    ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(Icons.save_outlined),
                label: Text(_isSaving ? 'Saving...' : 'Save Changes'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}