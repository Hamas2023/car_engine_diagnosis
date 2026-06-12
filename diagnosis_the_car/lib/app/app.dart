import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../screens/analyzing/analyzing_screen.dart';
import '../screens/history/history_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/recording/recording_screen.dart';
import '../screens/result/result_screen.dart';
import '../screens/splash/splash_screen.dart';
import 'routes.dart';

class DiagnosisApp extends StatelessWidget {
  const DiagnosisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title:        'Diagnosis The Car',
      debugShowCheckedModeBanner: false,
      theme:        AppTheme.darkTheme,

      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash:    (_) => const SplashScreen(),
        AppRoutes.home:      (_) => const HomeScreen(),
        AppRoutes.recording: (_) => const RecordingScreen(),
        AppRoutes.analyzing: (_) => const AnalyzingScreen(),
        AppRoutes.result:    (_) => const ResultScreen(),
        AppRoutes.history:   (_) => const HistoryScreen(),
      },
    );
  }
}
