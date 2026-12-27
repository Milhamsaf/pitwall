import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/theme/app_theme.dart';
import 'screens/auth/splash_screen.dart';
import 'services/firebase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.initialize();

  // Atur warna status bar & navigation bar HP agar menyatu dengan tema gelap PitWall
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
    return MaterialApp(
      title: 'PitWall',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      // Mulai dari Splash Screen -> Login -> MainShell
      home: const SplashScreen(),
    );
  }
}