import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_bootstrap.dart';
import '../auth/login_screen.dart';
import '../main_shell.dart';
import '../onboarding/onboarding_screen.dart';

/// Cinematic Animated Splash Opening PitWall (~2.2 detik, 60fps):
/// - Speed lines tipis bergerak di latar Deep Midnight Navy
/// - 5 Lampu Start F1/MotoGP menyala berurutan cepat lalu padam (Lights Out!)
/// - Logo `assets/branding/pitwall_icon.png` muncul dengan scale + fade (easeOutExpo),
///   soft neon glow merah-oranye, dan shimmer sweep
/// - Subjudul "F1 & MOTOGP TELEMETRY HUB" fade-in
/// - Transisi keluar smooth fade + slight zoom
class AnimatedSplashScreen extends StatefulWidget {
  final bool replayMode;

  const AnimatedSplashScreen({
    super.key,
    this.replayMode = false,
  });

  @override
  State<AnimatedSplashScreen> createState() => _AnimatedSplashScreenState();
}

class _AnimatedSplashScreenState extends State<AnimatedSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _wordmarkOpacity;
  late final Animation<double> _shimmerProgress;
  late final Animation<double> _taglineOpacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _logoScale = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.12, 0.56, curve: Curves.easeOutExpo),
      ),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.10, 0.38, curve: Curves.easeOut),
      ),
    );

    _wordmarkOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.36, 0.65, curve: Curves.easeOut),
      ),
    );

    _shimmerProgress = Tween<double>(begin: -0.5, end: 1.6).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.58, 0.92, curve: Curves.easeInOut),
      ),
    );

    _taglineOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.62, 0.88, curve: Curves.easeOut),
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _navigateNext();
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _navigateNext() async {
    bool hasSeenOnboarding = false;
    if (!widget.replayMode) {
      try {
        final prefs = await SharedPreferences.getInstance();
        hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;
      } catch (_) {
        hasSeenOnboarding = false;
      }
    }

    if (!mounted) return;

    final Widget target;
    if (widget.replayMode || !hasSeenOnboarding) {
      target = OnboardingScreen(isReplay: widget.replayMode);
    } else {
      final isLoggedIn = FirebaseBootstrap.isInitialized &&
          AuthService.instance.currentUser != null;
      target = isLoggedIn ? const MainShell() : const LoginScreen();
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (_, _, _) => target,
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  /// Menghitung status 5 lampu start:
  /// - `0.06..0.52`: lampu 1..5 menyala berurutan merah terang
  /// - `>= 0.62`: LIGHTS OUT (padam serentak)
  bool _isStartLightOn(int index, double t) {
    if (t >= 0.62) return false; // Lights out!
    final threshold = 0.06 + index * 0.095;
    return t >= threshold;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          final s = _shimmerProgress.value;
          final lightsOutFlash = (t >= 0.62 && t <= 0.74)
              ? (1.0 - ((t - 0.62) / 0.12)).clamp(0.0, 1.0)
              : 0.0;

          return Stack(
            fit: StackFit.expand,
            children: [
              // 1. Subtle Speed Lines Background
              CustomPaint(
                painter: _SpeedLinesPainter(progress: t),
              ),

              // 2. Soft Neon Red-Orange Radial Glow
              Center(
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.f1Red.withValues(
                          alpha: 0.16 + lightsOutFlash * 0.14,
                        ),
                        AppColors.motoGpOrange.withValues(
                          alpha: 0.08 + lightsOutFlash * 0.06,
                        ),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              // 3. Center Logo + 5 Start Lights + Wordmark + Tagline
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 5 F1/MotoGP Start Lights Gantry
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLow.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.border.withValues(alpha: 0.8),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(5, (i) {
                          final isOn = _isStartLightOn(i, t);
                          return Container(
                            width: 11,
                            height: 11,
                            margin: EdgeInsets.only(right: i == 4 ? 0 : 9),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isOn
                                  ? AppColors.f1Red
                                  : AppColors.surfaceHighest,
                              boxShadow: isOn
                                  ? [
                                      BoxShadow(
                                        color: AppColors.f1Red
                                            .withValues(alpha: 0.85),
                                        blurRadius: 10,
                                        spreadRadius: 1.5,
                                      ),
                                    ]
                                  : null,
                            ),
                          );
                        }),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Logo Icon with Scale + Fade + Soft Glow + Shimmer Sweep
                    ShaderMask(
                      blendMode: BlendMode.srcATop,
                      shaderCallback: (bounds) {
                        return LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          stops: [
                            (s - 0.18).clamp(0.0, 1.0),
                            s.clamp(0.0, 1.0),
                            (s + 0.18).clamp(0.0, 1.0),
                          ],
                          colors: [
                            Colors.transparent,
                            Colors.white.withValues(alpha: 0.52),
                            Colors.transparent,
                          ],
                        ).createShader(bounds);
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FadeTransition(
                            opacity: _logoOpacity,
                            child: ScaleTransition(
                              scale: _logoScale,
                              child: Container(
                                width: 118,
                                height: 118,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(28),
                                  border: Border.all(
                                    color: AppColors.f1Red.withValues(
                                      alpha: 0.55,
                                    ),
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.f1Red.withValues(
                                        alpha: 0.28,
                                      ),
                                      blurRadius: 26,
                                      spreadRadius: 1,
                                    ),
                                    BoxShadow(
                                      color: AppColors.motoGpOrange.withValues(
                                        alpha: 0.16,
                                      ),
                                      blurRadius: 34,
                                      offset: const Offset(8, 8),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(26.5),
                                  child: Image.asset(
                                    'assets/branding/pitwall_icon.png',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          FadeTransition(
                            opacity: _wordmarkOpacity,
                            child: RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Pit',
                                    style: GoogleFonts.rajdhani(
                                      color: AppColors.textPrimary,
                                      fontSize: 40,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.0,
                                      height: 1.0,
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'Wall',
                                    style: GoogleFonts.rajdhani(
                                      color: AppColors.f1Red,
                                      fontSize: 40,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.0,
                                      height: 1.0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),
                    FadeTransition(
                      opacity: _taglineOpacity,
                      child: Text(
                        'F1 & MOTOGP TELEMETRY HUB',
                        style: AppTextStyles.telemetrySm(
                          color: AppColors.textSecondary,
                        ).copyWith(letterSpacing: 2.2, fontSize: 10.5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SpeedLinesPainter extends CustomPainter {
  final double progress;
  const _SpeedLinesPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final redLine = Paint()
      ..color = AppColors.f1Red.withValues(alpha: 0.08)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    final orangeLine = Paint()
      ..color = AppColors.motoGpOrange.withValues(alpha: 0.07)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final shift = (progress * size.width * 0.45);
    final lines = [
      (0.18, 120.0, true),
      (0.28, 170.0, false),
      (0.42, 95.0, true),
      (0.58, 150.0, false),
      (0.72, 130.0, true),
      (0.84, 110.0, false),
    ];

    for (var i = 0; i < lines.length; i++) {
      final (yFrac, len, isRed) = lines[i];
      final y = size.height * yFrac;
      final startX = ((i * 97.0) + shift) % (size.width + len) - len;
      canvas.drawLine(
        Offset(startX, y),
        Offset(startX + len, y - 14),
        isRed ? redLine : orangeLine,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SpeedLinesPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
