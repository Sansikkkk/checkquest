import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';
import '../data/mock_data.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = MockData.user;

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _ProfileHero(user: user).animate().fadeIn(duration: 400.ms),
          ),

          // Stats grid
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                children: [
                  Row(children: [
                    Expanded(child: _PStat(value: '${user.totalXp.toString()} XP', label: 'Total XP', color: AppColors.accent)),
                    const Gap(10),
                    Expanded(child: _PStat(value: '${user.averageHealthScore.toStringAsFixed(1)}★', label: 'Avg Health', color: AppColors.green)),
                  ]),
                  const Gap(10),
                  Row(children: [
                    Expanded(child: _PStat(value: '${user.receipts.length}', label: 'Scans Done', color: AppColors.blue)),
                    const Gap(10),
                    Expanded(child: _PStat(value: '${user.totalSpent.toStringAsFixed(0)} MDL', label: 'MDL Tracked', color: AppColors.accent2)),
                  ]),
                ],
              ),
            )
            .animate().fadeIn(duration: 400.ms, delay: 150.ms),
          ),

          // Rank ladder
          SliverToBoxAdapter(
            child: Column(
              children: [
                SectionHeader(title: 'RANK LADDER'),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.line, width: 1.5),
                    boxShadow: AppShadows.sm,
                  ),
                  child: Column(
                    children: [
                      // Header
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: const BoxDecoration(
                          color: AppColors.dark,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(7),
                            topRight: Radius.circular(7),
                          ),
                        ),
                        child: Text(
                          '// FOOD RANK PROGRESSION //',
                          style: GoogleFonts.bebasNeue(
                            fontSize: 18, letterSpacing: 3, color: Colors.white,
                          ),
                        ),
                      ),
                      // Rank items
                      ...allRanks.map((rank) {
                        final isCurrent = rank.level == user.currentRank.level;
                        final isGold = rank.level == 10;
                        return _RankItem(rank: rank, isCurrent: isCurrent, isGold: isGold);
                      }),
                    ],
                  ),
                ),
              ],
            )
            .animate().fadeIn(duration: 400.ms, delay: 250.ms),
          ),

          // Shop
          SliverToBoxAdapter(
            child: Column(
              children: [
                SectionHeader(title: 'KRUSHKA SHOP', actionLabel: 'ALL ITEMS →'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.1,
                    ),
                    itemCount: shopItems.length,
                    itemBuilder: (context, index) {
                      final item = shopItems[index];
                      final isOwned = user.ownedShopItems.contains(item.id);
                      return _ShopCard(item: item, isOwned: isOwned);
                    },
                  ),
                ),
              ],
            )
            .animate().fadeIn(duration: 400.ms, delay: 350.ms),
          ),

          const SliverToBoxAdapter(child: Gap(24)),
        ],
      ),
    );
  }
}

class _ProfileHero extends StatelessWidget {
  final UserModel user;

  const _ProfileHero({required this.user});

  @override
  Widget build(BuildContext context) {
    return DarkGridBackground(
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Avatar
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 80, height: 80,
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: AppShadows.accentGlow,
                        ),
                        child: const Center(child: Text('🎮', style: TextStyle(fontSize: 38))),
                      ),
                      Positioned(
                        bottom: -8, right: -8,
                        child: Container(
                          width: 28, height: 28,
                          decoration: BoxDecoration(
                            color: AppColors.dark,
                            border: Border.all(color: AppColors.accent, width: 2),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${user.currentRank.level}',
                              style: GoogleFonts.bebasNeue(
                                fontSize: 14, color: AppColors.accent,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Gap(16),

                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.nickname.toUpperCase(),
                          style: GoogleFonts.bebasNeue(
                            fontSize: 30, letterSpacing: 4, color: Colors.white,
                          ),
                        ),
                        Text(
                          '⚡ ${user.currentRank.name.toUpperCase()} · RANK ${user.currentRank.level}',
                          style: GoogleFonts.spaceMono(
                            fontSize: 10, color: AppColors.accent, letterSpacing: 1.2,
                          ),
                        ),
                        Text(
                          user.email,
                          style: GoogleFonts.spaceMono(
                            fontSize: 9, color: Colors.white.withOpacity(0.25), letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const Gap(16),

              // Currency display
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.yellow.withOpacity(0.08),
                  border: Border.all(color: AppColors.yellow.withOpacity(0.2)),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    const Text('🍾', style: TextStyle(fontSize: 22)),
                    const Gap(8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${user.currency}',
                          style: GoogleFonts.bebasNeue(
                            fontSize: 26, letterSpacing: 2, color: AppColors.yellow,
                          ),
                        ),
                        Text(
                          'КРЫШКИ AVAILABLE',
                          style: GoogleFonts.spaceMono(
                            fontSize: 9, color: Colors.white.withOpacity(0.35), letterSpacing: 1,
                          ),
                        ),
                      ],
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

class _PStat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _PStat({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border(
          top: BorderSide(color: color, width: 3),
          left: BorderSide(color: AppColors.line, width: 1.5),
          right: BorderSide(color: AppColors.line, width: 1.5),
          bottom: BorderSide(color: AppColors.line, width: 1.5),
        ),
        boxShadow: AppShadows.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: GoogleFonts.bebasNeue(fontSize: 28, color: color, letterSpacing: 1)),
          const Gap(4),
          Text(label.toUpperCase(), style: GoogleFonts.spaceMono(fontSize: 8, color: AppColors.muted, letterSpacing: 1)),
        ],
      ),
    );
  }
}

class _RankItem extends StatelessWidget {
  final UserRank rank;
  final bool isCurrent;
  final bool isGold;

