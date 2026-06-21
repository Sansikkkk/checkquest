import '../models/models.dart';

/// Classifies a product name into tier, emoji, health rating, Xp etc.
class ProductClassifier {

  static ClassifiedProduct classify(String name, double price) {
    final lower = name.toLowerCase();

    // ─── TRASH tier ─────────────────────────────────────────
    if (_matchesAny(lower, _trashKeywords)) {
      return ClassifiedProduct(
        tier: ProductTier.trash,
        emoji: _trashEmoji(lower),
        healthRating: _rand(0.5, 1.5),
        tags: _trashTags(lower),
        xpValue: 80,
        currencyValue: 0,
      );
    }

    // ─── RARE tier ───────────────────────────────────────────
    if (_matchesAny(lower, _rareKeywords)) {
      return ClassifiedProduct(
        tier: ProductTier.rare,
        emoji: _rareEmoji(lower),
        healthRating: _rand(3.0, 5.0),
        tags: _rareTags(lower),
        xpValue: 55,
        currencyValue: 14,
      );
    }

    // ─── COMMON tier (default) ───────────────────────────────
    return ClassifiedProduct(
      tier: ProductTier.common,
      emoji: _commonEmoji(lower),
      healthRating: _rand(3.5, 5.0),
      tags: _commonTags(lower),
      xpValue: 40,
      currencyValue: 10,
    );
  }

  // ─── KEYWORD LISTS ────────────────────────────────────────

  static const _trashKeywords = [
    'chips', 'lays', 'doritos', 'pringles', 'snack', 'biscuiti', 'biscuit',
    'coca', 'cola', 'pepsi', 'fanta', 'sprite', 'monster', 'redbull', 'energy',
    'ciocolata', 'chocolate', 'bomboane', 'candy', 'gummy', 'jeleu',
    'pizza', 'hot dog', 'hamburger', 'burger',
    'napolitane', 'oreo', 'twix', 'snickers', 'bounty', 'kitkat',
    'suc', 'limonada', 'nectar', 'juice concentrate',
    'maioneza', 'ketchup', 'sos', 'condiment',
    'alcool', 'bere', 'vin', 'vodka', 'whisky', 'beer', 'wine',
    'crackers', 'popcorn', 'floricele',
    'ceai instant', 'nescafe', 'cafea instant',
  ];

  static const _rareKeywords = [
    // Protein sources
    'pui', 'chicken', 'piept', 'carne', 'vitel', 'porc', 'beef', 'miel',
    'somon', 'salmon', 'ton', 'tuna', 'peste', 'fish', 'creveti', 'shrimp',
    'oua', 'oua', 'egg', 'eggs',
    'cascaval', 'branza', 'cheese', 'gouda', 'mozzarella', 'parmezan',
    'tvorog', 'cottage', 'ricotta',
    'lapte', 'milk', 'kefir', 'iaurt', 'yogurt',
    'salam', 'sunca', 'mezeluri', 'parizer',
    'nuci', 'nuts', 'migdale', 'almond', 'caju', 'cashew',
    'proteina', 'protein',
    // High carb
    'paste', 'pasta', 'spaghetti', 'macaroane', 'orez', 'rice',
    'faina', 'flour', 'gris', 'ovaz', 'oatmeal',
    'fasole', 'linte', 'naut', 'chickpea',
    // Fats
    'unt', 'butter', 'ulei', 'oil', 'avocado',
    'smantana', 'cream', 'frisca',
  ];

  // ─── EMOJI PICKERS ───────────────────────────────────────

  static String _trashEmoji(String name) {
    if (_m(name, ['chips', 'lays', 'doritos', 'pringles'])) return '🍟';
    if (_m(name, ['coca', 'cola', 'pepsi', 'fanta', 'sprite', 'suc', 'energy'])) return '🥤';
    if (_m(name, ['ciocolata', 'chocolate', 'snickers', 'twix', 'bounty'])) return '🍫';
    if (_m(name, ['biscuit', 'oreo', 'napolitane', 'crackers'])) return '🍪';
    if (_m(name, ['pizza'])) return '🍕';
    if (_m(name, ['bere', 'beer', 'alcool', 'vin', 'wine'])) return '🍺';
    if (_m(name, ['popcorn', 'floricele'])) return '🍿';
    return '🗑️';
  }

  static String _rareEmoji(String name) {
    if (_m(name, ['pui', 'chicken', 'piept'])) return '🍗';
    if (_m(name, ['somon', 'salmon', 'ton', 'tuna', 'peste', 'fish'])) return '🐟';
    if (_m(name, ['oua', 'egg'])) return '🥚';
    if (_m(name, ['cascaval', 'branza', 'cheese', 'gouda', 'mozzarella', 'parmezan'])) return '🧀';
    if (_m(name, ['tvorog', 'cottage', 'iaurt', 'yogurt', 'kefir'])) return '🥛';
    if (_m(name, ['lapte', 'milk'])) return '🥛';
    if (_m(name, ['salam', 'sunca', 'mezeluri', 'parizer'])) return '🥩';
    if (_m(name, ['paste', 'spaghetti', 'macaroane'])) return '🍝';
    if (_m(name, ['orez', 'rice'])) return '🍚';
    if (_m(name, ['nuci', 'nuts', 'migdale', 'almond'])) return '🥜';
    if (_m(name, ['unt', 'butter'])) return '🧈';
    if (_m(name, ['avocado'])) return '🥑';
    if (_m(name, ['carne', 'vitel', 'beef', 'porc'])) return '🥩';
    return '💎';
  }

