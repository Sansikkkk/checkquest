import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: SectionHeader(title: 'GLOBAL INTEL'),
            ),

            // Spending chart
            SliverToBoxAdapter(
              child: _SpendingChart()
              .animate().fadeIn(duration: 400.ms, delay: 100.ms),
            ),

            const SliverToBoxAdapter(child: Gap(12)),

            // Macros pie
            SliverToBoxAdapter(
              child: _MacrosChart()
              .animate().fadeIn(duration: 400.ms, delay: 200.ms),
            ),

            const SliverToBoxAdapter(child: Gap(12)),

            // Protein bar chart
            SliverToBoxAdapter(
              child: _ProteinBarChart()
              .animate().fadeIn(duration: 400.ms, delay: 300.ms),
            ),

            const SliverToBoxAdapter(child: Gap(12)),

            // Leaderboard
            SliverToBoxAdapter(
              child: _GlobalLeaderboard()
              .animate().fadeIn(duration: 400.ms, delay: 400.ms),
            ),

            const SliverToBoxAdapter(child: Gap(24)),
          ],
        ),
      ),
    );
  }
}

// ─── SPENDING CHART ──────────────────────────────────────────
class _SpendingChart extends StatelessWidget {
  final _data = const [42.0, 95.0, 28.0, 189.0, 75.0, 55.0, 120.0];
  final _labels = const ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'TODAY'];

  @override
  Widget build(BuildContext context) {
    return _ChartCard(
      title: 'SPENDING',
      accent: '7 DAYS',
      child: Column(
        children: [
          SizedBox(
            height: 100,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 220,
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx >= _labels.length) return const SizedBox();
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            _labels[idx],
                            style: GoogleFonts.spaceMono(
                              fontSize: 7,
                              color: idx == 6 ? AppColors.accent : AppColors.muted,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 50,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: AppColors.line,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: _data.asMap().entries.map((e) {
                  final isToday = e.key == 6;
                  return BarChartGroupData(
                    x: e.key,
                    barRods: [
                      BarChartRodData(
                        toY: e.value,
                        width: 20,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: isToday
                              ? [AppColors.accent2.withOpacity(0.5), AppColors.accent2]
                              : [AppColors.line, AppColors.line2],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
              swapAnimationDuration: const Duration(milliseconds: 600),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── MACROS PIE CHART ────────────────────────────────────────
class _MacrosChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _ChartCard(
      title: 'YOUR',
      accent: 'MACROS THIS MONTH',
      child: Row(
        children: [
          SizedBox(
            width: 120, height: 120,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 30,
                sections: [
                  PieChartSectionData(
                    color: AppColors.blue,
                    value: 31,
                    title: '',
                    radius: 24,
                  ),
                  PieChartSectionData(
                    color: AppColors.accent2,
                    value: 24,
                    title: '',
                    radius: 24,
                  ),
                  PieChartSectionData(
                    color: AppColors.yellow,
                    value: 45,
                    title: '',
                    radius: 24,
                  ),
                ],
              ),
            ),
          ),
          const Gap(20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MacroLegendItem(color: AppColors.blue,    label: 'Protein', pct: 31),
              const Gap(10),
              _MacroLegendItem(color: AppColors.accent2, label: 'Fat',     pct: 24),
              const Gap(10),
              _MacroLegendItem(color: AppColors.yellow,  label: 'Carbs',   pct: 45),
            ],
          ),
        ],
      ),
    );
  }
}

class _MacroLegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final int pct;

  const _MacroLegendItem({required this.color, required this.label, required this.pct});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const Gap(10),
        Text(label, style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ink)),
        const Gap(8),
        Text('$pct%', style: GoogleFonts.bebasNeue(fontSize: 22, color: color)),
      ],
    );
  }
}

// ─── PROTEIN BAR CHART ───────────────────────────────────────
class _ProteinBarChart extends StatelessWidget {
  final _items = const [
    ('CHICKEN', 0.95, '47g/100g'),
    ('TUNA',    0.80, '29g/100g'),
    ('EGGS',    0.60, '13g/100g'),
    ('TVOROG',  0.50, '11g/100g'),
    ('GOUDA',   0.44, '10g/100g'),
  ];