  const _RankItem({required this.rank, required this.isCurrent, required this.isGold});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isCurrent
            ? const Color(0xFFFFF8F5)
            : isGold
                ? const Color(0xFFFFFAE8)
                : Colors.transparent,
        border: const Border(bottom: BorderSide(color: AppColors.line, width: 1.5)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            child: Text(
              '${rank.level}',
              textAlign: TextAlign.center,
              style: GoogleFonts.bebasNeue(
                fontSize: 20,
                color: isCurrent
                    ? AppColors.accent
                    : isGold
                        ? const Color(0xFFF5A500)
                        : AppColors.line2,
              ),
            ),
          ),
          const Gap(12),
          Text(rank.emoji, style: const TextStyle(fontSize: 22)),
          const Gap(12),
          Expanded(
            child: Text(
              rank.name,
              style: GoogleFonts.dmSans(
                fontSize: isCurrent ? 14 : 13,
                fontWeight: isCurrent || isGold ? FontWeight.w700 : FontWeight.w600,
                color: isCurrent
                    ? AppColors.dark
                    : isGold
                        ? const Color(0xFFA07800)
                        : AppColors.muted,
              ),
            ),
          ),
          Text(
            rank.xpRequired >= 1000
                ? '${(rank.xpRequired / 1000).toStringAsFixed(0)}K XP'
                : '${rank.xpRequired} XP',
            style: GoogleFonts.spaceMono(
              fontSize: 9,
              color: isCurrent
                  ? AppColors.accent
                  : isGold
                      ? const Color(0xFFF5A500)
                      : AppColors.muted,
            ),
          ),
          if (isCurrent) ...[
            const Gap(8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.1),
                border: Border.all(color: AppColors.accent.withOpacity(0.2)),
                borderRadius: BorderRadius.circular(2),
              ),
              child: Text(
                'YOU',
                style: GoogleFonts.spaceMono(fontSize: 8, color: AppColors.accent),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ShopCard extends StatelessWidget {
  final ShopItem item;
  final bool isOwned;

  const _ShopCard({required this.item, required this.isOwned});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isOwned ? AppColors.green.withOpacity(0.3) : AppColors.line,
          width: 1.5,
        ),
        boxShadow: AppShadows.sm,
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(item.emoji, style: const TextStyle(fontSize: 32)),
                const Gap(8),
                Text(
                  item.name.toUpperCase(),
                  style: GoogleFonts.dmSans(
                    fontSize: 11, fontWeight: FontWeight.w700,
                    color: AppColors.dark, letterSpacing: 0.4,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                ),
                const Gap(8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.yellow.withOpacity(0.1),
                    border: Border.all(color: AppColors.yellow.withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '🍾 ${item.price}',
                    style: GoogleFonts.bebasNeue(
                      fontSize: 16, color: const Color(0xFFA07800),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isOwned)
            Positioned(
              top: 8, right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                color: AppColors.green,
                child: Text(
                  'OWNED',
                  style: GoogleFonts.spaceMono(fontSize: 7, color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
