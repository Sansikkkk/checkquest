import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';
import '../data/mock_data.dart';
import '../data/scan_result_store.dart';
import '../services/receipt_parser.dart';

class ReceiptDetailScreen extends StatelessWidget {
  final String receiptId;

  const ReceiptDetailScreen({super.key, required this.receiptId});

  @override
  Widget build(BuildContext context) {
    // If it's a freshly scanned receipt, use real data
    if (receiptId == 'scanned' && ScanResultStore.lastResult != null) {
      return _buildFromScan(context, ScanResultStore.lastResult!);
    }

    // Otherwise use mock data
    final receipt = MockData.receipts.firstWhere(
      (r) => r.id == receiptId,
      orElse: () => MockData.receipts.first,
    );
    return _buildFromReceipt(context, receipt);
  }

  // ─── BUILD FROM REAL SCAN ────────────────────────────────
  Widget _buildFromScan(BuildContext context, ParsedReceiptData data) {
    final receipt = Receipt(
      id: 'scanned',
      storeName: data.storeName,
      date: DateTime.now(),
      products: data.products,
      totalAmount: data.totalAmount,
      discountAmount: data.discountAmount,
      xpEarned: data.xpEarned,
      currencyEarned: data.currencyEarned,
      suggestedRecipes: _suggestRecipes(data.products),
    );
    return _buildFromReceipt(context, receipt);
  }

  // ─── BUILD FROM RECEIPT ───────────────────────────────────
  Widget _buildFromReceipt(BuildContext context, Receipt receipt) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _ReceiptHero(receipt: receipt)
            .animate().fadeIn(duration: 400.ms),
          ),

          SliverToBoxAdapter(
            child: XpEarnedBanner(
              xp: receipt.xpEarned,
              currency: receipt.currencyEarned,
              hasBonus: receipt.healthScore >= 3.5,
            ),
          ),

          // Stats row
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Row(
                children: [
                  Expanded(child: _MiniStat(
                    label: 'COMMON',
                    value: '${receipt.commonCount}',
                    color: AppColors.common,
                  )),
                  const Gap(8),
                  Expanded(child: _MiniStat(
                    label: 'RARE',
                    value: '${receipt.rareCount}',
                    color: AppColors.rare,
                  )),
                  const Gap(8),
                  Expanded(child: _MiniStat(
                    label: 'TRASH',
                    value: '${receipt.trashCount}',
                    color: AppColors.trash,
                  )),
                  const Gap(8),
                  Expanded(child: _MiniStat(
                    label: 'HEALTH',
                    value: '${receipt.healthScore.toStringAsFixed(1)}★',
                    color: AppColors.green,
                  )),
                ],
              ),
            ),
          ),

          // Products header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('PRODUSE', style: AppTextStyles.heading4),
                  Text(
                    '${receipt.products.length} ITEMS',
                    style: GoogleFonts.spaceMono(fontSize: 9, color: AppColors.muted, letterSpacing: 1),
                  ),
                ],
              ),
            ),
          ),

          // Products
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => ProductItemWidget(product: receipt.products[index])
                  .animate()
                  .fadeIn(duration: 300.ms, delay: Duration(milliseconds: 100 + index * 50))
                  .slideX(begin: 0.05, end: 0),
                childCount: receipt.products.length,
              ),
            ),
          ),

          // Recipes
          if (receipt.suggestedRecipes.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border(
                      top: BorderSide(color: AppColors.accent2, width: 3),
                      left: BorderSide(color: AppColors.line, width: 1.5),
                      right: BorderSide(color: AppColors.line, width: 1.5),
                      bottom: BorderSide(color: AppColors.line, width: 1.5),
                    ),
                    boxShadow: AppShadows.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: const BoxDecoration(
                          border: Border(bottom: BorderSide(color: AppColors.line, width: 1.5)),
                        ),
                        child: Text('🍳 CE POȚI GĂTI',
                          style: GoogleFonts.bebasNeue(
                            fontSize: 18, letterSpacing: 3, color: AppColors.accent2)),
                      ),
                      ...receipt.suggestedRecipes.map((r) => RecipeItemWidget(recipe: r)),
                    ],
                  ),
                ),
              ).animate().fadeIn(duration: 400.ms, delay: 400.ms),
            ),

          // Raw text debug (only for scanned)
          if (receiptId == 'scanned' && ScanResultStore.lastResult != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: _RawTextDebug(text: ScanResultStore.lastResult!.rawText),
              ),
            ),

          const SliverToBoxAdapter(child: Gap(24)),
        ],
      ),
    );
  }

  // ─── RECIPE SUGGESTIONS ──────────────────────────────────
  List<Recipe> _suggestRecipes(List<Product> products) {
    final names = products.map((p) => p.name.toLowerCase()).toList();
    final recipes = <Recipe>[];

    if (_has(names, ['broccoli', 'ou', 'cascaval', 'branza'])) {
      recipes.add(const Recipe(name: 'Omletă cu Broccoli', emoji: '🥗', cookTimeMinutes: 15, difficulty: 'easy', requiredProducts: []));
    }
    if (_has(names, ['pui', 'chicken', 'rosii', 'tomat'])) {
      recipes.add(const Recipe(name: 'Pui cu Roșii', emoji: '🍲', cookTimeMinutes: 30, difficulty: 'medium', requiredProducts: []));
    }
    if (_has(names, ['ou', 'egg', 'paine', 'bread'])) {
      recipes.add(const Recipe(name: 'Ouă Ochiuri pe Pâine', emoji: '🍳', cookTimeMinutes: 10, difficulty: 'easy', requiredProducts: []));
    }
    if (_has(names, ['somon', 'salmon', 'lamaie', 'lemon'])) {
      recipes.add(const Recipe(name: 'Somon la Cuptor', emoji: '🐟', cookTimeMinutes: 25, difficulty: 'easy', requiredProducts: []));
    }
    if (_has(names, ['paste', 'pasta', 'rosii', 'tomat'])) {
      recipes.add(const Recipe(name: 'Paste cu Sos de Roșii', emoji: '🍝', cookTimeMinutes: 20, difficulty: 'easy', requiredProducts: []));
    }
    if (_has(names, ['morcov', 'carrot', 'ceapa', 'onion'])) {
      recipes.add(const Recipe(name: 'Supă de Legume', emoji: '🥣', cookTimeMinutes: 40, difficulty: 'easy', requiredProducts: []));
    }

    // Generic fallback
    if (recipes.isEmpty && products.where((p) => p.tier == ProductTier.common).isNotEmpty) {
      recipes.add(const Recipe(name: 'Salată Proaspătă', emoji: '🥗', cookTimeMinutes: 10, difficulty: 'easy', requiredProducts: []));
    }

    return recipes.take(4).toList();
  }

  bool _has(List<String> names, List<String> keywords) {
    return keywords.any((kw) => names.any((n) => n.contains(kw)));
  }
}

