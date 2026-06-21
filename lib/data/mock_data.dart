import '../models/models.dart';

class MockData {
  static final UserModel user = UserModel(
    id: 'user-001',
    nickname: 'FOOD_HUNTER',
    email: 'agent@checkquest.com',
    accountLevel: 7,
    totalXp: 6700,
    currency: 2480,
    receipts: receipts,
    ownedShopItems: ['bg_dark'],
    createdAt: DateTime(2026, 1, 15),
  );

  static final List<Receipt> receipts = [
    Receipt(
      id: 'mock-001',
      storeName: 'Kaufland',
      date: DateTime(2026, 3, 12),
      products: _kauflandProducts,
      totalAmount: 189.50,
      discountAmount: 23.50,
      xpEarned: 340,
      currencyEarned: 85,
      suggestedRecipes: _recipes,
    ),
    Receipt(
      id: 'mock-002',
      storeName: 'Green Hills',
      date: DateTime(2026, 3, 11),
      products: _greenHillsProducts,
      totalAmount: 95.20,
      discountAmount: 0,
      xpEarned: 280,
      currencyEarned: 70,
      suggestedRecipes: [],
    ),
    Receipt(
      id: 'mock-003',
      storeName: 'Metro Cash&Carry',
      date: DateTime(2026, 3, 10),
      products: _metroProducts,
      totalAmount: 312.00,
      discountAmount: 45.00,
      xpEarned: 180,
      currencyEarned: 45,
      suggestedRecipes: [],
    ),
  ];

  static final List<Product> _kauflandProducts = [
    Product(
      id: 'p001', name: 'Broccoli 500g', price: 12.50,
      tier: ProductTier.common, healthRating: 5.0,
      tags: ['Veggie', 'Organic'], emoji: '🥦',
      xpValue: 60, currencyValue: 15,
      nutrition: const NutritionInfo(proteins: 2.8, fats: 0.4, carbs: 7.0, calories: 34),
    ),
    Product(
      id: 'p002', name: 'Bread Wheat 400g', price: 14.90,
      tier: ProductTier.common, healthRating: 4.0,
      tags: ['Grain', 'Whole Wheat'], emoji: '🍞',
      xpValue: 40, currencyValue: 10,
      nutrition: const NutritionInfo(proteins: 8.0, fats: 1.5, carbs: 48.0, calories: 247),
    ),
    Product(
      id: 'p003', name: 'Cascaval Gouda 250g', price: 39.90,
      tier: ProductTier.rare, healthRating: 3.0,
      tags: ['High Fat', 'Protein'], emoji: '🧀',
      xpValue: 25, currencyValue: 10,
      nutrition: const NutritionInfo(proteins: 25.0, fats: 28.0, carbs: 2.0, calories: 356),
    ),
    Product(
      id: 'p004', name: 'Eggs Farm 10 buc', price: 28.50,
      tier: ProductTier.rare, healthRating: 5.0,
      tags: ['High Protein', 'Natural'], emoji: '🥚',
      xpValue: 55, currencyValue: 14,
      nutrition: const NutritionInfo(proteins: 13.0, fats: 11.0, carbs: 1.1, calories: 155),
    ),
    Product(
      id: 'p005', name: 'Lays Classic 200g', price: 22.90,
      tier: ProductTier.trash, healthRating: 1.0,
      tags: ['Junk Food', 'High Salt'], emoji: '🍟',
      xpValue: 80, currencyValue: 0,
      nutrition: const NutritionInfo(proteins: 7.0, fats: 34.0, carbs: 52.0, calories: 536),
    ),
    Product(
      id: 'p006', name: 'Mere Golden 1kg', price: 18.00,
      tier: ProductTier.common, healthRating: 4.5,
      tags: ['Fruit', 'Vitamins'], emoji: '🍎',
      xpValue: 35, currencyValue: 9,
      nutrition: const NutritionInfo(proteins: 0.3, fats: 0.2, carbs: 14.0, calories: 52),
    ),
    Product(
      id: 'p007', name: 'Piept Pui 1kg', price: 45.00,
      tier: ProductTier.rare, healthRating: 5.0,
      tags: ['High Protein', 'Lean'], emoji: '🍗',
      xpValue: 70, currencyValue: 18,
      nutrition: const NutritionInfo(proteins: 31.0, fats: 3.6, carbs: 0.0, calories: 165),
    ),
  ];

  static final List<Product> _greenHillsProducts = [
    Product(
      id: 'p101', name: 'Spanac 300g', price: 15.00,
      tier: ProductTier.common, healthRating: 5.0,
      tags: ['Veggie', 'Iron'], emoji: '🥬',
      xpValue: 55, currencyValue: 14,
    ),
    Product(
      id: 'p102', name: 'Rosii 500g', price: 12.00,
      tier: ProductTier.common, healthRating: 4.5,
      tags: ['Veggie', 'Vitamins'], emoji: '🍅',
      xpValue: 45, currencyValue: 11,
    ),
    Product(
      id: 'p103', name: 'Tvorog 500g', price: 35.00,
      tier: ProductTier.rare, healthRating: 4.5,
      tags: ['High Protein', 'Dairy'], emoji: '🥛',
      xpValue: 60, currencyValue: 15,
    ),
  ];

  static final List<Product> _metroProducts = [
    Product(
      id: 'p201', name: 'Coca-Cola 2L', price: 25.00,
      tier: ProductTier.trash, healthRating: 0.5,
      tags: ['Sugar', 'Empty Cals'], emoji: '🥤',
      xpValue: 90, currencyValue: 0,
    ),
    Product(
      id: 'p202', name: 'Somon File 400g', price: 89.00,
      tier: ProductTier.rare, healthRating: 5.0,
      tags: ['Omega-3', 'High Protein'], emoji: '🐟',
      xpValue: 80, currencyValue: 20,
      nutrition: const NutritionInfo(proteins: 25.0, fats: 13.0, carbs: 0.0, calories: 208),
    ),
    Product(
      id: 'p203', name: 'Paine Alba 600g', price: 18.00,
      tier: ProductTier.common, healthRating: 3.0,
      tags: ['Grain'], emoji: '🍞',
      xpValue: 20, currencyValue: 5,
    ),
  ];

  static final List<Recipe> _recipes = [
    Recipe(
      name: 'Broccoli Cheese Omelette',
      emoji: '🥗',
      cookTimeMinutes: 15,
      difficulty: 'easy',
      requiredProducts: ['Broccoli', 'Eggs', 'Cascaval'],
    ),
    Recipe(
      name: 'Veggie Egg Scramble',
      emoji: '🥘',
      cookTimeMinutes: 10,
      difficulty: 'easy',
      requiredProducts: ['Eggs', 'Broccoli'],
    ),
    Recipe(
      name: 'Cheese & Apple Toast',
      emoji: '🥪',
      cookTimeMinutes: 5,
      difficulty: 'easy',
      requiredProducts: ['Bread', 'Cascaval', 'Mere'],
    ),
    Recipe(
      name: 'Broccoli Soup',
      emoji: '🍲',
      cookTimeMinutes: 30,
      difficulty: 'medium',
      requiredProducts: ['Broccoli'],
    ),
  ];
}
