import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';
import '../data/mock_data.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = MockData.user;
    final receipts = MockData.receipts;

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            // HUD
            SliverToBoxAdapter(
              child: HudBar(user: user)
              .animate()
              .fadeIn(duration: 400.ms),
            ),

            const SliverToBoxAdapter(child: Gap(14)),

            // Scan CTA
            SliverToBoxAdapter(
              child: ScanCtaCard(onTap: () => context.go('/scan'))
              .animate()
              .fadeIn(duration: 400.ms, delay: 100.ms)
              .slideY(begin: 0.1, end: 0),
            ),

            const SliverToBoxAdapter(child: Gap(12)),

            // Stats row
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(child: StatPill(
                      value: '${user.totalSpent.toStringAsFixed(0)} MDL',
                      label: 'Spent',
                      valueColor: AppColors.accent,
                    )),
                    const Gap(10),
                    Expanded(child: StatPill(
                      value: '${user.receipts.length}',
                      label: 'Receipts',
                      valueColor: AppColors.blue,
                    )),
                    const Gap(10),
                    Expanded(child: StatPill(
                      value: '${user.averageHealthScore.toStringAsFixed(1)}★',
                      label: 'Avg Health',
                      valueColor: AppColors.green,
                    )),
                  ],
                ),
              )
              .animate()
              .fadeIn(duration: 400.ms, delay: 200.ms),
            ),

            // Recent ops header
            SliverToBoxAdapter(
              child: SectionHeader(
                title: 'RECENT OPS',
                actionLabel: 'SEE ALL →',
                onAction: () {},
              )
              .animate()
              .fadeIn(duration: 400.ms, delay: 250.ms),
            ),

            // Receipts list
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final receipt = receipts[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ReceiptCard(
                      receipt: receipt,
                      onTap: () => context.go('/receipt/${receipt.id}'),
                    )
                    .animate()
                    .fadeIn(duration: 400.ms, delay: Duration(milliseconds: 300 + index * 80))
                    .slideX(begin: 0.05, end: 0),
                  );
                },
                childCount: receipts.length,
              ),
            ),

            const SliverToBoxAdapter(child: Gap(20)),
          ],
        ),
      ),
    );
  }
}