  static String _commonEmoji(String name) {
    if (_m(name, ['mar', 'mere', 'apple'])) return '🍎';
    if (_m(name, ['banana', 'banan'])) return '🍌';
    if (_m(name, ['portocal', 'orange', 'mandarin', 'clementine'])) return '🍊';
    if (_m(name, ['struguri', 'grape'])) return '🍇';
    if (_m(name, ['capsuni', 'strawberr'])) return '🍓';
    if (_m(name, ['rosii', 'tomat', 'tomato'])) return '🍅';
    if (_m(name, ['morcov', 'carrot'])) return '🥕';
    if (_m(name, ['broccoli'])) return '🥦';
    if (_m(name, ['spanac', 'spinach', 'salata', 'lettuce'])) return '🥬';
    if (_m(name, ['ardei', 'pepper'])) return '🫑';
    if (_m(name, ['castravete', 'cucumber'])) return '🥒';
    if (_m(name, ['ceapa', 'onion', 'usturoi', 'garlic'])) return '🧅';
    if (_m(name, ['cartofi', 'potato'])) return '🥔';
    if (_m(name, ['paine', 'bread', 'franzela', 'baghet'])) return '🍞';
    if (_m(name, ['apa', 'water'])) return '💧';
    if (_m(name, ['lamaie', 'lemon'])) return '🍋';
    if (_m(name, ['ciuperci', 'mushroom'])) return '🍄';
    if (_m(name, ['dovlecel', 'zucchini'])) return '🥒';
    return '🛒';
  }

  // ─── TAG PICKERS ─────────────────────────────────────────

  static List<String> _trashTags(String name) {
    if (_m(name, ['chips', 'lays', 'snack', 'popcorn'])) return ['Junk Food', 'High Salt'];
    if (_m(name, ['coca', 'cola', 'pepsi', 'fanta', 'suc'])) return ['Sugar', 'Empty Cals'];
    if (_m(name, ['ciocolata', 'bomboane', 'candy'])) return ['Sugar', 'Junk Food'];
    if (_m(name, ['bere', 'vin', 'alcool'])) return ['Alcohol', 'Empty Cals'];
    return ['Junk Food', 'Unhealthy'];
  }

  static List<String> _rareTags(String name) {
    if (_m(name, ['pui', 'chicken', 'piept', 'carne', 'vitel', 'beef'])) return ['High Protein', 'Lean'];
    if (_m(name, ['somon', 'ton', 'tuna', 'peste', 'fish'])) return ['Omega-3', 'High Protein'];
    if (_m(name, ['oua', 'egg'])) return ['High Protein', 'Natural'];
    if (_m(name, ['cascaval', 'branza', 'cheese'])) return ['High Fat', 'Protein'];
    if (_m(name, ['tvorog', 'iaurt', 'yogurt'])) return ['High Protein', 'Dairy'];
    if (_m(name, ['lapte', 'milk', 'kefir'])) return ['Dairy', 'Calcium'];
    if (_m(name, ['paste', 'orez', 'faina'])) return ['High Carb', 'Energy'];
    if (_m(name, ['nuci', 'migdale', 'nuts'])) return ['Healthy Fats', 'Protein'];
    return ['High Protein', 'Nutrient'];
  }

  static List<String> _commonTags(String name) {
    if (_m(name, ['mar', 'banana', 'portocal', 'capsuni', 'struguri', 'lamaie'])) return ['Fruit', 'Vitamins'];
    if (_m(name, ['broccoli', 'spanac', 'salata', 'rosii', 'ardei', 'morcov'])) return ['Veggie', 'Vitamins'];
    if (_m(name, ['paine', 'bread', 'franzela'])) return ['Grain', 'Energy'];
    if (_m(name, ['apa', 'water'])) return ['Hydration', 'Essential'];
    if (_m(name, ['cartofi', 'potato'])) return ['Veggie', 'Carbs'];
    return ['Natural', 'Healthy'];
  }

  // ─── HELPERS ─────────────────────────────────────────────

  static bool _matchesAny(String text, List<String> keywords) {
    return keywords.any((kw) => text.contains(kw));
  }

  static bool _m(String text, List<String> keywords) {
    return keywords.any((kw) => text.contains(kw));
  }

  /// Returns a deterministic-ish value in range based on string hash
  static double _rand(double min, double max) {
    return min + (max - min) * 0.6; // safe middle value
  }
}

class ClassifiedProduct {
  final ProductTier tier;
  final String emoji;
  final double healthRating;
  final List<String> tags;
  final int xpValue;
  final int currencyValue;

  const ClassifiedProduct({
    required this.tier,
    required this.emoji,
    required this.healthRating,
    required this.tags,
    required this.xpValue,
    required this.currencyValue,
  });
}
