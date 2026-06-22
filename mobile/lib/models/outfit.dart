import 'clothing_item.dart';

enum OutfitOccasion {
  work,
  date,
  casual,
  party,
  gym,
  travel,
  wedding,
  interview,
}

enum OutfitSeason {
  spring,
  summer,
  fall,
  winter,
  allSeason,
}

class Outfit {
  final String id;
  final String name;
  final List<ClothingItem> items;
  final OutfitOccasion occasion;
  final OutfitSeason season;
  final double matchScore;
  final List<String> tags;
  final bool isFavorite;
  final DateTime createdAt;

  Outfit({
    required this.id,
    required this.name,
    required this.items,
    required this.occasion,
    required this.season,
    this.matchScore = 0.0,
    this.tags = const [],
    this.isFavorite = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  ClothingItem? get topItem => items.firstWhere(
    (i) => i.category == ClothingCategory.top,
    orElse: () => items.first,
  );

  ClothingItem? get bottomItem => items.firstWhere(
    (i) => i.category == ClothingCategory.bottom,
    orElse: () => items.first,
  );

  List<ClothingItem> get accessories => items
      .where((i) => i.category == ClothingCategory.accessory ||
          i.category == ClothingCategory.jewelry ||
          i.category == ClothingCategory.hat)
      .toList();

  bool get hasShoes => items.any((i) => i.category == ClothingCategory.shoes);

  factory Outfit.fromJson(Map<String, dynamic> json) {
    return Outfit(
      id: json['id'],
      name: json['name'],
      items: (json['items'] as List)
          .map((i) => ClothingItem.fromJson(i))
          .toList(),
      occasion: OutfitOccasion.values.firstWhere(
        (e) => e.name == json['occasion'],
      ),
      season: OutfitSeason.values.firstWhere(
        (e) => e.name == json['season'],
      ),
      matchScore: json['matchScore']?.toDouble() ?? 0.0,
      tags: List<String>.from(json['tags'] ?? []),
      isFavorite: json['isFavorite'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'items': items.map((i) => i.toJson()).toList(),
      'occasion': occasion.name,
      'season': season.name,
      'matchScore': matchScore,
      'tags': tags,
      'isFavorite': isFavorite,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  Outfit copyWith({
    String? name,
    List<ClothingItem>? items,
    OutfitOccasion? occasion,
    OutfitSeason? season,
    double? matchScore,
    List<String>? tags,
    bool? isFavorite,
  }) {
    return Outfit(
      id: id,
      name: name ?? this.name,
      items: items ?? this.items,
      occasion: occasion ?? this.occasion,
      season: season ?? this.season,
      matchScore: matchScore ?? this.matchScore,
      tags: tags ?? this.tags,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt,
    );
  }
}