// ─── RECEIPT HERO ─────────────────────────────────────────────
class _ReceiptHero extends StatelessWidget {
  final Receipt receipt;
  const _ReceiptHero({required this.receipt});

  @override
  Widget build(BuildContext context) {
    return DarkGridBackground(
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.arrow_back_ios, color: AppColors.accent, size: 14),
                    Text('ÎNAPOI', style: GoogleFonts.spaceMono(
                      fontSize: 10, color: AppColors.accent, letterSpacing: 1)),
                  ],
                ),
              ),
              const Gap(12),
              Text('// RECEIPT INTEL //', style: GoogleFonts.spaceMono(
                fontSize: 9, letterSpacing: 2, color: AppColors.accent)),
              const Gap(6),
              Text(
                receipt.storeName.toUpperCase(),
                style: GoogleFonts.bebasNeue(
                  fontSize: 44, letterSpacing: 5, color: Colors.white, height: .95),
              ),
              const Gap(8),
              Row(
                children: [
                  Text('📅 ${_fmtDate(receipt.date)}', style: _metaStyle),
                  const Gap(16),
                  Text('📍 Chișinău', style: _metaStyle),
                ],
              ),
              const Gap(16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.04),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('TOTAL CHELTUIT', style: GoogleFonts.spaceMono(
                          fontSize: 9, letterSpacing: 1.5, color: Colors.white.withOpacity(0.35))),
                        const Gap(4),
                        RichText(
                          text: TextSpan(children: [
                            TextSpan(
                              text: receipt.totalAmount.toStringAsFixed(0),
                              style: GoogleFonts.bebasNeue(fontSize: 42, letterSpacing: 2, color: Colors.white),
                            ),
                            TextSpan(
                              text: '.${(receipt.totalAmount % 1 * 100).round().toString().padLeft(2, '0')} MDL',
                              style: GoogleFonts.bebasNeue(fontSize: 20, color: Colors.white.withOpacity(0.5)),
                            ),
                          ]),
                        ),
                      ],
                    ),
                    if (receipt.discountAmount > 0)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('ECONOMISIT', style: GoogleFonts.spaceMono(
                            fontSize: 9, color: Colors.white.withOpacity(0.35), letterSpacing: 1)),
                          Text('${receipt.discountAmount.toStringAsFixed(2)} MDL',
                            style: GoogleFonts.bebasNeue(fontSize: 22, color: const Color(0xFF39FF14))),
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

  TextStyle get _metaStyle => GoogleFonts.spaceMono(
    fontSize: 9, color: Colors.white.withOpacity(0.35), letterSpacing: 1);

  String _fmtDate(DateTime d) {
    const m = ['Ian','Feb','Mar','Apr','Mai','Iun','Iul','Aug','Sep','Oct','Nov','Dec'];
    return '${d.day} ${m[d.month - 1]} ${d.year}';
  }
}

// ─── MINI STAT ────────────────────────────────────────────────
class _MiniStat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _MiniStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(
          top: BorderSide(color: color, width: 3),
          left: BorderSide(color: AppColors.line, width: 1.5),
          right: BorderSide(color: AppColors.line, width: 1.5),
          bottom: BorderSide(color: AppColors.line, width: 1.5),
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(4)),
        boxShadow: AppShadows.sm,
      ),
      child: Column(
        children: [
          Text(value, style: GoogleFonts.bebasNeue(fontSize: 22, color: color)),
          Text(label, style: GoogleFonts.spaceMono(fontSize: 7, color: AppColors.muted, letterSpacing: 0.5)),
        ],
      ),
    );
  }
}

// ─── RAW TEXT DEBUG ──────────────────────────────────────────
class _RawTextDebug extends StatefulWidget {
  final String text;
  const _RawTextDebug({required this.text});

  @override
  State<_RawTextDebug> createState() => _RawTextDebugState();
}

class _RawTextDebugState extends State<_RawTextDebug> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.dark,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('🔍 TEXT OCR BRUT', style: GoogleFonts.spaceMono(
                  fontSize: 10, color: AppColors.accent, letterSpacing: 1)),
                const Spacer(),
                Text(_expanded ? '▲ ASCUNDE' : '▼ ARATĂ',
                  style: GoogleFonts.spaceMono(fontSize: 9, color: Colors.white.withOpacity(0.4))),
              ],
            ),
            if (_expanded) ...[
              const Gap(8),
              Text(widget.text, style: GoogleFonts.spaceMono(
                fontSize: 9, color: Colors.white.withOpacity(0.6), height: 1.6)),
            ],
          ],
        ),
      ),
    );
  }
}
