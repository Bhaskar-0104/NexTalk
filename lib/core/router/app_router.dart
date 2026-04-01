import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../views/auth/welcome_screen.dart';
import '../../views/auth/sign_in_screen.dart';
import '../../views/auth/register_screen.dart';
import '../../views/auth/forgot_password_screen.dart';
import '../../views/auth/verify_email_screen.dart';
import '../../views/home/home_screen.dart';
import '../../views/chat/chat_screen.dart';
import '../../views/chat/new_chat_screen.dart';
import '../../views/profile/profile_screen.dart';
import '../../views/search/search_screen.dart';
import '../../views/settings/settings_screen.dart';
import '../providers/service_providers.dart';


// ── Route Names (constants) ────────────────────────────────────────────────
class AppRoutes {
  static const welcome = '/welcome';
  static const signIn = '/sign-in';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const verifyEmail = '/verify-email';
  static const home = '/home';
  static const chat = '/chat/:chatId';
  static const newChat = '/new-chat';
  static const search = '/search';
  static const editProfile = '/profile/edit';
  static const contactInfo = '/contact/:uid';
  static const settings = '/settings';
  static const notificationSettings = '/settings/notifications';
  static const privacySettings = '/settings/privacy';
  static const appearanceSettings = '/settings/appearance';

  static String chatPath(String chatId) => '/chat/$chatId';
  static String contactPath(String uid) => '/contact/$uid';
}

// ── Router Provider ────────────────────────────────────────────────────────

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.welcome,
    redirect: (context, state) {
      final isLoading = authState.isLoading;
      if (isLoading) return null;

      final user = authState.valueOrNull;
      final isAuthenticated = user != null;
      final goingToAuth = state.matchedLocation == AppRoutes.welcome ||
          state.matchedLocation == AppRoutes.signIn ||
          state.matchedLocation == AppRoutes.register ||
          state.matchedLocation == AppRoutes.forgotPassword ||
          state.matchedLocation == AppRoutes.verifyEmail;

      if (isAuthenticated) {
        if (!user.emailVerified && user.providerData.first.providerId == 'password') {
          if (state.matchedLocation != AppRoutes.verifyEmail) {
            return AppRoutes.verifyEmail;
          }
          return null;
        }
        if (goingToAuth) return AppRoutes.home;
      } else {
        if (!goingToAuth) return AppRoutes.welcome;
      }
      return null;
    },
    routes: [
      // ── Auth ──
      GoRoute(
        path: AppRoutes.welcome,
        builder: (_, __) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (_, __) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (_, __) => const VerifyEmailScreen(),
      ),

      // ── Main App ──
      GoRoute(
        path: AppRoutes.home,
        builder: (_, __) => const HomeScreen(),
      ),
      GoRoute(
        path: '/chat/:chatId',
        builder: (_, state) {
          final chatId = state.pathParameters['chatId']!;
          final otherUid = state.uri.queryParameters['otherUid'] ?? '';
          return ChatScreen(chatId: chatId, otherUid: otherUid);
        },
      ),
      GoRoute(
        path: AppRoutes.newChat,
        builder: (_, __) => const NewChatScreen(),
      ),
      GoRoute(
        path: AppRoutes.search,
        builder: (_, __) => const SearchScreen(),
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (_, __) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/contact/:uid',
        builder: (_, state) =>
            ContactInfoScreen(uid: state.pathParameters['uid']!),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, __) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.notificationSettings,
        builder: (_, __) => const NotificationSettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.privacySettings,
        builder: (_, __) => const PrivacySettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.appearanceSettings,
        builder: (_, __) => const AppearanceSettingsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.error}')),
    ),
  );
});
