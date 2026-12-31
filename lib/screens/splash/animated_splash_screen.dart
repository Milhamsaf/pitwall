import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_bootstrap.dart';
import '../auth/login_screen.dart';
import '../main_shell.dart';
import '../onboarding/onboarding_screen.dart';

/// Broadcast-Grade Native APK Opening Splash PitWall (~2.2 detik, 60fps):
/// - Latar carbon/matte gelap (#05070C) + radial vignette + garis lintasan/telemetri bergerak pelan
/// - Sequence 5 Lampu Start F1/MotoGP di gantry hitam menyala satu per satu dengan glow realistis,
///   jeda singkat, lalu padam serentak (LIGHTS OUT!) memicu kilatan garis kecepatan merah->oranye
/// - Reveal logo PitWall + wordmark PITWALL dengan animasi scale + tracking halus
/// - Tagline "LIVE PADDOCK • F1 & MOTOGP", status dinamis ("Connecting to Paddock..." -> "Lights Out"),
///   loading bar tipis 2px, dan label versi v1.6.5
/// - Tap di mana saja untuk skip; transisi keluar fade + slight zoom tanpa kedip putih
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
  static const _bgSplash = Color(0xFF0E1422);

  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _wordmarkOpacity;
  late final Animation<double> _wordmarkTracking;
  late final Animation<double> _taglineOpacity;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _logoScale = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.10, 0.56, curve: Curves.easeOutExpo),
      ),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.08, 0.36, curve: Curves.easeOut),
      ),
    );

    _wordmarkOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.32, 0.62, curve: Curves.easeOut),
      ),
    );

    _wordmarkTracking = Tween<double>(begin: 6.5, end: 3.2).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.32, 0.68, curve: Curves.easeOutCubic),
      ),
    );

    _taglineOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.54, 0.82, curve: Curves.easeOut),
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
    if (_navigated) return;
    _navigated = true;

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
        opaque: true,
        barrierColor: _bgSplash,
        transitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (_, _, _) => target,
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.97, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  /// Sequence 5 Lampu Start ala siaran resmi F1/MotoGP:
  /// - `0.08..0.44`: lampu 1..5 menyala merah satu per satu
  /// - `0.44..0.58`: jeda dramatis 5 lampu penuh menyala
  /// - `>= 0.58`: LIGHTS OUT (padam serentak!)
  bool _isStartLightOn(int index, double t) {
    if (t >= 0.58) return false;
    final threshold = 0.08 + index * 0.082;
    return t >= threshold;
  }

  String _statusText(double t) {
    if (t >= 0.58) return 'LIGHTS OUT';
    if (t >= 0.42) return 'Formation Grid Ready...';
    return 'Connecting to Paddock...';
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _bgSplash,
        body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _navigateNext,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;
            final isLightsOut = t >= 0.58;
            final streakT = ((t - 0.58) / 0.22).clamp(0.0, 1.0);
            final lightsOutFlash = (t >= 0.58 && t <= 0.76)
                ? (1.0 - ((t - 0.58) / 0.18)).clamp(0.0, 1.0)
                : 0.0;

            return Stack(
              fit: StackFit.expand,
              children: [
                // 1. Slow-Moving Telemetry / Track Lines + Lights-Out Speed Streak
                CustomPaint(
                  painter: _BroadcastSplashPainter(
                    progress: t,
                    streakProgress: streakT,
                  ),
                ),

                // 2. Subtle Radial Vignette + Soft Red-Orange Ambient Glow
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 0.92,
                        colors: [
                          AppColors.f1Red.withValues(
                            alpha: 0.12 + lightsOutFlash * 0.16,
                          ),
                          AppColors.motoGpOrange.withValues(
                            alpha: 0.05 + lightsOutFlash * 0.07,
                          ),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.55),
                        ],
                        stops: const [0.0, 0.28, 0.62, 1.0],
                      ),
                    ),
                  ),
                ),

                // 3. Center Broadcast Composition
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Minimal Black 5-Light Start Gantry
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0C1018),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.09),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.6),
                                blurRadius: 14,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(5, (i) {
                              final isOn = _isStartLightOn(i, t);
                              return Container(
                                width: 11,
                                height: 11,
                                margin: EdgeInsets.only(right: i == 4 ? 0 : 10),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isOn
                                      ? const Color(0xFFFF1E1E)
                                      : const Color(0xFF1A202E),
                                  border: Border.all(
                                    color: isOn
                                        ? const Color(0xFFFF8A8A)
                                        : Colors.white.withValues(alpha: 0.06),
                                    width: 0.8,
                                  ),
                                  boxShadow: isOn
                                      ? [
                                          BoxShadow(
                                            color: AppColors.f1Red
                                                .withValues(alpha: 0.92),
                                            blurRadius: 12,
                                            spreadRadius: 1.5,
                                          ),
                                          BoxShadow(
                                            color: AppColors.f1Red
                                                .withValues(alpha: 0.45),
                                            blurRadius: 22,
                                            spreadRadius: 3,
                                          ),
                                        ]
                                      : null,
                                ),
                              );
                            }),
                          ),
                        ),

                        const SizedBox(height: 26),

                        // PitWall Logo in Premium Squircle Container (Seamless with #0E1422)
                        FadeTransition(
                          opacity: _logoOpacity,
                          child: ScaleTransition(
                            scale: _logoScale,
                            child: Container(
                              width: 152,
                              height: 152,
                              decoration: BoxDecoration(
                                color: _bgSplash,
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.08),
                                  width: 1.0,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.f1Red.withValues(
                                      alpha: 0.18 + lightsOutFlash * 0.14,
                                    ),
                                    blurRadius: 34,
                                    spreadRadius: 2,
                                    offset: const Offset(-6, 6),
                                  ),
                                  BoxShadow(
                                    color: AppColors.motoGpOrange.withValues(
                                      alpha: 0.14 + lightsOutFlash * 0.10,
                                    ),
                                    blurRadius: 34,
                                    spreadRadius: 1,
                                    offset: const Offset(6, -4),
                                  ),
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.45),
                                    blurRadius: 22,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(27),
                                child: Image.asset(
                                  'assets/branding/pitwall_icon.png',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Wordmark PITWALL with Animated Tracking + Fade
                        FadeTransition(
                          opacity: _wordmarkOpacity,
                          child: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: 'PIT',
                                  style: GoogleFonts.rajdhani(
                                    color: Colors.white,
                                    fontSize: 39,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: _wordmarkTracking.value,
                                    height: 1.0,
                                  ),
                                ),
                                TextSpan(
                                  text: 'WALL',
                                  style: GoogleFonts.rajdhani(
                                    color: AppColors.f1Red,
                                    fontSize: 39,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: _wordmarkTracking.value,
                                    height: 1.0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Tagline
                        FadeTransition(
                          opacity: _taglineOpacity,
                          child: Text(
                            'LIVE PADDOCK • F1 & MOTOGP',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.telemetrySm(
                              color: AppColors.textSecondary,
                            ).copyWith(
                              letterSpacing: 2.0,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 4. Bottom Dynamic Status + Thin 2px Progress Bar + Version v1.6.5
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(32, 0, 32, 22),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _statusText(t),
                            style: AppTextStyles.telemetrySm(
                              color: isLightsOut
                                  ? AppColors.motoGpOrange
                                  : AppColors.textSecondary,
                            ).copyWith(
                              fontSize: 10,
                              fontWeight: isLightsOut
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              letterSpacing: isLightsOut ? 2.2 : 0.8,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 220),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                height: 2,
                                color: Colors.white.withValues(alpha: 0.08),
                                alignment: Alignment.centerLeft,
                                child: FractionallySizedBox(
                                  widthFactor: t.clamp(0.0, 1.0),
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.f1Red,
                                          AppColors.motoGpOrange,
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'v1.6.5',
                            style: AppTextStyles.telemetrySm(
                              color: AppColors.textMuted,
                            ).copyWith(
                              fontSize: 10,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      ),
    );
  }
}

class _BroadcastSplashPainter extends CustomPainter {
  final double progress;
  final double streakProgress;

  const _BroadcastSplashPainter({
    required this.progress,
    required this.streakProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Subtle Telemetry Grid + Slowly Drifting Track Lines
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.024)
      ..strokeWidth = 0.8;

    const step = 46.0;
    final driftY = (progress * step) % step;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = -step + driftY; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Subtle slow diagonal track lines
    final trackLinePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.03)
      ..strokeWidth = 1.1;
    final shift = progress * size.width * 0.25;
    for (var i = 0; i < 4; i++) {
      final y = size.height * (0.20 + i * 0.20);
      final x = ((i * 110.0) + shift) % (size.width + 140) - 140;
      canvas.drawLine(Offset(x, y), Offset(x + 140, y - 18), trackLinePaint);
    }

    // 2. Lights-Out Red -> Orange Speed Streak Sweep
    if (streakProgress > 0.0 && streakProgress < 1.0) {
      final alpha = (1.0 - streakProgress).clamp(0.0, 1.0);
      final sweepX = -size.width * 0.35 + streakProgress * (size.width * 1.75);
      final streakWidth = size.width * 0.46;
      final centerY = size.height * 0.46;

      final mainRect = Rect.fromLTWH(
        sweepX - streakWidth,
        centerY - 2.0,
        streakWidth,
        3.2,
      );
      final mainPaint = Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            AppColors.f1Red.withValues(alpha: 0.72 * alpha),
            AppColors.motoGpOrange.withValues(alpha: 0.95 * alpha),
            Colors.transparent,
          ],
        ).createShader(mainRect);
      canvas.drawRect(mainRect, mainPaint);

      final subRect = Rect.fromLTWH(
        sweepX - streakWidth * 0.82,
        centerY + 15.0,
        streakWidth * 0.72,
        1.6,
      );
      final subPaint = Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            AppColors.motoGpOrange.withValues(alpha: 0.48 * alpha),
            Colors.transparent,
          ],
        ).createShader(subRect);
      canvas.drawRect(subRect, subPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BroadcastSplashPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.streakProgress != streakProgress;
}
