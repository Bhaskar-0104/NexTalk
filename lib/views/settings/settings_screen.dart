import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../viewmodels/settings_viewmodel.dart';
import '../shared/app_button.dart';


// ── Settings Screen ────────────────────────────────────────────────────────

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final theme = Theme.of(context);

    String getThemeName(ThemeMode mode) {
      switch (mode) {
        case ThemeMode.light:
          return AppStrings.light;
        case ThemeMode.dark:
          return AppStrings.dark;
        case ThemeMode.system:
          return AppStrings.system;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.settings),
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        children: [
          // Profile header
          if (user != null)
            ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              leading: UserAvatar(
                  imageUrl: user.photoUrl, name: user.displayName, radius: 28),
              title: Text(user.displayName, style: theme.textTheme.titleLarge),
              subtitle: Text(user.status,
                  style: theme.textTheme.bodySmall,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(AppRoutes.editProfile),
            ),
          const Divider(),

          // Settings groups
          _SettingsGroup(
            title: 'Account',
            items: [
              _SettingsItem(
                icon: Icons.person_outline_rounded,
                label: AppStrings.account,
                color: AppColors.brandBlue,
                onTap: () => context.push(AppRoutes.editProfile),
              ),
              _SettingsItem(
                icon: Icons.lock_outline_rounded,
                label: AppStrings.privacy,
                color: const Color(0xFF5AC8FA),
                onTap: () => context.push(AppRoutes.privacySettings),
              ),
              _SettingsItem(
                icon: Icons.notifications_outlined,
                label: AppStrings.notifications,
                color: AppColors.brandPink,
                onTap: () => context.push(AppRoutes.notificationSettings),
              ),
            ],
          ),

          _SettingsGroup(
            title: 'General',
            items: [
              _SettingsItem(
                icon: Icons.palette_outlined,
                label: AppStrings.appearance,
                color: const Color(0xFF34C759),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      getThemeName(ref.watch(settingsViewModelProvider).themeMode),
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right_rounded, size: 18),
                  ],
                ),
                onTap: () => context.push(AppRoutes.appearanceSettings),
              ),
              _SettingsItem(
                icon: Icons.help_outline_rounded,
                label: AppStrings.help,
                color: const Color(0xFFFF9500),
              ),
            ],
          ),

          _SettingsGroup(
            title: 'Account Actions',
            items: [
              _SettingsItem(
                icon: Icons.logout_rounded,
                label: AppStrings.signOut,
                color: AppColors.error,
                labelColor: AppColors.error,
                onTap: () {
                  if (user != null) {
                    ref
                        .read(authViewModelProvider.notifier)
                        .signOut(user.uid);
                  }
                },
              ),
            ],
          ),

          const SizedBox(height: 40),
          Center(
            child: Text('NexTalk v1.0.0',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ── Notification Settings ──────────────────────────────────────────────────

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsViewModelProvider);
    final vm = ref.read(settingsViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.notifications),
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          _SettingsGroup(
            title: 'Message Notifications',
            items: [
              _SwitchTile(
                icon: Icons.volume_up_outlined,
                label: AppStrings.notificationSound,
                value: state.notificationSound,
                onChanged: vm.toggleSound,
              ),
              _SwitchTile(
                icon: Icons.vibration_rounded,
                label: AppStrings.vibration,
                value: state.vibration,
                onChanged: vm.toggleVibration,
              ),
              _SwitchTile(
                icon: Icons.lightbulb_outline_rounded,
                label: AppStrings.ledAlert,
                value: state.ledAlert,
                onChanged: vm.toggleLed,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Privacy Settings ───────────────────────────────────────────────────────

class PrivacySettingsScreen extends ConsumerWidget {
  const PrivacySettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsViewModelProvider);
    final vm = ref.read(settingsViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.privacy),
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          _SettingsGroup(
            title: 'Privacy',
            items: [
              _SwitchTile(
                icon: Icons.access_time_rounded,
                label: AppStrings.lastSeen,
                subtitle: 'Show when you were last online',
                value: state.showLastSeen,
                onChanged: vm.toggleLastSeen,
              ),
            ],
          ),
          _SettingsGroup(
            title: 'Blocked',
            items: [
              _SettingsItem(
                icon: Icons.block_rounded,
                label: AppStrings.blockedContacts,
                color: AppColors.error,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Shared Settings Widgets ────────────────────────────────────────────────

class _SettingsGroup extends StatelessWidget {
  final String title;
  final List<Widget> items;

  const _SettingsGroup({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Text(title.toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                  letterSpacing: 1,
                  color: theme.colorScheme.onSurfaceVariant)),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: List.generate(items.length * 2 - 1, (i) {
              if (i.isOdd) {
                return Divider(
                  height: 0,
                  thickness: 0.5,
                  indent: 56,
                  color: theme.colorScheme.outline.withValues(alpha: 0.5),
                );
              }
              return items[i ~/ 2];
            }),
          ),
        ),
      ],
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color? labelColor;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsItem({
    required this.icon,
    required this.label,
    required this.color,
    this.labelColor,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
      title: Text(label,
          style: TextStyle(
              color: labelColor ?? Theme.of(context).colorScheme.onSurface,
              fontSize: 15,
              fontWeight: FontWeight.w500)),
      trailing: trailing ?? const Icon(Icons.chevron_right_rounded, size: 18),
      onTap: onTap,
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final bool value;
  final void Function(bool) onChanged;

  const _SwitchTile({
    required this.icon,
    required this.label,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      secondary: Icon(icon, color: AppColors.brandBlue, size: 22),
      title: Text(label,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
      subtitle: subtitle != null
          ? Text(subtitle!,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12))
          : null,
      value: value,
      onChanged: onChanged,
      activeThumbColor: AppColors.brandBlue,
    );
  }
}

// ── Appearance Settings ───────────────────────────────────────────────────

class AppearanceSettingsScreen extends ConsumerWidget {
  const AppearanceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsViewModelProvider);
    final vm = ref.read(settingsViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appearance),
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          _SettingsGroup(
            title: AppStrings.theme,
            items: [
              _RadioTile<ThemeMode>(
                label: AppStrings.systemDefault,
                value: ThemeMode.system,
                groupValue: state.themeMode,
                onChanged: (mode) {
                  if (mode != null) vm.setThemeMode(mode);
                },
              ),
              _RadioTile<ThemeMode>(
                label: AppStrings.light,
                value: ThemeMode.light,
                groupValue: state.themeMode,
                onChanged: (mode) {
                  if (mode != null) vm.setThemeMode(mode);
                },
              ),
              _RadioTile<ThemeMode>(
                label: AppStrings.dark,
                value: ThemeMode.dark,
                groupValue: state.themeMode,
                onChanged: (mode) {
                  if (mode != null) vm.setThemeMode(mode);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RadioTile<T> extends StatelessWidget {
  final String label;
  final T value;
  final T groupValue;
  final ValueChanged<T?> onChanged;

  const _RadioTile({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return RadioListTile<T>(
      title: Text(label,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
      value: value,
      groupValue: groupValue,
      onChanged: onChanged,
      activeColor: AppColors.brandBlue,
      controlAffinity: ListTileControlAffinity.trailing,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    );
  }
}

