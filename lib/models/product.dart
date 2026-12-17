import 'package:flutter/material.dart';

class Product {
  final String id;
  final String name;
  final String subtitle;
  final String category;
  final String? imageAsset;
  final String? imageUrl;
  final int? score;
  final String carbon;
  final String plastic;
  final String potential;
  final String packaging;
  final String explanation;
  final String? barcode;
  final String note;

  const Product({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.category,
    this.barcode,
    this.imageAsset,
    this.imageUrl,
    this.score,
    this.carbon = '',
    this.plastic = '',
    this.potential = '',
    this.packaging = '',
    this.explanation = '',
    this.note = '',
  });

  /// Derives a display icon from the product category so the model stays serializable.
  IconData get icon {
    switch (category.toLowerCase()) {
      case 'soap':
      case 'detergent':
        return Icons.water_drop_outlined;
      case 't-shirts':
      case 'apparel':
        return Icons.checkroom_outlined;
      case 'food':
        return Icons.inventory_2_outlined;
      default:
        return Icons.eco_outlined;
    }
  }

  /// Parses a product record returned by Open Food Facts REST API.
  factory Product.fromJson(Map<String, dynamic> json) {
    final code = _readString(json['code']) ??
        _readString(json['_id']) ??
        DateTime.now().millisecondsSinceEpoch.toString();

    final name = _readString(json['product_name']) ??
        _readString(json['product_name_en']) ??
        _readString(json['generic_name']) ??
        'Unnamed product';

    final brands = _readString(json['brands']) ?? '';
    final quantity = _readString(json['quantity']) ?? '';
    final rawCategories = _readString(json['categories']) ?? '';
    final rawPackaging = _readString(json['packaging']) ?? '';

    final category = _inferCategory('$name $rawCategories');
    final packaging = _cleanPackaging(rawPackaging);

    final subtitleParts = <String>[
      if (quantity.isNotEmpty) quantity,
      if (brands.isNotEmpty) brands.split(',').first.trim(),
      if (quantity.isEmpty && brands.isEmpty) category,
    ];
    final subtitle = subtitleParts.join(' · ');

    final score = _parseEcoScore(json, packaging);
    final carbon = _estimateCarbon(score, category);
    final plastic = _estimatePlastic(packaging, score);
    final imageUrl = _readString(json['image_front_small_url']) ??
        _readString(json['image_small_url']) ??
        _readString(json['image_url']);

    final explanation =
        'Estimated from retrieved product fields (packaging: $packaging, '
        'category: $category${score != null ? ', eco-score: $score/100' : ''}).';

    return Product(
      id: code,
      name: name,
      subtitle: subtitle,
      category: category,
      barcode: code,
      imageUrl: imageUrl,
      score: score,
      carbon: carbon,
      plastic: plastic,
      packaging: packaging,
      explanation: explanation,
    );
  }

  /// Parses a Firestore document map into a [Product] model.
  factory Product.fromMap(Map<String, dynamic> map, {String? id}) {
    final rawBarcode = map['barcode'];
    return Product(
      id: id ?? _readString(map['id']) ?? '',
      name: _readString(map['name']) ?? 'Unnamed product',
      subtitle: _readString(map['subtitle']) ?? '',
      category: _readString(map['category']) ?? 'Food',
      barcode: rawBarcode?.toString(),
      imageAsset: _readString(map['imageAsset']),
      imageUrl: _readString(map['imageUrl']),
      score: _readInt(map['score']),
      carbon: _readString(map['carbon']) ?? '0.50–1.00 kg',
      plastic: _readString(map['plastic']) ?? '15–25 g',
      potential: _readString(map['potential']) ?? '',
      packaging: _readString(map['packaging']) ?? 'Standard packaging',
      explanation: _readString(map['explanation']) ?? '',
      note: _readString(map['note']) ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'subtitle': subtitle,
      'category': category,
      'barcode': barcode,
      'imageAsset': imageAsset,
      'imageUrl': imageUrl,
      'score': score,
      'carbon': carbon,
      'plastic': plastic,
      'potential': potential,
      'packaging': packaging,
      'explanation': explanation,
      'note': note,
    };
  }

