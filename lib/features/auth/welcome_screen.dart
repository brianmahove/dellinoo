import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/iconly.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../state/providers.dart';
import '../../widgets/brand.dart';
import '../../widgets/payment_logos.dart';
import 'auth_widgets.dart';

/// Welcome screen shown on first launch: brand, three selling points, payment options.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  Future<void> _go(BuildContext context, WidgetRef ref, String route) async {
    await markWelcomeSeen(ref.read(prefsProvider));
    if (context.mounted) context.go(route);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: AuthBackdrop(
        bold: true,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
            // One fixed screen, no scrolling: the logo flexes to take whatever height is left.
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 190),
                    // Bag above the name, as in the design (not the wide header lockup).
                    child: const BrandLogo(width: 230, stacked: true),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // TODO(design): the mock-up has a photo cluster here (headphones, trainer, bags, hoodie,
                    // phone, watch, perfume). It needs the designer's transparent PNG; drop it in as
                    // assets/images/welcome_products.png and show it with Image.asset at full width.
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const _Burst(),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Welcome to Dellinoo!',
                            style: GoogleFonts.urbanist(
                              fontSize: 31,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primary,
                              height: 1.1,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const _Burst(flip: true),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Shop a wide range of quality products,\nall in one place.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.urbanist(
                        color: AppColors.ink.withValues(alpha: 0.7),
                        fontSize: 17,
                        height: 1.35,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 16),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Expanded(
                            child: _Feature(icon: IconlyLight.buy, title: 'One-Stop\nShop'),
                          ),
                          VerticalDivider(color: AppColors.line, width: 1),
                          const Expanded(
                            child: _Feature(
                              icon: Icons.local_shipping_outlined,
                              title: 'Flexible\nDelivery Options',
                              badge: 'Nationwide',
                            ),
                          ),
                          VerticalDivider(color: AppColors.line, width: 1),
                          const Expanded(
                            child: _Feature(icon: IconlyLight.shield_done, title: 'Safe &\nReliable\nShopping'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _PaymentStrip(),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < 3; i++)
                          Container(
                            width: 10,
                            height: 10,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i == 0 ? AppColors.primary : AppColors.primary.withValues(alpha: 0.18),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        // Deeper violet than the default button gradient, as in the design.
                        gradient: const LinearGradient(colors: [Color(0xFF6A25DB), Color(0xFF3A0F96)]),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.35),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Material(
                        type: MaterialType.transparency,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(30),
                          onTap: () => _go(context, ref, '/signup'),
                          child: SizedBox(
                            height: 56,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Get Started',
                                  style: GoogleFonts.urbanist(
                                    color: AppColors.onPrimary,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 18,
                                  ),
                                ),
                                SizedBox(width: 10),
                                Icon(Icons.arrow_forward_rounded, color: AppColors.onPrimary),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton(
                        onPressed: () => _go(context, ref, '/login'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          backgroundColor: AppColors.surface,
                          side: const BorderSide(color: AppColors.primary, width: 1.4),
                          shape: const StadiumBorder(),
                        ),
                        child: Text('Log In', style: GoogleFonts.urbanist(fontWeight: FontWeight.w800, fontSize: 18)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          "Don't have an account? ",
                          style: GoogleFonts.urbanist(color: AppColors.ink, fontWeight: FontWeight.w700),
                        ),
                        GestureDetector(
                          onTap: () => _go(context, ref, '/signup'),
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
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The little sparkle rays either side of the heading (three short orange dashes).
class _Burst extends StatelessWidget {
  const _Burst({this.flip = false});

  final bool flip;

  @override
  Widget build(BuildContext context) {
    return Transform.flip(
      flipX: flip,
      child: const SizedBox(width: 20, height: 28, child: CustomPaint(painter: _BurstPainter())),
    );
  }
}

class _BurstPainter extends CustomPainter {
  const _BurstPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.accentOrange
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    // Rays fan out to the left (the right-hand burst is this one flipped).
    canvas.drawLine(Offset(size.width * 0.9, size.height * 0.15), Offset(size.width * 0.15, size.height * 0.02), p);
    canvas.drawLine(Offset(size.width * 0.9, size.height * 0.5), Offset(0, size.height * 0.5), p);
    canvas.drawLine(Offset(size.width * 0.9, size.height * 0.85), Offset(size.width * 0.15, size.height * 0.98), p);
  }

  @override
  bool shouldRepaint(_BurstPainter old) => false;
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.title, this.badge});

  final IconData icon;
  final String title;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          Icon(icon, size: 36, color: badge != null ? AppColors.accentOrange : AppColors.primary),
          const SizedBox(height: 6),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.urbanist(
              fontWeight: FontWeight.w900,
              fontSize: 15,
              height: 1.2,
              color: AppColors.dark ? AppColors.ink : const Color(0xFF2A0E6B),
            ),
          ),
          if (badge != null) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.gold, AppColors.accentOrange]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                badge!,
                style: GoogleFonts.urbanist(fontWeight: FontWeight.w900, fontSize: 12, color: Color(0xFF2A0E6B)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PaymentStrip extends StatelessWidget {
  const _PaymentStrip();

  @override
  Widget build(BuildContext context) {
    Widget logo(PaymentMethod m) => Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Image.asset(m.logo!, height: 30, fit: BoxFit.contain),
      ),
    );
    final divider = VerticalDivider(color: AppColors.line, width: 1, thickness: 1, indent: 4, endIndent: 4);
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 14),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Transform.translate(
            offset: const Offset(0, -12),
            child: Container(
              padding: const EdgeInsets.fromLTRB(8, 6, 18, 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: AppColors.buttonGradient),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 15,
                    backgroundColor: Colors.white24,
                    child: Icon(IconlyLight.wallet, size: 18, color: AppColors.onPrimary),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Easy Payment Options',
                    style: GoogleFonts.urbanist(color: AppColors.onPrimary, fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            height: 30,
            child: Row(
              children: [
                logo(PaymentMethod.ecocash),
                divider,
                logo(PaymentMethod.onemoney),
                divider,
                logo(PaymentMethod.innbucks),
                divider,
                // Visa and Mastercard as two separate logos, like the design.
                const Expanded(child: Center(child: VisaLogo(height: 30))),
                divider,
                const Expanded(child: Center(child: MastercardLogo(height: 24))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
