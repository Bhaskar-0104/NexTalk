import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../core/providers/service_providers.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/chat_list_viewmodel.dart';
import '../shared/app_button.dart';


// ── Profile Screen ─────────────────────────────────────────────────────────

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final theme = Theme.of(context);

    return userAsync.when(
      data: (user) {
        if (user == null) return const SizedBox.shrink();
        return SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 24),
              // Avatar
              UserAvatar(
                  imageUrl: user.photoUrl,
                  name: user.displayName,
                  radius: 52,
                  showOnline: user.isOnline),
              const SizedBox(height: 16),
              Text(user.displayName,
                  style: theme.textTheme.displaySmall
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(user.email,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 32),

              // Info cards
              _InfoSection(children: [
                _InfoTile(
                  icon: Icons.person_outline_rounded,
                  label: 'About',
                  value: user.status,
                ),
                _InfoTile(
                  icon: Icons.mail_outline_rounded,
                  label: 'Email',
                  value: user.email,
                ),
              ]),
              const SizedBox(height: 16),

              _InfoSection(children: [
                ListTile(
                  leading: const Icon(Icons.settings_outlined,
                      color: AppColors.brandBlue),
                  title: const Text(AppStrings.settings),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(AppRoutes.settings),
                ),
                ListTile(
                  leading: const Icon(Icons.logout_rounded,
                      color: AppColors.error),
                  title: const Text('Sign Out',
                      style: TextStyle(color: AppColors.error)),
                  onTap: () => ref
                      .read(authViewModelProvider.notifier)
                      .signOut(user.uid),
                ),
              ]),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
      loading: () =>
          const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
    );
  }
}

// ── Edit Profile Screen ────────────────────────────────────────────────────

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _statusCtrl = TextEditingController();
  File? _newPhoto;
  bool _initialized = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _statusCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final storage = ref.read(storageServiceProvider);
    final file = await storage.pickImageFromGallery();
    if (file != null) setState(() => _newPhoto = file);
  }

  Future<void> _save(String uid) async {
    final vm = ref.read(profileViewModelProvider.notifier);
    final success = await vm.updateProfile(
      uid: uid,
      displayName: _nameCtrl.text.trim(),
      status: _statusCtrl.text.trim(),
      newPhoto: _newPhoto,
    );
    if (success && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final state = ref.watch(profileViewModelProvider);
    final theme = Theme.of(context);

    if (user != null && !_initialized) {
      _nameCtrl.text = user.displayName;
      _statusCtrl.text = user.status;
      _initialized = true;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.editProfile),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: state.isLoading || user == null
                ? null
                : () => _save(user.uid),
            child: state.isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Save',
                    style: TextStyle(color: AppColors.brandBlue,
                        fontWeight: FontWeight.w700, fontSize: 16)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Photo
            GestureDetector(
              onTap: _pickPhoto,
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 52,
                    backgroundImage: _newPhoto != null
                        ? FileImage(_newPhoto!) as ImageProvider
                        : (user?.photoUrl != null
                            ? NetworkImage(user!.photoUrl!)
                            : null),
                    backgroundColor: theme.colorScheme.surface,
                    child: _newPhoto == null && user?.photoUrl == null
                        ? Text(user?.initials ?? '?',
                            style: const TextStyle(
                                fontSize: 28, color: AppColors.brandBlue,
                                fontWeight: FontWeight.w700))
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                          color: AppColors.brandBlue,
                          shape: BoxShape.circle),
                      child: const Icon(Icons.camera_alt_rounded,
                          color: Colors.white, size: 16),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _pickPhoto,
              child: const Text('Change Photo',
                  style: TextStyle(color: AppColors.brandBlue)),
            ),
            const SizedBox(height: 28),

            // Name
            _FormLabel(label: AppStrings.displayName),
            const SizedBox(height: 8),
            AppTextField(
              hint: 'Your display name',
              controller: _nameCtrl,
              prefixIcon: Icons.person_outline_rounded,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 20),

            // Status
            _FormLabel(label: AppStrings.statusMessage),
            const SizedBox(height: 8),
            AppTextField(
              hint: 'Your status',
              controller: _statusCtrl,
              prefixIcon: Icons.info_outline_rounded,
            ),

            if (state.error != null) ...[
              const SizedBox(height: 16),
              ErrorBanner(message: state.error!),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Contact Info Screen ────────────────────────────────────────────────────

class ContactInfoScreen extends ConsumerWidget {
  final String uid;
  const ContactInfoScreen({super.key, required this.uid});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(otherUserProvider(uid));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.contactInfo),
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          onPressed: () => context.pop(),
        ),
      ),
      body: userAsync.when(
        data: (user) {
          if (user == null) return const Center(child: Text('User not found'));
          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 24),
                UserAvatar(
                    imageUrl: user.photoUrl,
                    name: user.displayName,
                    radius: 52,
                    showOnline: user.isOnline),
                const SizedBox(height: 16),
                Text(user.displayName,
                    style: theme.textTheme.displaySmall
                        ?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(user.email,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 20),

                // Action buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _ActionButton(
                      icon: Icons.message_rounded,
                      label: 'Message',
                      color: AppColors.brandBlue,
                      onTap: () {
                        // Navigate to chat
                        context.pop();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                _InfoSection(children: [
                  _InfoTile(
                      icon: Icons.info_outline_rounded,
                      label: 'About',
                      value: user.status),
                  _InfoTile(
                      icon: Icons.mail_outline_rounded,
                      label: 'Email',
                      value: user.email),
                  _InfoTile(
                      icon: Icons.circle,
                      label: 'Status',
                      value: user.isOnline ? 'Online' : 'Offline',
                      valueColor: user.isOnline
                          ? AppColors.onlineGreen
                          : theme.colorScheme.onSurfaceVariant),
                ]),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
      ),
    );
  }
}

// ── Shared Widgets ─────────────────────────────────────────────────────────

class _InfoSection extends StatelessWidget {
  final List<Widget> children;
  const _InfoSection({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: children),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: AppColors.brandBlue, size: 22),
      title: Text(label,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      subtitle: Text(value,
          style: theme.textTheme.bodyMedium?.copyWith(color: valueColor)),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 6),
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _FormLabel extends StatelessWidget {
  final String label;
  const _FormLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(label, style: Theme.of(context).textTheme.labelMedium),
    );
  }
}