  Map<String, dynamic> toJson() => toMap();

  Product copyWith({
    String? id,
    String? name,
    String? subtitle,
    String? category,
    String? barcode,
    String? imageAsset,
    String? imageUrl,
    int? score,
    String? carbon,
    String? plastic,
    String? potential,
    String? packaging,
    String? explanation,
    String? note,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      subtitle: subtitle ?? this.subtitle,
      category: category ?? this.category,
      barcode: barcode ?? this.barcode,
      imageAsset: imageAsset ?? this.imageAsset,
      imageUrl: imageUrl ?? this.imageUrl,
      score: score ?? this.score,
      carbon: carbon ?? this.carbon,
      plastic: plastic ?? this.plastic,
      potential: potential ?? this.potential,
      packaging: packaging ?? this.packaging,
      explanation: explanation ?? this.explanation,
      note: note ?? this.note,
    );
  }

  static String? _readString(dynamic value) {
    if (value == null) return null;
    final str = value.toString().trim();
    return str.isEmpty ? null : str;
  }

  static int? _readInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.round();
    return int.tryParse(value.toString());
  }

  static String _inferCategory(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('soap') ||
        lower.contains('detergent') ||
        lower.contains('shampoo') ||
        lower.contains('wash') ||
        lower.contains('clean')) {
      return 'Soap';
    }
    if (lower.contains('shirt') ||
        lower.contains('cotton') ||
        lower.contains('apparel') ||
        lower.contains('clothing')) {
      return 'T-shirts';
    }
    return 'Food';
  }

  static String _cleanPackaging(String raw) {
    if (raw.isEmpty) return 'Standard packaging';
    final first = raw.split(',').first.trim();
    final cleaned = first.replaceFirst(RegExp(r'^[a-z]{2}:'), '');
    if (cleaned.isEmpty) return 'Standard packaging';
    return cleaned[0].toUpperCase() + cleaned.substring(1);
  }

  static int? _parseEcoScore(Map<String, dynamic> json, String packaging) {
    final direct = _readInt(json['ecoscore_score']);
    if (direct != null && direct >= 0 && direct <= 100) return direct;

    final grade = _readString(json['ecoscore_grade'])?.toLowerCase();
    switch (grade) {
      case 'a':
        return 86;
      case 'b':
        return 74;
      case 'c':
        return 58;
      case 'd':
        return 42;
      case 'e':
        return 28;
    }

    final lowerPack = packaging.toLowerCase();
    if (lowerPack.contains('paper') ||
        lowerPack.contains('cardboard') ||
        lowerPack.contains('carton')) {
      return 76;
    }
    if (lowerPack.contains('glass')) return 68;
    if (lowerPack.contains('refill') || lowerPack.contains('pouch')) return 78;
    if (lowerPack.contains('plastic') || lowerPack.contains('pet')) return 44;
    return 55;
  }

  static String _estimateCarbon(int? score, String category) {
    final s = score ?? 55;
    if (s >= 80) return '0.30–0.55 kg';
    if (s >= 65) return '0.50–0.85 kg';
    if (s >= 50) return '0.75–1.20 kg';
    return category == 'T-shirts' ? '2.50–4.00 kg' : '1.00–1.60 kg';
  }

  static String _estimatePlastic(String packaging, int? score) {
    final lower = packaging.toLowerCase();
    if (lower.contains('paper') ||
        lower.contains('carton') ||
        lower.contains('cardboard')) {
      return '2–6 g';
    }
    if (lower.contains('glass')) return '5–10 g';
    if (lower.contains('refill') || lower.contains('pouch')) return '6–12 g';
    final s = score ?? 55;
    if (s >= 75) return '8–14 g';
    if (s >= 55) return '18–28 g';
    return '32–45 g';
  }
}
