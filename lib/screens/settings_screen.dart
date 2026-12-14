import 'package:flutter/material.dart';

import '../theme/theme_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: colors.surface,
      ),
      body: ValueListenableBuilder<ThemeMode>(
        valueListenable: themeModeNotifier,
        builder: (context, currentMode, _) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Appearance',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Choose how QueueUp looks on this device.',
                style: TextStyle(
                  fontSize: 13,
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Card(
                color: colors.surfaceContainer,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: colors.outlineVariant),
                ),
                child: Column(
                  children: [
                    _buildThemeTile(
                      context: context,
                      title: 'System Default',
                      subtitle: 'Match device theme settings',
                      icon: Icons.brightness_auto_outlined,
                      mode: ThemeMode.system,
                      currentMode: currentMode,
                    ),
                    Divider(height: 1, color: colors.outlineVariant),
                    _buildThemeTile(
                      context: context,
                      title: 'Light Mode',
                      subtitle: 'Always use the light theme',
                      icon: Icons.light_mode_outlined,
                      mode: ThemeMode.light,
                      currentMode: currentMode,
                    ),
                    Divider(height: 1, color: colors.outlineVariant),
                    _buildThemeTile(
                      context: context,
                      title: 'Dark Mode',
                      subtitle: 'Always use the dark theme',
                      icon: Icons.dark_mode_outlined,
                      mode: ThemeMode.dark,
                      currentMode: currentMode,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildThemeTile({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required ThemeMode mode,
    required ThemeMode currentMode,
  }) {
    final colors = Theme.of(context).colorScheme;
    final isSelected = mode == currentMode;

    return ListTile(
      leading: Icon(icon, color: colors.primary),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: colors.onSurface,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: colors.onSurfaceVariant),
      ),
      trailing: isSelected
          ? Icon(Icons.check_circle, color: colors.primary)
          : Icon(Icons.circle_outlined, color: colors.outline),
      onTap: () {
        themeModeNotifier.value = mode;
      },
    );
  }
}