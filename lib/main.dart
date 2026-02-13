import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/utils/logger.dart';
import 'presentation/providers/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for local storage
  try {
    await Hive.initFlutter();
    appLogger.i('Hive initialized successfully');
  } catch (e) {
    appLogger.e('Error initializing Hive: $e');
  }

  // Note: Firebase will be initialized after adding firebase_options.dart
  // Uncomment this after running `flutterfire configure`:
  // await Firebase.initializeApp(
  //   options: DefaultFirebaseOptions.currentPlatform,
  // );

  // Initialize notifications (after Firebase is configured)
  // try {
  //   await NotificationService().initialize();
  //   appLogger.i('Notifications initialized');
  // } catch (e) {
  //   appLogger.e('Error initializing notifications: $e');
  // }

  runApp(const ProviderScope(child: EconomizaBRApp()));
}

class EconomizaBRApp extends ConsumerWidget {
  const EconomizaBRApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeProvider);

    return MaterialApp.router(
      title: 'EconomizaBR',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
