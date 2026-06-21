import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dark,
      body: Stack(
        children: [
          // Grid background
          Positioned.fill(child: CustomPaint(painter: _GridPainter())),

          // Red glow top-left
          Positioned(
            top: -100, left: -100,
            child: Container(
              width: 400, height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [AppColors.accent.withOpacity(0.18), Colors.transparent],
                ),
              ),
            ),
          ),

          // Blue glow bottom-right
          Positioned(
            bottom: -80, right: -80,
            child: Container(
              width: 350, height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [AppColors.blue.withOpacity(0.12), Colors.transparent],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // TOP: Logo area
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Eyebrow
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white.withOpacity(0.1)),
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Text(
                          '// MOBILE APP · v0.1 ALPHA //',
                          style: GoogleFonts.spaceMono(
                            fontSize: 10, letterSpacing: 2.5,
                            color: Colors.white.withOpacity(0.35),
                          ),
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 200.ms),

                      const Gap(20),

                      // Logo
                      Column(
                        children: [
                          Text(
                            'CHECK',
                            style: GoogleFonts.bebasNeue(
                              fontSize: 88, letterSpacing: 6, color: Colors.white, height: .9,
                            ),
                          ),
                          Text(
                            'QUEST',
                            style: GoogleFonts.bebasNeue(
                              fontSize: 88, letterSpacing: 6, color: AppColors.accent, height: .9,
                            ),
                          ),
                          Container(
                            height: 4,
                            margin: const EdgeInsets.only(top: 6),
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [AppColors.accent, AppColors.accent2, Colors.transparent],
                              ),
                            ),
                          ),
                        ],
                      )
                      .animate()
                      .fadeIn(duration: 700.ms, delay: 100.ms)
                      .slideY(begin: 0.15, end: 0),

                      const Gap(16),

                      Text(
                        'SCAN · EARN · LEVEL UP',
                        style: GoogleFonts.spaceMono(
                          fontSize: 12, letterSpacing: 1.5,
                          color: Colors.white.withOpacity(0.45),
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 500.ms, delay: 400.ms),

                      const Gap(48),

                      // Receipt mockup
                      _ReceiptMockup()
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 300.ms)
                      .slideY(begin: 0.2, end: 0),
                    ],
                  ),
                ),

                // BOTTOM: Buttons
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 0, 32, 40),
                  child: Column(
                    children: [
                      PrimaryButton(
                        label: '▶ START GAME',
                        onTap: () => context.go('/auth'),
                      )
                      .animate()
                      .fadeIn(duration: 500.ms, delay: 600.ms)
                      .slideY(begin: 0.3, end: 0),

                      const Gap(10),

                      GestureDetector(
                        onTap: () => context.go('/auth'),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white.withOpacity(0.18), width: 1.5),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Center(
                            child: Text(
                              'CONTINUE SESSION',
                              style: GoogleFonts.dmSans(
                                fontSize: 14, fontWeight: FontWeight.w600,
                                color: Colors.white.withOpacity(0.55), letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 500.ms, delay: 700.ms),

                      const Gap(16),

                      Text(
                        'checkquest · alpha build · 2026',
                        style: GoogleFonts.spaceMono(
                          fontSize: 9, letterSpacing: 1.5,
                          color: Colors.white.withOpacity(0.2),
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 400.ms, delay: 800.ms),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptMockup extends StatefulWidget {
  @override
  State<_ReceiptMockup> createState() => _ReceiptMockupState();
}

class _ReceiptMockupState extends State<_ReceiptMockup>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _float;
  late final Animation<double> _tilt;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);
    _float = Tween<double>(begin: 0, end: -10).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
    _tilt = Tween<double>(begin: -0.02, end: 0.02).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _float.value),
          child: Transform.rotate(
            angle: _tilt.value,
            child: child,
          ),
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 200,
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 40,
                  offset: const Offset(0, 20),
                ),
              ],
            ),
            child: Column(
              children: [
                const Gap(8),
                Text(
                  'KAUFLAND',
                  style: GoogleFonts.bebasNeue(
                    fontSize: 20, letterSpacing: 3, color: AppColors.dark,
                  ),
                ),
                Divider(color: AppColors.line2, height: 20),
                _RRow(name: 'Broccoli 500g', price: '12.50'),
                _RRow(name: 'Eggs Farm 10buc', price: '28.50'),
                _RRow(name: 'Lays Classic', price: '22.90'),
                Divider(color: AppColors.line2, height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('TOTAL', style: GoogleFonts.bebasNeue(fontSize: 14, letterSpacing: 2, color: AppColors.dark)),
                      Text('189.50 MDL', style: GoogleFonts.spaceMono(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.dark)),
                    ],
                  ),
                ),
                const Gap(10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Wrap(
                    spacing: 4, runSpacing: 4,
                    children: const [
                      _MiniTag(label: '● COMMON', color: AppColors.common, bg: Color(0xFFE6FFF0)),
                      _MiniTag(label: '◆ RARE',   color: AppColors.rare,   bg: Color(0xFFE6F0FF)),
                      _MiniTag(label: '✕ TRASH',  color: AppColors.trash,  bg: Color(0xFFFFF0F0)),
                    ],
                  ),
                ),
                const Gap(16),
              ],
            ),
          ),

          // XP pill
          Positioned(
            top: -14, right: -14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              color: AppColors.accent,
              child: Text(
                '+340 XP',
                style: GoogleFonts.bebasNeue(
                  fontSize: 16, letterSpacing: 2, color: Colors.white,
                ),
              ),
            )
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .scale(begin: const Offset(1, 1), end: const Offset(1.06, 1.06), duration: 500.ms),
          ),
        ],
      ),
    );
  }
}

class _RRow extends StatelessWidget {
  final String name;
  final String price;
  const _RRow({required this.name, required this.price});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: GoogleFonts.spaceMono(fontSize: 10, color: AppColors.ink)),
          Text(price, style: GoogleFonts.spaceMono(fontSize: 10, color: AppColors.ink)),
        ],
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  final String label;
  final Color color;
  final Color bg;
  const _MiniTag({required this.label, required this.color, required this.bg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: color.withOpacity(0.4)),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(label, style: GoogleFonts.spaceMono(fontSize: 8, color: color)),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.04)
      ..strokeWidth = 1;
    for (double x = 0; x <= size.width; x += 32) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += 32) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => false;
}
