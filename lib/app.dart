import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/app_state.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_typography.dart';
import 'screens/auth_screens.dart';
import 'screens/main_screens.dart';
import 'screens/onboarding_screens.dart';
import 'screens/profile_screens.dart';
import 'screens/results_screens.dart';
import 'services/auth_service.dart';
import 'services/scan_service.dart';

class SagingApp extends StatelessWidget {
  const SagingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => AppState()),
        ChangeNotifierProvider(create: (_) => ScanService()),
      ],
      child: MaterialApp(
        title: 'SagingAI',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: AppColors.paper,
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.gEmerald, surface: AppColors.paper),
          textTheme: TextTheme(
            bodyMedium: AppTypography.poppins(),
            titleLarge: AppTypography.poppins(weight: FontWeight.w700),
          ),
        ),
        home: const _AppShell(),
      ),
    );
  }
}

class _AppShell extends StatelessWidget {
  const _AppShell();

  @override
  Widget build(BuildContext context) {
    final screen = context.watch<AppState>().screen;

    final darkUi = screen == 'capture' || screen == 'quality-warn' || screen == 'analyzing' || screen == 'splash';
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: darkUi ? Brightness.light : Brightness.dark,
        statusBarBrightness: darkUi ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: AppColors.paper,
      ),
    );

    return Scaffold(
      backgroundColor: darkUi ? AppColors.gDark : AppColors.paper,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        child: _buildScreen(screen),
      ),
    );
  }

  Widget _buildScreen(String id) {
    return switch (id) {
      'splash' => const SplashScreen(key: ValueKey('splash')),
      'onboarding' => const OnboardingScreen(key: ValueKey('onboarding')),
      'login' => const LoginScreen(key: ValueKey('login')),
      'register' => const RegisterScreen(key: ValueKey('register')),
      'verify-email' => const VerifyEmailScreen(key: ValueKey('verify-email')),
      'dashboard' => const DashboardScreen(key: ValueKey('dashboard')),
      'scan-mode' => const ScanModeScreen(key: ValueKey('scan-mode')),
      'capture' => const CaptureScreen(key: ValueKey('capture')),
      'quality-warn' => const QualityWarnScreen(key: ValueKey('quality-warn')),
      'analyzing' => const AnalyzingScreen(key: ValueKey('analyzing')),
      'result-disease' => const ResultDiseaseScreen(key: ValueKey('result-disease')),
      'result-ripeness' => const ResultRipenessScreen(key: ValueKey('result-ripeness')),
      'history' => const HistoryScreen(key: ValueKey('history')),
      'banana-info' => const BananaInfoScreen(key: ValueKey('banana-info')),
      'profile' => const ProfileScreen(key: ValueKey('profile')),
      'edit-profile' => const EditProfileScreen(key: ValueKey('edit-profile')),
      'settings' => const SettingsScreen(key: ValueKey('settings')),
      _ => const SplashScreen(key: ValueKey('splash-default')),
    };
  }
}
