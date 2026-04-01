import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/providers/service_providers.dart';
import 'services/notification_service.dart';
import 'viewmodels/settings_viewmodel.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Force portrait mode
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize notifications
  await NotificationService().initialize();

  runApp(
    const ProviderScope(
      child: NexTalkApp(),
    ),
  );
}

class NexTalkApp extends ConsumerWidget {
  const NexTalkApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    // Update online status when auth state changes
    ref.listen(authStateProvider, (prev, next) {
      next.whenData((user) async {
        if (user != null) {
          final firestore = ref.read(firestoreServiceProvider);
          await firestore.setOnlineStatus(user.uid, true);

          // Save FCM token
          final notifService = ref.read(notificationServiceProvider);
          final token = await notifService.getToken();
          if (token != null) {
            await firestore.updateFcmToken(user.uid, token);
          }

          // Listen for token refresh
          notifService.onTokenRefresh.listen((token) {
            firestore.updateFcmToken(user.uid, token);
          });
        }
      });
    });

    return MaterialApp.router(
      title: 'NexTalk',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(settingsViewModelProvider).themeMode,
      routerConfig: router,
    );
  }
}
