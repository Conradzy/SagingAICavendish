import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';
import '../services/auth_service.dart';
import '../widgets/saging_logo.dart';
import '../widgets/saging_widgets.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  String? _info;

  Future<void> _checkVerified() async {
    final auth = context.read<AuthService>();
    final app = context.read<AppState>();
    final ok = await auth.refreshEmailVerified();
    if (!mounted) return;
    if (ok) {
      final profile = await auth.resolveCurrentProfile();
      app.updateUser(profile);
      await app.bindUser(auth.currentUid);
      app.go('dashboard');
    } else {
      setState(() => _info = 'Email not verified yet. Open the link in your inbox, then tap again.');
    }
  }

  Future<void> _resend() async {
    final auth = context.read<AuthService>();
    try {
      await auth.sendVerificationEmail();
      if (!mounted) return;
      setState(() => _info = 'Verification email sent. Check your inbox and spam folder.');
    } on FirebaseAuthException {
      if (!mounted) return;
      setState(() => _info = auth.errorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final app = context.read<AppState>();
    final email = auth.firebaseUser?.email ?? '';

    return ScreenScaffold(
      background: AppColors.paper,
      body: AuthFormLayout(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 16),
            const Center(child: SagingLogoMark(size: 64, radius: 20, iconSize: 36, iconColor: Colors.white)),
            const SizedBox(height: 24),
            Text('Verify your email', style: AppTypography.display(28), textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
              'We sent a confirmation link to:\n$email\n\nCheck Spam (firebaseapp.com). Tap "Report not spam" if needed, open the link, then tap "I\'ve verified my email".',
              style: AppTypography.body(14, height: 1.55),
              textAlign: TextAlign.center,
            ),
            if (_info != null || auth.errorMessage != null) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.gSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.gLeaf.withValues(alpha: 0.25)),
                ),
                child: Text(
                  _info ?? auth.errorMessage!,
                  style: AppTypography.body(13, color: AppColors.gDark, height: 1.45),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            const SizedBox(height: 24),
            PrimaryButton(
              onPressed: auth.loading ? null : _checkVerified,
              child: auth.loading
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text("I've verified my email"),
            ),
            const SizedBox(height: 12),
            SecondaryButton(
              onPressed: auth.loading ? null : _resend,
              child: const Text('Resend confirmation email'),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () async {
                await auth.signOut();
                app.clearUserSession();
                if (context.mounted) app.go('login');
              },
              child: Text('Use a different account', style: AppTypography.poppins(size: 14, weight: FontWeight.w600, color: AppColors.gDark)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shared auth form layout (login / register / verify).
class AuthFormLayout extends StatelessWidget {
  const AuthFormLayout({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 8, 28, 28),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 36),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [child],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

void showAuthSnack(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message, style: AppTypography.poppins(size: 14, color: Colors.white)),
      backgroundColor: isError ? AppColors.red : AppColors.gEmerald,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
