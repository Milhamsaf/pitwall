import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash/animated_splash_screen.dart';
import 'services/auth_service.dart';
import 'services/firebase_bootstrap.dart';
import 'services/user_preferences_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.initialize();
  await UserPreferencesService.instance.loadLocal();
  if (FirebaseBootstrap.isInitialized &&
      FirebaseAuth.instance.currentUser != null) {
    unawaited(AuthService.instance.restoreSessionProfile());
  }

  // Atur warna status bar & navigation bar HP agar menyatu dengan tema default PitWall
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.background,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Kunci orientasi portrait agar layout kartu balap & nav bar tetap rapi
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const PitWallApp());
}

class PitWallApp extends StatelessWidget {
  const PitWallApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<PitWallPreferences>(
      valueListenable: UserPreferencesService.instance.notifier,
      builder: (context, prefs, _) {
        final palette = AppTheme.paletteFor(prefs.appearance);
        SystemChrome.setSystemUIOverlayStyle(
          SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness:
                palette.isLight ? Brightness.dark : Brightness.light,
            systemNavigationBarColor: palette.background,
            systemNavigationBarIconBrightness:
                palette.isLight ? Brightness.dark : Brightness.light,
          ),
        );

        return MaterialApp(
          title: 'PitWall',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.themeFor(
            prefs.appearance,
            fontFamily: prefs.fontFamily,
          ),
          // Mulai dari Animated Splash Opening -> Onboarding (first-time) / Login / MainShell
          home: const AnimatedSplashScreen(),
        );
      },
    );
  }
}
