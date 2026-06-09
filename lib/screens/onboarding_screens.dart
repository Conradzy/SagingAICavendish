import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';
import '../icons/saging_icons.dart';
import '../widgets/decorative_leaf.dart';
import '../widgets/onboarding_art.dart';
import '../widgets/saging_logo.dart';
import '../widgets/saging_widgets.dart';
import '../services/auth_service.dart';
import '../widgets/splash_glass_logo.dart';
import 'auth_screens.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2400), () async {
      if (!mounted) return;
      final auth = context.read<AuthService>();
      final app = context.read<AppState>();
      if (auth.isLoggedIn && auth.isEmailVerified) {
        try {
          app.updateUser(await auth.resolveCurrentProfile());
          await app.bindUser(auth.currentUid);
        } catch (_) {}
      } else {
        app.clearUserSession();
      }
      if (!mounted) return;
      await app.bootstrapFromAuth(
        loggedIn: auth.isLoggedIn,
        emailVerified: auth.isEmailVerified,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ScreenScaffold(
      background: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.gradPrimary),
        child: Stack(
          children: [
            const Positioned(top: -40, right: -60, child: DecorativeLeaf()),
            const Positioned(bottom: -50, left: -70, child: DecorativeLeaf(rotation: 3.14159)),
            Center(
              child: Transform.translate(
                offset: const Offset(0, -30),
                child: FadeUp(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SplashGlassLogo(),
                        const SizedBox(height: 28),
                        const SagingWordmark(fontSize: 42, light: true),
                        const SizedBox(height: 10),
                        Text(
                          'Smart Banana Disease\nand Ripeness Assistant',
                          textAlign: TextAlign.center,
                          style: AppTypography.poppins(
                            size: 15,
                            weight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: 0.92),
                            letterSpacing: 0.1,
                          ),
                        ),
                        const SizedBox(height: 48),
                        const SpinLoader(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 36,
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const IconBolt(size: 14, color: Colors.white),
                          const SizedBox(width: 8),
                          Text(
                            'Powered by On-Device AI',
                            style: AppTypography.poppins(size: 12, weight: FontWeight.w600, color: Colors.white, letterSpacing: 0.3),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int index = 0;

  final _slides = const [
    _Slide('disease', 'Detect Banana Diseases', 'Point your camera at a leaf or fruit. Our AI spots Sigatoka, Panama Wilt, Anthracnose and more — in seconds.'),
    _Slide('ripeness', 'Classify Ripeness Stage', 'From unripe to overripe — know exactly when your bananas are ready to eat, ship, or sell.'),
    _Slide('smart', 'Get Smart Recommendations', 'Confidence scores, severity ratings, and clear next steps. Built for farmers, sellers, and learners.'),
  ];

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final slide = _slides[index];
    final last = index == _slides.length - 1;

    return ScreenScaffold(
      background: AppColors.paper,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.gradSoft),
        child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: List.generate(_slides.length, (i) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.only(right: 6),
                      width: i == index ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        gradient: i == index ? AppColors.gradButton : null,
                        color: i == index ? null : AppColors.gDark.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(100),
                      ),
                    );
                  }),
                ),
                TextButton(
                  onPressed: () => app.go('login'),
                  child: Text('Skip', style: AppTypography.poppins(size: 14, weight: FontWeight.w600, color: AppColors.gDark)),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 8, 28, 0),
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: FadeUp(
                        key: ValueKey(slide.key),
                        child: switch (index) {
                          0 => const OnboardArtDisease(),
                          1 => const OnboardArtRipeness(),
                          _ => const OnboardArtSmart(),
                        },
                      ),
                    ),
                  ),
                  FadeUp(
                    key: ValueKey('${slide.key}-t'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(slide.title, style: AppTypography.display(32, color: AppColors.gDark)),
                        const SizedBox(height: 12),
                        Text(slide.body, style: AppTypography.body(15, height: 1.6)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
            child: Row(
              children: [
                if (index > 0)
                  Material(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: const BorderSide(color: AppColors.gray200, width: 1.5),
                    ),
                    child: InkWell(
                      onTap: () => setState(() => index--),
                      borderRadius: BorderRadius.circular(18),
                      child: const SizedBox(width: 54, height: 54, child: IconBack(size: 22)),
                    ),
                  ),
                if (index > 0) const SizedBox(width: 12),
                Expanded(
                  child: PrimaryButton(
                    onPressed: () => last ? app.go('login') : setState(() => index++),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(last ? 'Get Started' : 'Next'),
                        const SizedBox(width: 8),
                        const IconChev(size: 18, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        ),
      ),
    );
  }
}

class _Slide {
  const _Slide(this.key, this.title, this.body);
  final String key;
  final String title;
  final String body;
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pwd = TextEditingController();
  bool _show = false;

  @override
  void dispose() {
    _email.dispose();
    _pwd.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final auth = context.read<AuthService>();
    final app = context.read<AppState>();
    auth.clearError();
    if (_email.text.trim().isEmpty || _pwd.text.isEmpty) {
      showAuthSnack(context, 'Enter your email and password.', isError: true);
      return;
    }
    try {
      final profile = await auth.login(email: _email.text, password: _pwd.text);
      if (!mounted) return;
      app.updateUser(profile);
      await app.bindUser(auth.currentUid);
      app.go('dashboard');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      if (e.code == 'email-not-verified') {
        showAuthSnack(
          context,
          'Verification email sent. Check Gmail Spam — sender is firebaseapp.com.',
        );
        app.go('verify-email');
      } else {
        showAuthSnack(context, auth.errorMessage ?? 'Login failed.', isError: true);
      }
    } on FirebaseException catch (_) {
      if (!mounted) return;
      showAuthSnack(context, auth.errorMessage ?? 'Login failed.', isError: true);
    }
  }

  Future<void> _signInWithGoogle() async {
    final auth = context.read<AuthService>();
    final app = context.read<AppState>();
    auth.clearError();
    try {
      final profile = await auth.signInWithGoogle();
      if (!mounted) return;
      app.updateUser(profile);
      await app.bindUser(auth.currentUid);
      app.go('dashboard');
    } on FirebaseAuthException catch (e) {
      if (!mounted || e.code == 'sign-in-cancelled') return;
      showAuthSnack(context, auth.errorMessage ?? 'Google sign-in failed.', isError: true);
    } catch (_) {
      if (!mounted) return;
      showAuthSnack(context, auth.errorMessage ?? 'Google sign-in failed.', isError: true);
    }
  }

  Future<void> _forgotPassword() async {
    final email = _email.text.trim();
    if (email.isEmpty) {
      showAuthSnack(context, 'Enter your email above first.', isError: true);
      return;
    }
    final auth = context.read<AuthService>();
    try {
      await auth.sendPasswordReset(email);
      if (!mounted) return;
      showAuthSnack(context, 'Password reset email sent. Check your inbox.');
    } catch (_) {
      if (!mounted) return;
      showAuthSnack(context, auth.errorMessage ?? 'Could not send reset email.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final auth = context.watch<AuthService>();
    return ScreenScaffold(
      background: AppColors.paper,
      body: AuthFormLayout(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 16),
            const Center(child: SagingLogoMark(size: 64, radius: 20, iconSize: 36, iconColor: Colors.white)),
            const SizedBox(height: 24),
            Text('Welcome back', style: AppTypography.display(32), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              'Sign in to continue scanning bananas with SagingAI.',
              style: AppTypography.body(15),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SagingInput(controller: _email, hint: 'Email', leading: const IconMail()),
            const SizedBox(height: 14),
            SagingInput(
              controller: _pwd,
              hint: 'Password',
              leading: const IconLock(),
              obscure: !_show,
              suffix: IconButton(
                onPressed: () => setState(() => _show = !_show),
                icon: const IconEye(),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: auth.loading ? null : _forgotPassword,
                child: Text('Forgot password?', style: AppTypography.poppins(size: 13, weight: FontWeight.w600, color: AppColors.gDark)),
              ),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              onPressed: auth.loading ? null : _login,
              child: auth.loading
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [Text('Log in'), SizedBox(width: 8), IconChev(size: 18, color: Colors.white)],
                    ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: Container(height: 1, color: AppColors.gray200)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text('or continue with', style: AppTypography.poppins(size: 12, color: AppColors.gray400)),
                ),
                Expanded(child: Container(height: 1, color: AppColors.gray200)),
              ],
            ),
            const SizedBox(height: 24),
            SecondaryButton(
              onPressed: auth.loading ? null : _signInWithGoogle,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [IconGoogle(), SizedBox(width: 8), Text('Continue with Google')],
              ),
            ),
            const SizedBox(height: 28),
            Text.rich(
              textAlign: TextAlign.center,
              TextSpan(
                text: "Don't have an account? ",
                style: AppTypography.body(14),
                children: [
                  WidgetSpan(
                    child: GestureDetector(
                      onTap: () => app.go('register'),
                      child: Text('Register', style: AppTypography.poppins(size: 14, weight: FontWeight.w700, color: AppColors.gEmerald)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  final _pwd = TextEditingController();
  final _cpwd = TextEditingController();
  bool _termsAccepted = false;

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _email.dispose();
    _pwd.dispose();
    _cpwd.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final auth = context.read<AuthService>();
    final app = context.read<AppState>();
    auth.clearError();

    if (_first.text.trim().isEmpty || _last.text.trim().isEmpty) {
      showAuthSnack(context, 'Enter your first and last name.', isError: true);
      return;
    }
    if (_email.text.trim().isEmpty) {
      showAuthSnack(context, 'Enter your email address.', isError: true);
      return;
    }
    if (_pwd.text.length < 6) {
      showAuthSnack(context, 'Password must be at least 6 characters.', isError: true);
      return;
    }
    if (_pwd.text != _cpwd.text) {
      showAuthSnack(context, 'Passwords do not match.', isError: true);
      return;
    }
    if (!_termsAccepted) {
      showAuthSnack(context, 'Please accept the Terms of Service and Privacy Policy.', isError: true);
      return;
    }

    try {
      await auth.register(
        firstName: _first.text,
        lastName: _last.text,
        email: _email.text,
        password: _pwd.text,
        termsAccepted: _termsAccepted,
      );
      if (!mounted) return;
      final msg = auth.errorMessage ??
          'Account created! Check your email (and Spam) for the verification link.';
      showAuthSnack(context, msg, isError: auth.errorMessage != null);
      app.go('verify-email');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      if (e.code == 'email-already-in-use') {
        try {
          await auth.signInAndResendVerification(email: _email.text, password: _pwd.text);
          if (!mounted) return;
          showAuthSnack(
            context,
            'Account already exists. A new verification link was sent to your email.',
          );
          app.go('verify-email');
          return;
        } on FirebaseAuthException catch (e2) {
          if (!mounted) return;
          if (e2.code == 'email-already-verified') {
            showAuthSnack(context, 'Account already verified. Please log in.', isError: true);
            app.go('login');
            return;
          }
          showAuthSnack(context, auth.errorMessage ?? 'Could not resend verification email.', isError: true);
          return;
        }
      }
      showAuthSnack(context, auth.errorMessage ?? 'Registration failed.', isError: true);
    } catch (_) {
      if (!mounted) return;
      showAuthSnack(context, auth.errorMessage ?? 'Registration failed.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final auth = context.watch<AuthService>();
    return ScreenScaffold(
      background: AppColors.paper,
      body: Stack(
        children: [
          AuthFormLayout(
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text('Create your account', style: AppTypography.display(30), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              'Join farmers, sellers, and students using AI for healthier harvests.',
              style: AppTypography.body(14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: SagingInput(controller: _first, hint: 'First name', leading: const IconUserOutline(), paddingLeft: 42)),
                const SizedBox(width: 10),
                Expanded(child: SagingInput(controller: _last, hint: 'Last name', paddingLeft: 16)),
              ],
            ),
            const SizedBox(height: 12),
            SagingInput(controller: _email, hint: 'Email address', leading: const IconMail()),
            const SizedBox(height: 12),
            SagingInput(controller: _pwd, hint: 'Password', leading: const IconLock(), obscure: true),
            const SizedBox(height: 12),
            SagingInput(controller: _cpwd, hint: 'Confirm password', leading: const IconLock(), obscure: true),
            const SizedBox(height: 18),
            GestureDetector(
              onTap: () => setState(() => _termsAccepted = !_termsAccepted),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.gLeaf.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.gLeaf.withValues(alpha: 0.18)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: _termsAccepted ? AppColors.gEmerald : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: _termsAccepted ? AppColors.gEmerald : AppColors.gray400, width: 1.5),
                      ),
                      child: _termsAccepted ? const IconCheck(size: 14, color: Colors.white) : null,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "I agree to SagingAI's Terms of Service and Privacy Policy.",
                        style: AppTypography.body(12, color: AppColors.gDark, height: 1.45),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              onPressed: auth.loading ? null : _register,
              child: auth.loading
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [Text('Create account'), SizedBox(width: 8), IconChev(size: 18, color: Colors.white)],
                    ),
            ),
            const SizedBox(height: 16),
            Text.rich(
              textAlign: TextAlign.center,
              TextSpan(
                text: 'Already have an account? ',
                style: AppTypography.body(14),
                children: [
                  WidgetSpan(
                    child: GestureDetector(
                      onTap: () => app.go('login'),
                      child: Text('Login', style: AppTypography.poppins(size: 14, weight: FontWeight.w700, color: AppColors.gEmerald)),
                    ),
                  ),
                ],
              ),
            ),
          ],
            ),
          ),
          Positioned(
            top: 8,
            left: 28,
            child: BackButtonCircle(onTap: () => app.go('login')),
          ),
        ],
      ),
    );
  }
}
