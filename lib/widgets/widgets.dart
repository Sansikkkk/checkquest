import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';

// ─── DARK GRID BACKGROUND ───────────────────────────────────
class DarkGridBackground extends StatelessWidget {
  final Widget child;
  final double gridSize;

  const DarkGridBackground({
    super.key,
    required this.child,
    this.gridSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.dark,
      child: CustomPaint(
        painter: _GridPainter(gridSize: gridSize),
        child: child,
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  final double gridSize;
  _GridPainter({required this.gridSize});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.03)
      ..strokeWidth = 1;

    for (double x = 0; x <= size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => false;
}

// ─── HUD BAR (top player info) ───────────────────────────────
class HudBar extends StatelessWidget {
  final UserModel user;

  const HudBar({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return DarkGridBackground(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
        child: Column(
          children: [
            Row(
              children: [
                // Avatar
                Container(
                  width: 50, height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: AppShadows.accentGlow,
                  ),
                  child: const Center(child: Text('🎮', style: TextStyle(fontSize: 24))),
                ),
                const Gap(14),

                // Name + rank
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.nickname.toUpperCase(),
                        style: GoogleFonts.bebasNeue(
                          fontSize: 22, letterSpacing: 3, color: Colors.white,
                        ),
                      ),
                      Text(
                        'LVL ${user.currentRank.level} · ${user.currentRank.name.toUpperCase()}',
                        style: GoogleFonts.spaceMono(
                          fontSize: 9, color: Colors.white.withOpacity(0.4), letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),

                // Currency
                Row(
                  children: [
                    const Text('🍾', style: TextStyle(fontSize: 16)),
                    const Gap(4),
                    Text(
                      _formatNum(user.currency),
                      style: GoogleFonts.bebasNeue(
                        fontSize: 20, color: AppColors.yellow, letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const Gap(10),

            // XP Bar
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'XP ${_formatNum(user.totalXp)} / ${_formatNum(user.nextRank?.xpRequired ?? 50000)}',
                      style: GoogleFonts.spaceMono(
                        fontSize: 9, color: Colors.white.withOpacity(0.35), letterSpacing: 1,
                      ),
                    ),
                    Text(
                      '${(user.xpProgress * 100).toStringAsFixed(0)}%',
                      style: GoogleFonts.spaceMono(
                        fontSize: 9, color: AppColors.accent, letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
                const Gap(5),
                ClipRRect(
                  borderRadius: BorderRadius.zero,
                  child: LinearProgressIndicator(
                    value: user.xpProgress,
                    backgroundColor: Colors.white.withOpacity(0.08),
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
                    minHeight: 5,
                  ),
                ),
              ],
            ),
            const Gap(14),
          ],
        ),
      ),
    );
  }

  String _formatNum(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(n % 1000 == 0 ? 0 : 1)}K';
    return n.toString();
  }
}

// ─── SECTION HEADER ─────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: GoogleFonts.bebasNeue(
              fontSize: 20, letterSpacing: 3, color: AppColors.dark,
            ),
          ),
          if (actionLabel != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                actionLabel!,
                style: GoogleFonts.spaceMono(
                  fontSize: 10, color: AppColors.accent,
                  letterSpacing: 1, decoration: TextDecoration.underline,
                  decorationColor: AppColors.accent,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── SCAN CTA CARD ───────────────────────────────────────────
class ScanCtaCard extends StatelessWidget {
  final VoidCallback onTap;

  const ScanCtaCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.dark,
            borderRadius: BorderRadius.circular(8),
            boxShadow: AppShadows.lg,
          ),
          child: Stack(
            children: [
              // Grid overlay
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CustomPaint(painter: _GridPainter(gridSize: 20)),
                ),
              ),
              // Accent gradient
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.accent.withOpacity(0.12),
                        AppColors.accent2.withOpacity(0.05),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              // Content
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 56, height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: AppShadows.accentGlow,
                      ),
                      child: const Center(
                        child: Text('📷', style: TextStyle(fontSize: 28)),
                      ),
                    )
                    .animate(onPlay: (c) => c.repeat())
                    .shimmer(duration: 2500.ms, color: Colors.white.withOpacity(0.3)),

                    const Gap(16),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SCAN RECEIPT',
                            style: GoogleFonts.bebasNeue(
                              fontSize: 26, letterSpacing: 3, color: Colors.white,
                            ),
                          ),
                          Text(
                            '// TAP TO EXTRACT INTEL //',
                            style: GoogleFonts.spaceMono(
                              fontSize: 9, color: Colors.white.withOpacity(0.35),
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Text(
                      '→',
                      style: TextStyle(
                        fontSize: 24, color: Colors.white.withOpacity(0.25),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── STAT PILL ───────────────────────────────────────────────
class StatPill extends StatelessWidget {
  final String value;
  final String label;
  final Color valueColor;

  const StatPill({
    super.key,
    required this.value,
    required this.label,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.line, width: 1.5),
        boxShadow: AppShadows.sm,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.bebasNeue(
              fontSize: 26, letterSpacing: 1, color: valueColor,
            ),
          ),
          const Gap(4),
          Text(
            label.toUpperCase(),
            style: GoogleFonts.spaceMono(
              fontSize: 8, color: AppColors.muted, letterSpacing: 1,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ─── RECEIPT CARD ────────────────────────────────────────────
class ReceiptCard extends StatelessWidget {
  final Receipt receipt;
  final VoidCallback onTap;

  const ReceiptCard({super.key, required this.receipt, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.line, width: 1.5),
          boxShadow: AppShadows.sm,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // Store icon
                  Container(
                    width: 42, height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Center(child: Text('🛒', style: TextStyle(fontSize: 20))),
                  ),
                  const Gap(14),

                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          receipt.storeName,
                          style: GoogleFonts.dmSans(
                            fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.dark,
                          ),
                        ),
                        const Gap(3),
                        Row(
                          children: [
                            Text(
                              _formatDate(receipt.date),
                              style: GoogleFonts.spaceMono(
                                fontSize: 9, color: AppColors.muted, letterSpacing: 0.8,
                              ),
                            ),
                            const Gap(8),
                            Text('·', style: GoogleFonts.spaceMono(fontSize: 9, color: AppColors.muted)),
                            const Gap(8),
                            Text(
                              '${receipt.products.length} items',
                              style: GoogleFonts.spaceMono(
                                fontSize: 9, color: AppColors.muted, letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Amount
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        receipt.totalAmount.toStringAsFixed(2),
                        style: GoogleFonts.bebasNeue(
                          fontSize: 22, color: AppColors.dark, letterSpacing: 1,
                        ),
                      ),
                      Text(
                        'MDL',
                        style: GoogleFonts.spaceMono(
                          fontSize: 9, color: AppColors.muted, letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Health bar
            ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(8),
                bottomRight: Radius.circular(8),
              ),
              child: Container(
                height: 4,
                width: double.infinity,
                decoration: const BoxDecoration(color: AppColors.line),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: receipt.healthScore / 5.0,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _healthGradient(receipt.healthScore),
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

  List<Color> _healthGradient(double score) {
    if (score >= 4.0) return [AppColors.green, const Color(0xFF39FF14)];
    if (score >= 2.5) return [AppColors.red, AppColors.yellow, AppColors.green];
    return [AppColors.red, AppColors.yellow];
  }

  String _formatDate(DateTime date) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

// ─── PRODUCT ITEM ────────────────────────────────────────────
class ProductItemWidget extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;

  const ProductItemWidget({super.key, required this.product, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border(
            top: BorderSide(color: AppColors.line, width: 1.5),
            right: BorderSide(color: AppColors.line, width: 1.5),
            bottom: BorderSide(color: AppColors.line, width: 1.5),
            left: BorderSide(color: product.tier.color, width: 4),
          ),
          boxShadow: AppShadows.sm,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Text(product.emoji, style: const TextStyle(fontSize: 26)),
            const Gap(12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: GoogleFonts.dmSans(
                      fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.dark,
                    ),
                  ),
                  const Gap(5),
                  Wrap(
                    spacing: 5,
                    runSpacing: 4,
                    children: [
                      _TierTag(tier: product.tier),
                      ...product.tags.map((tag) => _Tag(label: tag, tier: product.tier)),
                    ],
                  ),
                ],
              ),
            ),

            const Gap(12),

            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${product.price.toStringAsFixed(2)}',
                  style: GoogleFonts.bebasNeue(
                    fontSize: 22, color: AppColors.dark, letterSpacing: 1,
                  ),
                ),
                _StarRating(rating: product.healthRating),
                const Gap(2),
                Text(
                  product.effectiveXp >= 0
                      ? '+${product.effectiveXp} XP'
                      : '${product.effectiveXp} XP',
                  style: GoogleFonts.spaceMono(
                    fontSize: 9,
                    color: product.effectiveXp >= 0 ? AppColors.green : AppColors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TierTag extends StatelessWidget {
  final ProductTier tier;
  const _TierTag({required this.tier});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: tier.bgColor,
        border: Border.all(color: tier.color.withOpacity(0.4), width: 1),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(
        tier.label,
        style: GoogleFonts.spaceMono(fontSize: 8, color: tier.color, letterSpacing: 0.5),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final ProductTier tier;
  const _Tag({required this.label, required this.tier});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: tier.bgColor,
        border: Border.all(color: tier.color.withOpacity(0.3), width: 1),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(
        label.toUpperCase(),
        style: GoogleFonts.spaceMono(fontSize: 8, color: tier.color.withOpacity(0.8), letterSpacing: 0.5),
      ),
    );
  }
}

class _StarRating extends StatelessWidget {
  final double rating;
  const _StarRating({required this.rating});

  @override
  Widget build(BuildContext context) {
    Color color;
    if (rating >= 4.0) color = AppColors.green;
    else if (rating >= 2.5) color = AppColors.yellow;
    else color = AppColors.red;

    final filled = rating.round();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) => Text(
        i < filled ? '★' : '☆',
        style: TextStyle(fontSize: 11, color: color, letterSpacing: 1),
      )),
    );
  }
}

// ─── XP EARNED BANNER ────────────────────────────────────────
class XpEarnedBanner extends StatelessWidget {
  final int xp;
  final int currency;
  final bool hasBonus;

  const XpEarnedBanner({
    super.key,
    required this.xp,
    required this.currency,
    this.hasBonus = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: AppColors.green),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFEBFFF2), Color(0xFFF5FFF9)],
                  ),
                  border: Border(
                    top: BorderSide(color: AppColors.green.withOpacity(0.2), width: 1.5),
                    right: BorderSide(color: AppColors.green.withOpacity(0.2), width: 1.5),
                    bottom: BorderSide(color: AppColors.green.withOpacity(0.2), width: 1.5),
                  ),
                  boxShadow: [
                    BoxShadow(color: AppColors.green.withOpacity(0.1), blurRadius: 12, offset: const Offset(0, 2)),
                  ],
                ),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Text('⚡', style: TextStyle(fontSize: 30)),
                    const Gap(14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '+$xp XP · +$currency 🍾 EARNED',
                          style: GoogleFonts.bebasNeue(
                            fontSize: 22, color: AppColors.green, letterSpacing: 2,
                          ),
                        ),
                        if (hasBonus)
                          Text(
                            'Healthy choices detected · Bonus x1.5',
                            style: GoogleFonts.spaceMono(
                              fontSize: 9, color: AppColors.muted, letterSpacing: 0.8,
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
    )
    .animate()
    .fadeIn(duration: 400.ms, delay: 300.ms)
    .slideX(begin: -0.1, end: 0);
  }
}

// ─── INFO STRIP ──────────────────────────────────────────────
class InfoStrip extends StatelessWidget {
  final List<String> lines;

  const InfoStrip({super.key, required this.lines});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: AppColors.accent),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFF8F5), Color(0xFFFFF4EE)],
                  ),
                  border: Border(
                    top: BorderSide(color: AppColors.accent.withOpacity(0.15), width: 1.5),
                    right: BorderSide(color: AppColors.accent.withOpacity(0.15), width: 1.5),
                    bottom: BorderSide(color: AppColors.accent.withOpacity(0.15), width: 1.5),
                  ),
                ),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: lines.map((line) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 1),
                    child: Text(
                      line,
                      style: GoogleFonts.spaceMono(
                        fontSize: 10, color: AppColors.ink, letterSpacing: 0.6, height: 1.8,
                      ),
                    ),
                  )).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── DARK HERO HEADER ────────────────────────────────────────
class DarkHeroHeader extends StatelessWidget {
  final Widget child;

  const DarkHeroHeader({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return DarkGridBackground(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
        child: child,
      ),
    );
  }
}

// ─── RECIPE ITEM ─────────────────────────────────────────────
class RecipeItemWidget extends StatelessWidget {
  final Recipe recipe;

  const RecipeItemWidget({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line, width: 1.5)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Text(recipe.emoji, style: const TextStyle(fontSize: 28)),
                const Gap(12),
                Expanded(
                  child: Text(
                    recipe.name,
                    style: GoogleFonts.dmSans(
                      fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.dark,
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${recipe.cookTimeMinutes} MIN',
                      style: GoogleFonts.spaceMono(
                        fontSize: 9, color: AppColors.muted, letterSpacing: 1,
                      ),
                    ),
                    const Gap(2),
                    Text(
                      recipe.difficulty.toUpperCase(),
                      style: GoogleFonts.spaceMono(
                        fontSize: 8, color: recipe.difficultyColor, letterSpacing: 0.5,
                      ),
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

// ─── PRIMARY BUTTON ──────────────────────────────────────────
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isLoading;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(4),
          boxShadow: AppShadows.accentGlow,
        ),
        child: Stack(
          children: [
            // Shimmer
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Container(color: Colors.transparent)
                .animate(onPlay: (c) => c.repeat())
                .shimmer(duration: 2500.ms, color: Colors.white.withOpacity(0.15)),
              ),
            ),
            Center(
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                  : Text(
                      label,
                      style: GoogleFonts.bebasNeue(
                        fontSize: 22, letterSpacing: 4, color: Colors.white,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}