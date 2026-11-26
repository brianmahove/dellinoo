import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/iconly.dart';
import '../../core/theme.dart';
import '../../state/providers.dart';
import '../../widgets/glass.dart';
import 'auth_widgets.dart';
import 'phone_gate.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  bool _submitting = false;

  bool get _valid => emailPattern.hasMatch(_identifier.text.trim()) && _password.text.isNotEmpty;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Returns to whatever pushed the login screen (e.g. checkout, redirected
  /// there by the router when unauthenticated) rather than always going home.
  /// Google/Facebook (and older accounts) have no phone yet, so ask for a
  /// Zimbabwe number before leaving; see [ensurePhoneOnFile].
  Future<void> _afterSuccess() async {
    if (!await ensurePhoneOnFile(context, ref)) return;
    if (!mounted) return;
    context.canPop() ? context.pop() : context.go('/home');
  }

  Future<void> _logIn() async {
    setState(() => _submitting = true);
    try {
      await ref
          .read(authProvider.notifier)
          .signInWithPassword(email: _identifier.text.trim(), password: _password.text);
      if (!mounted) return;
      await _afterSuccess();
    } catch (e) {
      final message = authErrorMessage(e);
      if (mounted && message != null) showGlassToast(context, message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _google() async {
    setState(() => _submitting = true);
    try {
      await ref.read(authProvider.notifier).signInWithGoogle();
      if (!mounted) return;
      await _afterSuccess();
    } catch (e) {
      final message = authErrorMessage(e);
      if (mounted && message != null) showGlassToast(context, message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _facebook() async {
    setState(() => _submitting = true);
    try {
      await ref.read(authProvider.notifier).signInWithFacebook();
      if (!mounted) return;
      await _afterSuccess();
    } catch (e) {
      final message = authErrorMessage(e);
      if (mounted && message != null) showGlassToast(context, message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  /// Asks for the email (pre-filled from the login field) and sends a reset link.
  Future<void> _forgotPassword() async {
    final email = await showGlassDialog<String>(
      context: context,
      builder: (_) => _ResetPasswordDialog(initialEmail: _identifier.text.trim()),
    );
    if (email == null || !mounted) return;
    final trimmed = email.trim();
    if (!emailPattern.hasMatch(trimmed)) {
      showGlassToast(context, 'That email address looks invalid.');
      return;
    }
    try {
      await ref.read(authProvider.notifier).sendPasswordReset(trimmed);
      if (mounted) {
        showGlassToast(
          context,
          'If an account uses $trimmed, a reset link is on its way. Check your inbox and spam.',
          duration: const Duration(seconds: 4),
        );
      }
    } catch (e) {
      final message = authErrorMessage(e);
      if (mounted && message != null) showGlassToast(context, message);
    }
  }

  void _social(String provider) => showGlassToast(context, '$provider sign-in is coming soon');

  @override
  Widget build(BuildContext context) {
    final canPop = context.canPop();
    return Scaffold(
      body: AuthBackdrop(
        bold: true,
        child: SafeArea(
          // Fits one screen with no scrolling; it only scrolls when the keyboard squeezes it.
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight - 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AuthHeader(showBack: canPop, stacked: true),
                        const SizedBox(height: 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Welcome Back!',
                            maxLines: 1,
                            style: GoogleFonts.urbanist(
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Log in to continue your shopping experience with Dellinoo.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.urbanist(
                            color: AppColors.ink.withValues(alpha: 0.7),
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                    // TODO(design): the mock-up shows the product photo cluster between the heading and the
                    // fields (same transparent PNG as the welcome screen).
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AuthField(
                          pill: true,
                          spacing: 10,
                          controller: _identifier,
                          icon: IconlyLight.message,
                          hint: 'Email Address',
                          keyboardType: TextInputType.emailAddress,
                          onChanged: (_) => setState(() {}),
                        ),
                        AuthField(
                          pill: true,
                          spacing: 4,
                          controller: _password,
                          icon: IconlyLight.lock,
                          hint: 'Password',
                          obscure: true,
                          textInputAction: TextInputAction.done,
                          onChanged: (_) => setState(() {}),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            onTap: _forgotPassword,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Text(
                                'Forgot Password?',
                                style: GoogleFonts.urbanist(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AuthGradientButton(label: 'Log In', loading: _submitting, onPressed: _valid ? _logIn : null),
                        const SizedBox(height: 12),
                        const AuthDivider(label: 'or log in with'),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: AuthSocialButton(
                                compact: true,
                                provider: SocialProvider.google,
                                onTap: _submitting ? () {} : _google,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AuthSocialButton(
                                compact: true,
                                provider: SocialProvider.apple,
                                onTap: () => _social('Apple'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        AuthSocialButton(provider: SocialProvider.facebook, onTap: _submitting ? () {} : _facebook),
                        const SizedBox(height: 14),
                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                "Don't have an account? ",
                                style: GoogleFonts.urbanist(color: AppColors.ink, fontWeight: FontWeight.w700),
                              ),
                              GestureDetector(
                                onTap: () => context.push('/signup'),
                                child: Text(
                                  'Sign Up',
                                  style: GoogleFonts.urbanist(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 17,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Owns its controller so it's disposed only once the dialog's closing
/// animation has finished — disposing it straight after `pop` crashes the
/// TextField that's still being drawn on the way out.
class _ResetPasswordDialog extends StatefulWidget {
  const _ResetPasswordDialog({required this.initialEmail});

  final String initialEmail;

  @override
  State<_ResetPasswordDialog> createState() => _ResetPasswordDialogState();
}

class _ResetPasswordDialogState extends State<_ResetPasswordDialog> {
  late final _controller = TextEditingController(text: widget.initialEmail);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassAlertDialog(
      title: const Text('Reset your password'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.emailAddress,
        decoration: const InputDecoration(labelText: 'Email address'),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, _controller.text), child: const Text('Send link')),
      ],
    );
  }
}
