import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// ─── PRODUCT TIER ───────────────────────────────────────────
enum ProductTier { common, rare, trash }

extension ProductTierExt on ProductTier {
  String get label {
    switch (this) {
      case ProductTier.common: return '● COMMON';
      case ProductTier.rare:   return '◆ RARE';
      case ProductTier.trash:  return '✕ TRASH';
    }
  }

  Color get color {
    switch (this) {
      case ProductTier.common: return AppColors.common;
      case ProductTier.rare:   return AppColors.rare;
      case ProductTier.trash:  return AppColors.trash;
    }
  }

  Color get bgColor {
    switch (this) {
      case ProductTier.common: return const Color(0xFFEBFFF2);
      case ProductTier.rare:   return const Color(0xFFEBF0FF);
      case ProductTier.trash:  return const Color(0xFFFFF0F0);
    }
  }

  String get emoji {
    switch (this) {
      case ProductTier.common: return '🌿';
      case ProductTier.rare:   return '💎';
      case ProductTier.trash:  return '🗑️';
    }
  }

  int get xpMultiplier {
    switch (this) {
      case ProductTier.common: return 1;
      case ProductTier.rare:   return 2;
      case ProductTier.trash:  return -1;
    }
  }
}

// ─── PRODUCT MODEL ──────────────────────────────────────────
class Product {
  final String id;
  final String name;
  final double price;
  final int quantity;
  final ProductTier tier;
  final double healthRating; // 0.5 - 5.0
  final List<String> tags;
  final String emoji;
  final int xpValue;
  final int currencyValue;
  final NutritionInfo? nutrition;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    this.quantity = 1,
    required this.tier,
    required this.healthRating,
    required this.tags,
    required this.emoji,
    required this.xpValue,
    required this.currencyValue,
    this.nutrition,
  });

  double get totalPrice => price * quantity;

  // XP after applying tier multiplier
  int get effectiveXp => xpValue * tier.xpMultiplier;

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      price: (json['price'] as num).toDouble(),
      quantity: json['quantity'] ?? 1,
      tier: ProductTier.values.firstWhere(
        (t) => t.name == json['tier'],
        orElse: () => ProductTier.common,
      ),
      healthRating: (json['healthRating'] as num).toDouble(),
      tags: List<String>.from(json['tags'] ?? []),
      emoji: json['emoji'] ?? '🛒',
      xpValue: json['xpValue'] ?? 0,
      currencyValue: json['currencyValue'] ?? 0,
      nutrition: json['nutrition'] != null
          ? NutritionInfo.fromJson(json['nutrition'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'price': price,
    'quantity': quantity,
    'tier': tier.name,
    'healthRating': healthRating,
    'tags': tags,
    'emoji': emoji,
    'xpValue': xpValue,
    'currencyValue': currencyValue,
    'nutrition': nutrition?.toJson(),
  };
}

// ─── NUTRITION INFO ─────────────────────────────────────────
class NutritionInfo {
  final double proteins;   // g per 100g
  final double fats;       // g per 100g
  final double carbs;      // g per 100g
  final double calories;   // kcal per 100g

  const NutritionInfo({
    required this.proteins,
    required this.fats,
    required this.carbs,
    required this.calories,
  });

  factory NutritionInfo.fromJson(Map<String, dynamic> json) => NutritionInfo(
    proteins: (json['proteins'] as num).toDouble(),
    fats: (json['fats'] as num).toDouble(),
    carbs: (json['carbs'] as num).toDouble(),
    calories: (json['calories'] as num).toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'proteins': proteins,
    'fats': fats,
    'carbs': carbs,
    'calories': calories,
  };
}

// ─── RECIPE MODEL ───────────────────────────────────────────
class Recipe {
  final String name;
  final String emoji;
  final int cookTimeMinutes;
  final String difficulty; // easy / medium / hard
  final List<String> requiredProducts;

  const Recipe({
    required this.name,
    required this.emoji,
    required this.cookTimeMinutes,
    required this.difficulty,
    required this.requiredProducts,
  });

  Color get difficultyColor {
    switch (difficulty.toLowerCase()) {
      case 'easy':   return AppColors.green;
      case 'medium': return AppColors.yellow;
      case 'hard':   return AppColors.red;
      default:       return AppColors.muted;
    }
  }
}

// ─── RECEIPT MODEL ──────────────────────────────────────────
class Receipt {
  final String id;
  final String storeName;
  final DateTime date;
  final List<Product> products;
  final double totalAmount;
  final double discountAmount;
  final int xpEarned;
  final int currencyEarned;
  final List<Recipe> suggestedRecipes;

  const Receipt({
    required this.id,
    required this.storeName,
    required this.date,
    required this.products,
    required this.totalAmount,
    this.discountAmount = 0,
    required this.xpEarned,
    required this.currencyEarned,
    this.suggestedRecipes = const [],
  });

  double get healthScore {
    if (products.isEmpty) return 0;
    return products.map((p) => p.healthRating).reduce((a, b) => a + b) / products.length;
  }

