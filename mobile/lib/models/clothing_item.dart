import 'dart:io';

enum ClothingCategory {
  top,
  bottom,
  dress,
  outerwear,
  shoes,
  accessory,
  bag,
  hat,
  jewelry,
}

enum ClothingStyle {
  casual,
  formal,
  sporty,
  elegant,
  streetwear,
  bohemian,
  minimalist,
}

enum ColorFamily {
  red, orange, yellow, green, blue, purple,
  pink, brown, black, white, gray, beige,
}

class ClothingItem {
  final String id;
  final String name;
  final String? imagePath;
  final String? imageUrl;
  final ClothingCategory category;
  final List<ColorFamily> colors;
  final ClothingStyle style;
  final String? brand;
  final double? confidence;
  final DateTime createdAt;
  final Map<String, dynamic>? metadata;

  ClothingItem({
    required this.id,
    required this.name,
    this.imagePath,
    this.imageUrl,
    required this.category,
    required this.colors,
    required this.style,
    this.brand,
    this.confidence,
    DateTime? createdAt,
    this.metadata,
  }) : createdAt = createdAt ?? DateTime.now();

  factory ClothingItem.fromJson(Map<String, dynamic> json) {
    return ClothingItem(
      id: json['id'],
      name: json['name'],
      imagePath: json['imagePath'],
      imageUrl: json['imageUrl'],
      category: ClothingCategory.values.firstWhere(
        (e) => e.name == json['category'],
      ),
      colors: (json['colors'] as List)
          .map((c) => ColorFamily.values.firstWhere((e) => e.name == c))
          .toList(),
      style: ClothingStyle.values.firstWhere(
        (e) => e.name == json['style'],
      ),
      brand: json['brand'],
      confidence: json['confidence']?.toDouble(),
      createdAt: DateTime.parse(json['createdAt']),
      metadata: json['metadata'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'imagePath': imagePath,
      'imageUrl': imageUrl,
      'category': category.name,
      'colors': colors.map((c) => c.name).toList(),
      'style': style.name,
      'brand': brand,
      'confidence': confidence,
      'createdAt': createdAt.toIso8601String(),
      'metadata': metadata,
    };
  }

  File? get imageFile => imagePath != null ? File(imagePath!) : null;
}
