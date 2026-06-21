import '../models/models.dart';
import 'product_classifier.dart';
import 'package:uuid/uuid.dart';

class ReceiptParser {
  static const _uuid = Uuid();

  static ParsedReceiptData parse(String rawText) {
    final lines = rawText
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final storeName = _extractStoreName(lines);
    final products  = _extractProducts(lines);
    final total     = _extractTotal(lines, products);
    final discount  = _extractDiscount(lines);

    int totalXp = 0;
    int totalCurrency = 0;
    for (final p in products) {
      final xp = p.effectiveXp;
      if (xp > 0) totalXp += xp;
      totalCurrency += p.currencyValue;
    }

    return ParsedReceiptData(
      storeName: storeName,
      products: products,
      totalAmount: total,
      discountAmount: discount,
      xpEarned: totalXp.clamp(0, 99999),
      currencyEarned: totalCurrency,
      rawText: rawText,
    );
  }

  // ─── STORE NAME ───────────────────────────────────────────
  static String _extractStoreName(List<String> lines) {
    const knownStores = [
      'Kaufland', 'Lidl', 'Penny', 'Metro', 'Carrefour',
      'Green Hills', 'Nr.1', 'Linella', 'Mega Image',
      'Fourchette', 'Auchan', 'Spar', 'Profi',
      'La Doi Pasi', 'Moldrethil', 'Crisvan', 'Fidesco',
    ];

    for (final line in lines.take(10)) {
      for (final store in knownStores) {
        if (line.toLowerCase().contains(store.toLowerCase())) return store;
      }
    }

    for (final line in lines.take(6)) {
      final clean = line.trim();
      if (clean.length > 3 &&
          clean == clean.toUpperCase() &&
          !RegExp(r'\d').hasMatch(clean) &&
          !_isSkipLine(clean)) {
        return _toTitleCase(clean);
      }
    }

    return 'Magazin';
  }

  // ─── PRODUCT EXTRACTION ───────────────────────────────────
  //
  // Moldovan receipts use multiple formats:
  //
  // FORMAT A (price inline):
  //   Paine alba 400g              14.50
  //
  // FORMAT B (price on next line with >>):
  //   Biscuiti cu lapte
  //   >> 1.00 x 24.00
  //
  // FORMAT C (buc x price):
  //   RED BULL Bautura
  //   1 buc x 21.50= 21.50 A
  //
  static List<Product> _extractProducts(List<String> lines) {
    final products = <Product>[];

    final priceAtEnd      = RegExp(r'^(.+?)\s{2,}(\d{1,4}[.,]\d{2})\s*[AB]?\s*$');
    final qtyXPrice       = RegExp(r'^[>\*]?\s*(\d+[.,]?\d*)\s*[xX×]\s*(\d{1,4}[.,]\d{2})');
    final bucXPrice       = RegExp(r'^(\d+)\s*buc\s*[xX×]\s*(\d{1,4}[.,]\d{2})[=\-]');
    final standalonePrice = RegExp(r'^\s*(\d{1,4}[.,]\d{2})\s*[AB]?\s*$');

    String? pendingName;

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];

      if (_isSkipLine(line)) {
        pendingName = null;
        continue;
      }

      // FORMAT C: "2 buc x 11.95= ..."
      final bucMatch = bucXPrice.firstMatch(line);
      if (bucMatch != null) {
        final qty   = int.tryParse(bucMatch.group(1)!) ?? 1;
        final price = _parsePrice(bucMatch.group(2)!);
        if (price != null && price > 0 && pendingName != null) {
          products.add(_makeProduct(pendingName!, price, quantity: qty));
          pendingName = null;
        }
        continue;
      }

      // FORMAT B: ">> 1.00 x 24.00"
      final qtyMatch = qtyXPrice.firstMatch(line);
      if (qtyMatch != null) {
        final price = _parsePrice(qtyMatch.group(2)!);
        if (price != null && price > 0 && pendingName != null) {
          products.add(_makeProduct(pendingName!, price));
          pendingName = null;
        }
        continue;
      }

      // Standalone price line "24.90"
      final standAlone = standalonePrice.firstMatch(line);
      if (standAlone != null && pendingName != null) {
        final price = _parsePrice(standAlone.group(1)!);
        if (price != null && price > 0 && price < 10000) {
          products.add(_makeProduct(pendingName!, price));
          pendingName = null;
          continue;
        }
      }

      // FORMAT A: "Name      price" inline
      final inlineMatch = priceAtEnd.firstMatch(line);
      if (inlineMatch != null) {
        final name  = inlineMatch.group(1)!.trim();
        final price = _parsePrice(inlineMatch.group(2)!);
        if (price != null && price > 0 && price < 10000 && name.length > 1) {
          products.add(_makeProduct(name, price));
          pendingName = null;
          continue;
        }
      }

