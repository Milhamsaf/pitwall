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
        final mode = AppTheme.themeModeFor(prefs.appearance);

        return MaterialApp(
          title: 'PitWall',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme(fontFamily: prefs.fontFamily),
          darkTheme: AppTheme.darkThemeFor(fontFamily: prefs.fontFamily),
          themeMode: mode,
          builder: (context, child) {
            final isLight = Theme.of(context).brightness == Brightness.light;
            final overlay = SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness:
                  isLight ? Brightness.dark : Brightness.light,
              statusBarBrightness:
                  isLight ? Brightness.light : Brightness.dark,
              systemNavigationBarColor: isLight
                  ? PitWallPalette.lightPaddock.surface
                  : PitWallPalette.midnightNavy.surfaceLow,
              systemNavigationBarIconBrightness:
                  isLight ? Brightness.dark : Brightness.light,
            );
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: overlay,
              child: child ?? const SizedBox.shrink(),
            );
          },
          // Mulai dari Animated Splash Opening -> Onboarding (first-time) / Login / MainShell
          home: const AnimatedSplashScreen(),
        );
      },
    );
  }
}