  int get commonCount => products.where((p) => p.tier == ProductTier.common).length;
  int get rareCount   => products.where((p) => p.tier == ProductTier.rare).length;
  int get trashCount  => products.where((p) => p.tier == ProductTier.trash).length;
}

// ─── USER RANK ──────────────────────────────────────────────
class UserRank {
  final int level;
  final String name;
  final String emoji;
  final int xpRequired;
  final Color color;

  const UserRank({
    required this.level,
    required this.name,
    required this.emoji,
    required this.xpRequired,
    required this.color,
  });
}

const List<UserRank> allRanks = [
  UserRank(level: 1,  name: 'Chip Rookie',        emoji: '🍟', xpRequired: 0,     color: Color(0xFFFF3A3A)),
  UserRank(level: 2,  name: 'Cookie Cadet',        emoji: '🍪', xpRequired: 500,   color: Color(0xFF888888)),
  UserRank(level: 3,  name: 'Pasta Private',       emoji: '🍝', xpRequired: 1500,  color: Color(0xFFFF6B00)),
  UserRank(level: 4,  name: 'Egg Agent',           emoji: '🥚', xpRequired: 3000,  color: Color(0xFFF5C518)),
  UserRank(level: 5,  name: 'Yogurt Veteran',      emoji: '🥛', xpRequired: 5000,  color: Color(0xFFCC44FF)),
  UserRank(level: 6,  name: 'Chicken Commander',   emoji: '🍗', xpRequired: 7500,  color: Color(0xFFFF9500)),
  UserRank(level: 7,  name: 'Carb Crusher',        emoji: '⚡', xpRequired: 10000, color: Color(0xFF0066FF)),
  UserRank(level: 8,  name: 'Omega Operative',     emoji: '🐟', xpRequired: 15000, color: Color(0xFF00AAFF)),
  UserRank(level: 9,  name: 'Veggie Warlord',      emoji: '🥦', xpRequired: 25000, color: Color(0xFF39FF14)),
  UserRank(level: 10, name: 'Nutrition God',       emoji: '👑', xpRequired: 50000, color: Color(0xFFF5C518)),
];

// ─── USER MODEL ─────────────────────────────────────────────
class UserModel {
  final String id;
  final String nickname;
  final String email;
  final int accountLevel;
  final int totalXp;
  final int currency; // крышки
  final List<Receipt> receipts;
  final List<String> ownedShopItems;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.nickname,
    required this.email,
    this.accountLevel = 0,
    this.totalXp = 0,
    this.currency = 0,
    this.receipts = const [],
    this.ownedShopItems = const [],
    required this.createdAt,
  });

  UserRank get currentRank {
    UserRank rank = allRanks.first;
    for (final r in allRanks) {
      if (totalXp >= r.xpRequired) rank = r;
    }
    return rank;
  }

  UserRank? get nextRank {
    final idx = allRanks.indexOf(currentRank);
    if (idx < allRanks.length - 1) return allRanks[idx + 1];
    return null;
  }

  double get xpProgress {
    final next = nextRank;
    if (next == null) return 1.0;
    final current = currentRank;
    final earned = totalXp - current.xpRequired;
    final needed = next.xpRequired - current.xpRequired;
    return (earned / needed).clamp(0.0, 1.0);
  }

  double get averageHealthScore {
    if (receipts.isEmpty) return 0;
    final allProducts = receipts.expand((r) => r.products).toList();
    if (allProducts.isEmpty) return 0;
    return allProducts.map((p) => p.healthRating).reduce((a, b) => a + b) / allProducts.length;
  }

  double get totalSpent => receipts.fold(0, (sum, r) => sum + r.totalAmount);
}

// ─── SHOP ITEM ──────────────────────────────────────────────
class ShopItem {
  final String id;
  final String name;
  final String emoji;
  final int price;
  final ShopItemType type;

  const ShopItem({
    required this.id,
    required this.name,
    required this.emoji,
    required this.price,
    required this.type,
  });
}

enum ShopItemType { background, nicknameColor, font, avatar }

const List<ShopItem> shopItems = [
  ShopItem(id: 'bg_dark',   name: 'Dark Matter BG',   emoji: '🌑', price: 200,  type: ShopItemType.background),
  ShopItem(id: 'nc_flame',  name: 'Flame Nick Color', emoji: '🔥', price: 500,  type: ShopItemType.nicknameColor),
  ShopItem(id: 'bg_neon',   name: 'Neon Purple BG',   emoji: '💜', price: 350,  type: ShopItemType.background),
  ShopItem(id: 'fn_cyber',  name: 'Cyber Font Pack',  emoji: '🤖', price: 800,  type: ShopItemType.font),
  ShopItem(id: 'bg_gold',   name: 'Gold Rush BG',     emoji: '✨', price: 1200, type: ShopItemType.background),
  ShopItem(id: 'av_robot',  name: 'Robot Avatar',     emoji: '🦾', price: 600,  type: ShopItemType.avatar),
];
