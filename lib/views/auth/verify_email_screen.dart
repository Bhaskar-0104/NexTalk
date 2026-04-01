import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../viewmodels/auth_viewmodel.dart';

class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  Timer? _timer;
  int _secondsLeft = 60;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startCountdown();
    _startPolling();
  }

  void _startCountdown() {
    setState(() {
      _secondsLeft = 60;
      _canResend = false;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _canResend = true);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _startPolling() {
    Timer.periodic(const Duration(seconds: 3), (t) async {
      if (!mounted) {
        t.cancel();
        return;
      }
      final verified = await ref.read(authViewModelProvider.notifier).checkEmailVerified();
      if (verified && mounted) {
        t.cancel();
        context.go(AppRoutes.home);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _resend() async {
    await ref.read(authViewModelProvider.notifier).resendVerificationEmail();
    _startCountdown();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(authViewModelProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ── Icon ────────────────────────────────────────────────────
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.brandBlue.withValues(alpha: 0.2),
                      AppColors.brandBlue.withValues(alpha: 0.05),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.mark_email_unread_rounded,
                    size: 50, color: AppColors.brandBlue),
              ),
              const SizedBox(height: 32),

              Text(AppStrings.verifyEmailTitle,
                  style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800),
                  textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Text(
                AppStrings.verifyEmailSubtitle,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.6),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // ── Polling indicator ────────────────────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: AppColors.brandBlue),
                    ),
                    const SizedBox(width: 10),
                    Text(AppStrings.checkingVerification,
                        style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontSize: 13)),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // ── Resend ─────────────────────────────────────────────────
              if (_canResend)
                TextButton(
                  onPressed: state.isLoading ? null : _resend,
                  child: const Text(AppStrings.resendEmail,
                      style: TextStyle(
                          color: AppColors.brandBlue, fontWeight: FontWeight.w600)),
                )
              else
                Text(
                  'Resend in ${_secondsLeft}s',
                  style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant, fontSize: 14),
                ),
              const SizedBox(height: 24),

              // ── Sign Out ───────────────────────────────────────────────
              TextButton(
                onPressed: () =>
                    ref.read(authViewModelProvider.notifier).signOut(''),
                child: Text(AppStrings.signOut,
                    style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 14)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
