import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_routes.dart';
import 'core/app_theme.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/history_provider.dart';
import 'providers/product_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/alternative_screen.dart';
import 'screens/analysis_screen.dart';
import 'screens/auth_gate.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'screens/new_password_screen.dart';
import 'screens/not_found_screen.dart';
import 'screens/password_updated_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/results_screen.dart';
import 'screens/scan_screen.dart';
import 'screens/scorecard_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/verify_reset_code_screen.dart';
import 'screens/welcome_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const EcoSearchApp());
}

class EcoSearchApp extends StatelessWidget {
  const EcoSearchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProxyProvider<AuthProvider, FavoritesProvider>(
          create: (_) => FavoritesProvider(),
          update: (_, auth, favorites) =>
              (favorites ?? FavoritesProvider())..updateUser(auth.uid),
        ),
        ChangeNotifierProxyProvider<AuthProvider, HistoryProvider>(
          create: (_) => HistoryProvider(),
          update: (_, auth, history) =>
              (history ?? HistoryProvider())..updateUser(auth.uid),
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            title: 'EcoSearch',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settings.themeMode,
            home: const AuthGate(),
            routes: {
              AppRoutes.login: (context) => const LoginScreen(),
              AppRoutes.signup: (context) => const SignUpScreen(),
              AppRoutes.forgotPassword: (context) =>
                  const ForgotPasswordScreen(),
              AppRoutes.verifyResetCode: (context) =>
                  const VerifyResetCodeScreen(),
              AppRoutes.newPassword: (context) => const NewPasswordScreen(),
              AppRoutes.passwordUpdated: (context) =>
                  const PasswordUpdatedScreen(),
              AppRoutes.home: (context) => const HomeShell(),
              AppRoutes.results: (context) => const ResultsScreen(),
              AppRoutes.scan: (context) => const ScanScreen(),
              AppRoutes.notFound: (context) => const NotFoundScreen(),
              AppRoutes.analysis: (context) => const AnalysisScreen(),
              AppRoutes.scorecard: (context) => const ScorecardScreen(),
              AppRoutes.alternative: (context) => const AlternativeScreen(),
              AppRoutes.profile: (context) => const ProfileScreen(),
              AppRoutes.settings: (context) => const SettingsScreen(),
            },
            onUnknownRoute: (_) => MaterialPageRoute(
              builder: (_) => const WelcomeScreen(),
            ),
          );
        },
      ),
    );
  }
}