      // Looks like a product name — save as pending
      if (_looksLikeProductName(line)) {
        pendingName = line;
      }
    }

    return _dedup(products);
  }

  // ─── BUILD PRODUCT ────────────────────────────────────────
  static Product _makeProduct(String rawName, double price, {int quantity = 1}) {
    String name = rawName
        .replaceAll(RegExp(r'^\d+\s*[xX×]\s*'), '')
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .replaceAll(RegExp(r'[.\-_*>]+$'), '')
        .trim();

    if (name.isEmpty) name = 'Produs';

    final classified = ProductClassifier.classify(name, price);

    return Product(
      id: _uuid.v4(),
      name: _toTitleCase(name),
      price: price,
      quantity: quantity,
      tier: classified.tier,
      healthRating: classified.healthRating,
      tags: classified.tags,
      emoji: classified.emoji,
      xpValue: classified.xpValue,
      currencyValue: classified.currencyValue,
    );
  }

  // ─── CHECKS ───────────────────────────────────────────────
  static bool _looksLikeProductName(String line) {
    if (line.length < 3 || line.length > 80) return false;
    if (_isSkipLine(line)) return false;
    if (!RegExp(r'[a-zA-ZăâîșțĂÂÎȘȚ]').hasMatch(line)) return false;
    final digits = RegExp(r'\d').allMatches(line).length;
    if (digits > line.length * 0.5) return false;
    if (RegExp(r'^\d{1,4}[.,]\d{2}\s*$').hasMatch(line)) return false;
    return true;
  }

  static bool _isSkipLine(String line) {
    return RegExp(
      r'(total|subtotal|tva|taxa|discount|rest de|numerar|bon\s*nr|'
      r'data:|ora:|casa\s*nr|operator|telefon|adresa|idno|inr\s*n|'
      r'str\.|sat\.|mun\.|terminal|achi\s*tare|rrn:|cod\s*raspuns|'
      r'card de loialitate|utilizat|brut\s*[ab]|tua\s*\d|reusit|'
      r'returnar|articole|casier|multumim|suport|mpos|'
      r'pentru\s*scanare|legislatia|conformitate|autor\s*izare|'
      r'contactless|mastercard|visa|maestro|\*{4,}|#{2,}|'
      r'card:|tip\s*tranz|aid:|subtotal|reducere\s*total)',
      caseSensitive: false,
    ).hasMatch(line);
  }

  // ─── TOTAL ────────────────────────────────────────────────
  static double _extractTotal(List<String> lines, List<Product> products) {
    final patterns = [
      RegExp(r'total\s*suma[:\s]+(\d{1,4}[.,]\d{2})', caseSensitive: false),
      RegExp(r'total\s*lei[:\s]+(\d{1,4}[.,]\d{2})', caseSensitive: false),
      RegExp(r'(total|suma\s*de\s*plata|de\s*plata)[:\s=]+(\d{1,4}[.,]\d{2})', caseSensitive: false),
    ];

    for (final line in lines) {
      for (final pattern in patterns) {
        final m = pattern.firstMatch(line);
        if (m != null) {
          final group = m.groupCount >= 2 ? m.group(2) : m.group(1);
          final v = _parsePrice(group ?? '');
          if (v != null && v > 0) return v;
        }
      }
    }

    // Fallback: look for "60.95 MDL" pattern
    final mdlPattern = RegExp(r'(\d{1,4}[.,]\d{2})\s*MDL', caseSensitive: false);
    for (final line in lines) {
      final m = mdlPattern.firstMatch(line);
      if (m != null) {
        final v = _parsePrice(m.group(1)!);
        if (v != null && v > 0) return v;
      }
    }

    if (products.isNotEmpty) {
      return products.fold(0.0, (s, p) => s + p.price * p.quantity);
    }
    return 0.0;
  }

  // ─── DISCOUNT ─────────────────────────────────────────────
  static double _extractDiscount(List<String> lines) {
    final patterns = [
      RegExp(r'reducere\s*[-–]\s*(\d+[.,]\d+)', caseSensitive: false),
      RegExp(r'(reducere|discount|economie)[:\s]+(\d{1,4}[.,]\d{2})', caseSensitive: false),
    ];

    for (final line in lines) {
      for (final pattern in patterns) {
        final m = pattern.firstMatch(line);
        if (m != null) {
          final group = m.groupCount >= 2 ? m.group(2) : m.group(1);
          final v = _parsePrice(group ?? '');
          if (v != null && v > 0) return v;
        }
      }
    }
    return 0.0;
  }

  // ─── UTILS ────────────────────────────────────────────────
  static double? _parsePrice(String s) =>
      double.tryParse(s.replaceAll(',', '.').trim());

  static String _toTitleCase(String text) {
    return text.split(' ').map((w) {
      if (w.isEmpty) return w;
      return '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}';
    }).join(' ');
  }

  static List<Product> _dedup(List<Product> products) {
    final seen = <String>{};
    return products.where((p) {
      final key = '${p.name}_${p.price}';
      return seen.add(key);
    }).toList();
  }
}

// ─── RESULT DTO ───────────────────────────────────────────────
class ParsedReceiptData {
  final String storeName;
  final List<Product> products;
  final double totalAmount;
  final double discountAmount;
  final int xpEarned;
  final int currencyEarned;
  final String rawText;

  const ParsedReceiptData({
    required this.storeName,
    required this.products,
    required this.totalAmount,
    required this.discountAmount,
    required this.xpEarned,
    required this.currencyEarned,
    required this.rawText,
  });
}
