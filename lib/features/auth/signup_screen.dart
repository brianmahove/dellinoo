import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_info.dart';
import '../../core/contact.dart';
import '../../core/iconly.dart';
import '../../core/phone.dart';
import '../../core/theme.dart';
import '../../state/providers.dart';
import '../../widgets/glass.dart';
import 'auth_widgets.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _agreed = false;
  bool _submitting = false;
  late final _termsTap = TapGestureRecognizer()..onTap = () => _openLink(AppInfo.termsUrl);
  late final _privacyTap = TapGestureRecognizer()..onTap = () => _openLink(AppInfo.privacyUrl);

  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      emailPattern.hasMatch(_email.text.trim()) &&
      isZimMobile(_phone.text) &&
      _passwordOk &&
      _confirm.text == _password.text &&
      _agreed;

  bool get _hasLength => _password.text.length >= 8;
  bool get _hasUpper => RegExp('[A-Z]').hasMatch(_password.text);
  bool get _hasDigit => RegExp('[0-9]').hasMatch(_password.text);
  bool get _passwordOk => _hasLength && _hasUpper && _hasDigit;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  /// Returns to whatever pushed the sign-up screen (e.g. checkout, redirected
  /// there by the router when unauthenticated) rather than always going home.
  Future<void> _openLink(String url) async {
    final ok = await openLink(url);
    if (!ok && mounted) showGlassToast(context, 'Could not open the page');
  }

  void _afterSuccess() => context.canPop() ? context.pop() : context.go('/home');

  Future<void> _signUp() async {
    setState(() => _submitting = true);
    try {
      await ref
          .read(authProvider.notifier)
          .signUp(
            name: _name.text.trim(),
            email: _email.text.trim(),
            phone: formatZimPhone(_phone.text) ?? '',
            password: _password.text,
          );
      if (!mounted) return;
      _afterSuccess();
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
      _afterSuccess();
    } catch (e) {
      final message = authErrorMessage(e);
      if (mounted && message != null) showGlassToast(context, message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _social(String provider) => showGlassToast(context, '$provider sign-up is coming soon');

  Widget _rule(String text, bool ok) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 1),
    child: Row(
      children: [
        Icon(
          ok ? Icons.check_rounded : Icons.circle_outlined,
          size: ok ? 16 : 12,
          color: ok ? const Color(0xFF2E9E5B) : AppColors.muted,
        ),
        SizedBox(width: ok ? 8 : 10),
        Text(text, style: TextStyle(fontSize: 12.5, color: AppColors.ink)),
      ],
    ),
  );

  TextSpan _link(String text, GestureRecognizer tap) => TextSpan(
    text: text,
    style: GoogleFonts.urbanist(
      color: AppColors.primary,
      fontWeight: FontWeight.w800,
      decoration: TextDecoration.underline,
    ),
    recognizer: tap,
  );

  @override
  Widget build(BuildContext context) {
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
                        const AuthHeader(stacked: true),
                        const SizedBox(height: 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Create Your Account',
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
                          'Sign up to shop and ship goods from China, track orders and enjoy exclusive deals.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.urbanist(
                            color: AppColors.ink.withValues(alpha: 0.7),
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AuthField(
                          pill: true,
                          controller: _name,
                          spacing: 10,
                          icon: IconlyLight.profile,
                          hint: 'Full Name',
                          onChanged: (_) => setState(() {}),
                        ),
                        AuthField(
                          pill: true,
                          controller: _email,
                          spacing: 10,
                          icon: IconlyLight.message,
                          hint: 'Email Address',
                          keyboardType: TextInputType.emailAddress,
                          onChanged: (_) => setState(() {}),
                        ),
                        AuthPhoneField(pill: true, spacing: 10, controller: _phone, onChanged: (_) => setState(() {})),
                        AuthField(
                          pill: true,
                          controller: _password,
                          spacing: 10,
                          icon: IconlyLight.lock,
                          hint: 'Password',
                          obscure: true,
                          onChanged: (_) => setState(() {}),
                        ),
                        AuthField(
                          pill: true,
                          controller: _confirm,
                          icon: IconlyLight.lock,
                          hint: 'Confirm Password',
                          obscure: true,
                          textInputAction: TextInputAction.done,
                          onChanged: (_) => setState(() {}),
                          errorText: _confirm.text.isNotEmpty && _confirm.text != _password.text
                              ? 'Passwords don\'t match'
                              : null,
                          spacing: 8,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.07),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _rule('At least 8 characters', _hasLength),
                              _rule('Include a capital letter (A–Z)', _hasUpper),
                              _rule('Include a number (0–9)', _hasDigit),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        InkWell(
                          onTap: () => setState(() => _agreed = !_agreed),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Checkbox(
                                  value: _agreed,
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                  onChanged: (v) => setState(() => _agreed = v ?? false),
                                  side: const BorderSide(color: AppColors.primary, width: 1.8),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text.rich(
                                      TextSpan(
                                        style: TextStyle(color: AppColors.ink, fontSize: 14, height: 1.4),
                                        children: [
                                          const TextSpan(text: 'I agree to the '),
                                          _link('Terms & Conditions', _termsTap),
                                          const TextSpan(text: ' and '),
                                          _link('Privacy Policy.', _privacyTap),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AuthGradientButton(label: 'Sign Up', loading: _submitting, onPressed: _valid ? _signUp : null),
                        const SizedBox(height: 12),
                        const AuthDivider(label: 'or sign up with'),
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
                        const SizedBox(height: 14),
                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'Already have an account? ',
                                style: GoogleFonts.urbanist(color: AppColors.ink, fontWeight: FontWeight.w700),
                              ),
                              GestureDetector(
                                onTap: () => context.canPop() ? context.pop() : context.go('/login'),
                                child: Text(
                                  'Log In',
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
