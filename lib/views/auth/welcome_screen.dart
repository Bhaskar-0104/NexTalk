import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../shared/app_button.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(flex: 2),

              // ── Illustration ──────────────────────────────────────────────
              Hero(
                tag: 'app_logo',
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        AppColors.brandBlue.withValues(alpha: 0.2),
                        AppColors.brandPink.withValues(alpha: 0.15),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(
                          Icons.chat_rounded,
                          size: 80,
                          color: AppColors.brandBlue,
                        ),
                        Positioned(
                          right: 35,
                          top: 35,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              color: AppColors.brandPink,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.chat_bubble,
                                color: Colors.white, size: 18),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // ── Title ─────────────────────────────────────────────────────
              Text(
                AppStrings.welcomeTitle,
                style: theme.textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 12),

              Text(
                AppStrings.appTagline,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),

              const Spacer(flex: 3),

              // ── Create Account Button ─────────────────────────────────────
              AppButton(
                label: AppStrings.createAccount,
                icon: Icons.arrow_forward_rounded,
                onPressed: () => context.push(AppRoutes.register),
              ),

              const SizedBox(height: 12),

              // ── Sign In Button ────────────────────────────────────────────
              OutlinedButton(
                onPressed: () => context.push(AppRoutes.signIn),
                child: Text(
                  AppStrings.signIn,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // ── Or continue with ──────────────────────────────────────────
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      AppStrings.orContinueWith,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),

              const SizedBox(height: 20),

              // ── Google Button ─────────────────────────────────────────────
              _GoogleSignInButton(ref: ref),

              const SizedBox(height: 32),

              // ── Terms ─────────────────────────────────────────────────────
              Text.rich(
                TextSpan(
                  text: AppStrings.termsText,
                  style: theme.textTheme.bodySmall,
                  children: const [
                    TextSpan(
                      text: AppStrings.termsOfService,
                      style: TextStyle(
                          color: AppColors.brandBlue,
                          fontWeight: FontWeight.w500),
                    ),
                    TextSpan(text: ' and '),
                    TextSpan(
                      text: AppStrings.privacyPolicy,
                      style: TextStyle(
                          color: AppColors.brandBlue,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoogleSignInButton extends ConsumerWidget {
  final WidgetRef ref;
  const _GoogleSignInButton({required this.ref});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(authViewModelProvider).isLoading;
    final theme = Theme.of(context);

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton(
        onPressed: isLoading
            ? null
            : () async {
                final vm = ref.read(authViewModelProvider.notifier);
                await vm.signInWithGoogle();
              },
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: theme.colorScheme.outline),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Google G logo using text
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Center(
                child: Text(
                  'G',
                  style: TextStyle(
                    color: Color(0xFF4285F4),
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              AppStrings.continueWithGoogle,
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w500,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
