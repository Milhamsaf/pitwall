import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_strings.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_bootstrap.dart';
import '../../services/otp_service.dart';
import '../../services/user_preferences_service.dart';
import '../../widgets/driver_portrait.dart';
import '../main_shell.dart';
import 'forgot_password_screen.dart';
import 'otp_verification_screen.dart';

class _PaddockQuote {
  final String quote;
  final String author;
  final String series; // 'F1' | 'MOTOGP'
  final String wikiTitle;

  const _PaddockQuote({
    required this.quote,
    required this.author,
    required this.series,
    required this.wikiTitle,
  });
}

class LoginScreen extends StatefulWidget {
  final bool initialSignUp;

  const LoginScreen({
    super.key,
    this.initialSignUp = false,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const List<_PaddockQuote> _quotes = [
    _PaddockQuote(
      quote:
          'If you no longer go for a gap that exists, you are no longer a racing driver.',
      author: 'Ayrton Senna',
      series: 'F1',
      wikiTitle: 'Ayrton_Senna',
    ),
    _PaddockQuote(
      quote:
          'Still I Rise. Never give up on your dreams, no matter how hard the track gets.',
      author: 'Lewis Hamilton',
      series: 'F1',
      wikiTitle: 'Lewis_Hamilton',
    ),
    _PaddockQuote(
      quote: 'When you stop pushing the limit, you stop growing.',
      author: 'Max Verstappen',
      series: 'F1',
      wikiTitle: 'Max_Verstappen',
    ),
    _PaddockQuote(
      quote:
          'Riding a race bike is an art — a thing that you do because you feel something inside.',
      author: 'Valentino Rossi',
      series: 'MOTOGP',
      wikiTitle: 'Valentino_Rossi',
    ),
    _PaddockQuote(
      quote:
          'If you have doubts, you are already slow. Trust your instinct and attack.',
      author: 'Marc Márquez',
      series: 'MOTOGP',
      wikiTitle: 'Marc_Márquez',
    ),
    _PaddockQuote(
      quote:
          'A wise man can learn more from a foolish defeat than from a lucky victory.',
      author: 'Niki Lauda',
      series: 'F1',
      wikiTitle: 'Niki_Lauda',
    ),
    _PaddockQuote(
      quote: 'You have to believe in yourself when no one else does.',
      author: 'Francesco Bagnaia',
      series: 'MOTOGP',
      wikiTitle: 'Francesco_Bagnaia',
    ),
    _PaddockQuote(
      quote: 'The limit is only there until someone breaks it.',
      author: 'Michael Schumacher',
      series: 'F1',
      wikiTitle: 'Michael_Schumacher',
    ),
  ];

  late bool _isSignUpMode;
  late int _quoteIndex;

  final _usernameController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;
  String? _inlineError;

  @override
  void initState() {
    super.initState();
    _isSignUpMode = widget.initialSignUp;
    _quoteIndex = Random().nextInt(_quotes.length);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _nextQuote() {
    setState(() {
      _quoteIndex = (_quoteIndex + 1) % _quotes.length;
    });
  }

  int _passwordStrengthLevel(String pw) {
    if (pw.isEmpty) return 0;
    var score = 0;
    if (pw.length >= 6) score++;
    if (pw.length >= 8 && RegExp(r'[A-Z0-9]').hasMatch(pw)) score++;
    if (pw.length >= 10 && RegExp(r'[^A-Za-z0-9]').hasMatch(pw)) score++;
    return score.clamp(1, 3);
  }

  void _showMessage(String msg) {
    setState(() => _inlineError = msg);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    FocusScope.of(context).unfocus();
    setState(() => _inlineError = null);

    final identifier = _emailController.text.trim();
    final password = _passwordController.text;
    final name = _nameController.text.trim();
    final username = _usernameController.text.trim().toLowerCase();
    final confirm = _confirmPasswordController.text;

    if (_isSignUpMode && name.isEmpty) {
      _showMessage('Nama lengkap wajib diisi.');
      return;
    }
    if (_isSignUpMode && !AuthService.isValidUsername(username)) {
      _showMessage(
        'Username wajib 3–20 karakter (huruf kecil, angka, atau underscore tanpa spasi).',
      );
      return;
    }
    if (_isSignUpMode &&
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(identifier)) {
      _showMessage('Masukkan alamat email yang valid (contoh: nama@email.com).');
      return;
    }
    if (!_isSignUpMode && identifier.isEmpty) {
      _showMessage('Masukkan email atau username Anda.');
      return;
    }
    if (password.length < 6) {
      _showMessage('Password minimal 6 karakter.');
      return;
    }
    if (_isSignUpMode && password != confirm) {
      _showMessage('Konfirmasi password tidak cocok.');
      return;
    }

    if (!FirebaseBootstrap.isInitialized) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainShell()),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      if (_isSignUpMode) {
        final otpResult = await OtpService.instance.sendOtp(
          email: identifier,
          userName: name,
        );
        if (!mounted) return;
        if (!otpResult.success) {
          _showMessage(
            otpResult.errorMessage ?? 'Gagal mengirim kode OTP ke email Anda.',
          );
          return;
        }
        setState(() => _isLoading = false);
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => OtpVerificationScreen(
              name: name,
              username: username,
              email: identifier,
              password: password,
            ),
          ),
        );
        return;
      } else {
        await AuthService.instance.signIn(
          email: identifier,
          password: password,
        );
        final syncErr = UserPreferencesService.instance.lastSyncError;
        if (syncErr != null && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(syncErr),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainShell()),
      );
    } on AuthException catch (e) {
      if (mounted) _showMessage(e.toString());
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        _showMessage('${e.message ?? 'Autentikasi gagal.'} [${e.code}]');
      }
    } on FirebaseException catch (e) {
      if (mounted) {
        _showMessage('${e.message ?? 'Kesalahan Firebase.'} [${e.code}]');
      }
    } catch (e) {
      if (mounted) _showMessage('Gagal memproses permintaan: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final strings =
        AppStrings.of(UserPreferencesService.instance.current.language);
    final quote = _quotes[_quoteIndex];
    final pwStrength = _passwordStrengthLevel(_passwordController.text);

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Hero Header with Brand Icon + Red-Orange Paddock Glow
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: palette.border),
                      boxShadow: palette.cardShadow,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.f1Red.withValues(
                            alpha: palette.isLight ? 0.08 : 0.14,
                          ),
                          palette.surface,
                          AppColors.motoGpOrange.withValues(
                            alpha: palette.isLight ? 0.07 : 0.12,
                          ),
                        ],
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: AppColors.f1Red.withValues(alpha: 0.5),
                              width: 1.3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.f1Red.withValues(alpha: 0.22),
                                blurRadius: 18,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16.5),
                            child: Image.asset(
                              'assets/branding/pitwall_icon.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _isSignUpMode
                              ? strings.joinPaddock
                              : strings.welcomeBack,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.rajdhani(
                            color: palette.textPrimary,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            height: 1.05,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _isSignUpMode
                              ? strings.authSubtitleSignUp
                              : strings.authSubtitleSignIn,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySm(
                            color: palette.textSecondary,
                          ).copyWith(height: 1.4),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 2. Adaptive Auth Card with Segmented Tabs
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: palette.border),
                      boxShadow: palette.cardShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Segmented Tabs: Sign In | Create Account
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: palette.surfaceLow,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: palette.border),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _AuthModeTab(
                                  label: strings.signInTab,
                                  isActive: !_isSignUpMode,
                                  onTap: () => setState(() {
                                    _isSignUpMode = false;
                                    _inlineError = null;
                                  }),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: _AuthModeTab(
                                  label: strings.createAccountTab,
                                  isActive: _isSignUpMode,
                                  onTap: () => setState(() {
                                    _isSignUpMode = true;
                                    _inlineError = null;
                                  }),
                                ),
                              ),
                            ],
                          ),
                        ),

                        if (_inlineError != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.error.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.error.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline_rounded,
                                  color: AppColors.error,
                                  size: 17,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _inlineError!,
                                    style: AppTextStyles.bodySm(
                                      color: palette.textPrimary,
                                    ).copyWith(fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 16),

                        if (_isSignUpMode) ...[
                          _AuthTextField(
                            controller: _usernameController,
                            label: 'Username',
                            hint: 'mis. max_verstappen',
                            icon: Icons.alternate_email_rounded,
                          ),
                          const SizedBox(height: 14),
                          _AuthTextField(
                            controller: _nameController,
                            label: strings.isId ? 'Nama Lengkap' : 'Full Name',
                            hint: 'Alex Pratama',
                            icon: Icons.person_outline_rounded,
                          ),
                          const SizedBox(height: 14),
                        ],

                        _AuthTextField(
                          controller: _emailController,
                          label: _isSignUpMode
                              ? 'Email'
                              : (strings.isId
                                  ? 'Email atau Username'
                                  : 'Email or Username'),
                          hint: _isSignUpMode
                              ? 'you@example.com'
                              : (strings.isId
                                  ? 'you@example.com atau username'
                                  : 'you@example.com or username'),
                          icon: _isSignUpMode
                              ? Icons.mail_outline_rounded
                              : Icons.alternate_email_rounded,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 14),

                        _AuthTextField(
                          controller: _passwordController,
                          label: 'Password',
                          hint: strings.isId
                              ? 'Minimal 6 karakter'
                              : 'Minimum 6 characters',
                          icon: Icons.lock_outline_rounded,
                          obscureText: _obscurePassword,
                          onChanged: (_) {
                            if (_isSignUpMode) setState(() {});
                          },
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: AppColors.textSecondary,
                              size: 19,
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                        ),

                        // Password Strength Indicator (Create Account only)
                        if (_isSignUpMode &&
                            _passwordController.text.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          _PasswordStrengthBar(
                            level: pwStrength,
                            isId: strings.isId,
                          ),
                        ],

                        if (_isSignUpMode) ...[
                          const SizedBox(height: 14),
                          _AuthTextField(
                            controller: _confirmPasswordController,
                            label: strings.isId
                                ? 'Konfirmasi Password'
                                : 'Confirm Password',
                            hint: strings.isId
                                ? 'Ulangi password'
                                : 'Re-enter password',
                            icon: Icons.verified_user_outlined,
                            obscureText: _obscureConfirm,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirm
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: AppColors.textSecondary,
                                size: 19,
                              ),
                              onPressed: () => setState(
                                () => _obscureConfirm = !_obscureConfirm,
                              ),
                            ),
                          ),
                        ] else ...[
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const ForgotPasswordScreen(),
                                  ),
                                );
                              },
                              child: Text(
                                strings.isId
                                    ? 'Lupa Password?'
                                    : 'Forgot Password?',
                                style: AppTextStyles.labelSm(
                                  color: palette.linkAccent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 14),

                        // Primary Submit Pill Button
                        SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handleSubmit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.f1Red,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    _isSignUpMode
                                        ? strings.createAccountTab
                                        : strings.signInTab,
                                    style: AppTextStyles.labelMd(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ).copyWith(fontSize: 14.5),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Switch Prompt Link
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _isSignUpMode
                                  ? strings.haveAccountPrompt
                                  : strings.noAccountPrompt,
                              style: AppTextStyles.bodySm(
                                color: palette.textSecondary,
                              ),
                            ),
                            TextButton(
                              onPressed: () => setState(() {
                                _isSignUpMode = !_isSignUpMode;
                                _inlineError = null;
                              }),
                              child: Text(
                                _isSignUpMode
                                    ? strings.signInTab
                                    : strings.createAccountTab,
                                style: AppTextStyles.labelMd(
                                  color: palette.linkAccent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),

                        // Continue as Guest
                        Center(
                          child: TextButton.icon(
                            onPressed: () {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (_) => const MainShell(),
                                ),
                              );
                            },
                            icon: Icon(
                              Icons.arrow_forward_rounded,
                              size: 15,
                              color: palette.textMuted,
                            ),
                            label: Text(
                              strings.continueAsGuest,
                              style: AppTextStyles.labelSm(
                                color: palette.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 3. Paddock Motivational Quote Card (F1 & MotoGP)
                  _PaddockQuoteCard(
                    quote: quote,
                    headerTitle: strings.paddockQuoteTitle,
                    onRefresh: _nextQuote,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthModeTab extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _AuthModeTab({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
        decoration: BoxDecoration(
          color: isActive ? palette.textPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTextStyles.labelMd(
            color: isActive ? palette.background : palette.textSecondary,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _PasswordStrengthBar extends StatelessWidget {
  final int level; // 1..3
  final bool isId;

  const _PasswordStrengthBar({
    required this.level,
    required this.isId,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final color = level == 1
        ? AppColors.error
        : (level == 2 ? AppColors.metallicGold : AppColors.success);
    final label = level == 1
        ? (isId ? 'Lemah' : 'Weak')
        : (level == 2
            ? (isId ? 'Cukup Kuat' : 'Medium')
            : (isId ? 'Kuat' : 'Strong'));

    return Row(
      children: [
        ...List.generate(3, (i) {
          final filled = i < level;
          return Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsets.only(right: i == 2 ? 8 : 5),
              decoration: BoxDecoration(
                color: filled ? color : palette.surfaceHighest,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          );
        }),
        Text(
          label,
          style: AppTextStyles.telemetrySm(color: color)
              .copyWith(fontSize: 10, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _PaddockQuoteCard extends StatelessWidget {
  final _PaddockQuote quote;
  final String headerTitle;
  final VoidCallback onRefresh;

  const _PaddockQuoteCard({
    required this.quote,
    required this.headerTitle,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final isF1 = quote.series == 'F1';
    final accent = isF1 ? AppColors.f1Red : AppColors.motoGpOrange;

    return Material(
      color: palette.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: palette.border),
      ),
      child: InkWell(
        onTap: onRefresh,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: accent),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 13, 12, 13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                headerTitle,
                                style: AppTextStyles.labelSm(
                                  color: palette.textMuted,
                                  fontWeight: FontWeight.w700,
                                ).copyWith(fontSize: 9.5, letterSpacing: 0.8),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: accent.withValues(alpha: 0.45),
                                  ),
                                ),
                                child: Text(
                                  quote.series,
                                  style: AppTextStyles.labelSm(
                                    color: accent,
                                    fontWeight: FontWeight.w700,
                                  ).copyWith(fontSize: 9),
                                ),
                              ),
                            ],
                          ),
                          Icon(
                            Icons.refresh_rounded,
                            size: 16,
                            color: palette.textSecondary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '"${quote.quote}"',
                        style: AppTextStyles.bodyMd(
                          color: palette.textPrimary.withValues(alpha: 0.94),
                        ).copyWith(
                          fontStyle: FontStyle.italic,
                          height: 1.45,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          DriverPortrait(
                            name: quote.author,
                            wikiTitle: quote.wikiTitle,
                            isF1: isF1,
                            accentColor: accent,
                            size: 36,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '— ${quote.author}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.titleSm(
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final TextInputType keyboardType;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;

  const _AuthTextField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.suffixIcon,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelSm(
            color: palette.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          onChanged: onChanged,
          style: AppTextStyles.bodyMd(color: palette.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyles.bodySm(color: palette.textMuted),
            prefixIcon: Icon(icon, color: palette.textSecondary, size: 19),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: palette.surfaceLow,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: palette.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: palette.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.f1Red, width: 1.4),
            ),
          ),
        ),
      ],
    );
  }
}