  @override
  Widget build(BuildContext context) {
    return _ChartCard(
      title: 'TOP PROTEIN',
      accent: 'PRODUCTS',
      child: Column(
        children: _items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              SizedBox(
                width: 52,
                child: Text(
                  item.$1,
                  textAlign: TextAlign.right,
                  style: GoogleFonts.spaceMono(fontSize: 9, color: AppColors.muted),
                ),
              ),
              const Gap(10),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: Stack(
                    children: [
                      Container(height: 20, color: AppColors.line),
                      FractionallySizedBox(
                        widthFactor: item.$2,
                        child: Container(
                          height: 20,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            gradient: LinearGradient(
                              colors: [AppColors.blue, AppColors.blue.withOpacity(0.6)],
                            ),
                          ),
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: 8),
                          child: Text(
                            item.$3,
                            style: GoogleFonts.spaceMono(fontSize: 8, color: Colors.white, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        )).toList(),
      ),
    );
  }
}

// ─── LEADERBOARD ─────────────────────────────────────────────
class _GlobalLeaderboard extends StatelessWidget {
  final _entries = const [
    (1, 'ProteinGod_UA',    '🇺🇦', '4,820g', '★ 4.9'),
    (2, 'MeatMachine_RO',   '🇷🇴', '4,310g', '★ 4.7'),
    (3, 'xX_FOOD_HUNTER',   '🇲🇩', '3,980g', '★ 4.2'),
    (4, 'FitnessFanatic_DE','🇩🇪', '3,750g', '★ 4.5'),
    (5, 'GainzHunter_PL',   '🇵🇱', '3,500g', '★ 4.3'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.line, width: 1.5),
          boxShadow: AppShadows.sm,
        ),
        child: Column(
          children: [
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
                '🏆 TOP 10 · PROTEIN KINGS (GLOBAL)',
                style: GoogleFonts.bebasNeue(fontSize: 16, letterSpacing: 3, color: Colors.white),
              ),
            ),
            ..._entries.map((e) {
              final isMe = e.$2 == 'xX_FOOD_HUNTER';
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isMe ? const Color(0xFFFFF8F5) : Colors.transparent,
                  border: const Border(bottom: BorderSide(color: AppColors.line, width: 1.5)),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 26,
                      child: Text(
                        '${e.$1}',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.bebasNeue(
                          fontSize: 22,
                          color: e.$1 == 1 ? const Color(0xFFF5A500)
                              : e.$1 == 2 ? const Color(0xFF888888)
                              : e.$1 == 3 ? const Color(0xFFB07030)
                              : AppColors.line2,
                        ),
                      ),
                    ),
                    const Gap(12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.$2,
                            style: GoogleFonts.dmSans(
                              fontSize: 14, fontWeight: FontWeight.w700,
                              color: isMe ? AppColors.accent : AppColors.dark,
                            ),
                          ),
                          Text(
                            '${e.$3}${isMe ? ' · YOU' : ''}',
                            style: GoogleFonts.spaceMono(
                              fontSize: 9,
                              color: isMe ? AppColors.accent.withOpacity(0.7) : AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          e.$4,
                          style: GoogleFonts.bebasNeue(
                            fontSize: 18, color: isMe ? AppColors.accent : AppColors.blue,
                          ),
                        ),
                        Text(
                          e.$5,
                          style: GoogleFonts.spaceMono(fontSize: 9, color: AppColors.green),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

// ─── SHARED CHART CARD WRAPPER ───────────────────────────────
class _ChartCard extends StatelessWidget {
  final String title;
  final String accent;
  final Widget child;

  const _ChartCard({required this.title, required this.accent, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.line, width: 1.5),
          boxShadow: AppShadows.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Row(
                children: [
                  Text(title, style: GoogleFonts.bebasNeue(fontSize: 16, letterSpacing: 3, color: AppColors.dark)),
                  const Gap(6),
                  Text(accent, style: GoogleFonts.bebasNeue(fontSize: 16, letterSpacing: 3, color: AppColors.accent)),
                ],
              ),
            ),
            Container(
              height: 1.5, color: AppColors.line,
              margin: const EdgeInsets.only(top: 12),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}
