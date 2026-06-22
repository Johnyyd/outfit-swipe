import '../models/clothing_item.dart';
import '../models/outfit.dart';
import 'api_service.dart';

class OutfitRecommender {
  static OutfitRecommender? _instance;
  final ApiService _apiService = ApiService.instance;

  OutfitRecommender._();

  static OutfitRecommender get instance {
    _instance ??= OutfitRecommender._();
    return _instance!;
  }

  Future<List<Outfit>> getRecommendations({
    required List<ClothingItem> wardrobe,
    OutfitOccasion? occasion,
    OutfitSeason? season,
    int limit = 10,
  }) async {
    try {
      final response = await _apiService.post('/outfit/recommend', {
        'wardrobe': wardrobe.map((i) => i.toJson()).toList(),
        'occasion': occasion?.name,
        'season': season?.name,
        'limit': limit,
      });

      final outfits = (response['outfits'] as List)
          .map((o) => Outfit.fromJson(o))
          .toList();

      return outfits;
    } catch (e) {
      return _localRecommendations(wardrobe, occasion, season, limit);
    }
  }

  List<Outfit> _localRecommendations(
    List<ClothingItem> wardrobe,
    OutfitOccasion? occasion,
    OutfitSeason? season,
    int limit,
  ) {
    final tops = wardrobe
        .where((i) => i.category == ClothingCategory.top)
        .toList();
    final bottoms = wardrobe
        .where((i) => i.category == ClothingCategory.bottom)
        .toList();
    final shoes = wardrobe
        .where((i) => i.category == ClothingCategory.shoes)
        .toList();
    final accessories = wardrobe
        .where((i) => i.category == ClothingCategory.accessory ||
            i.category == ClothingCategory.jewelry)
        .toList();

    final outfits = <Outfit>[];

    for (final top in tops) {
      for (final bottom in bottoms) {
        final score = _calculateMatchScore(top, bottom);

        if (score > 0.6) {
          final outfitItems = [top, bottom];

          if (shoes.isNotEmpty) {
            outfitItems.add(shoes.first);
          }

          if (accessories.isNotEmpty) {
            outfitItems.add(accessories.first);
          }

          outfits.add(Outfit(
            id: '${top.id}_${bottom.id}',
            name: '${top.name} + ${bottom.name}',
            items: outfitItems,
            occasion: occasion ?? OutfitOccasion.casual,
            season: season ?? OutfitSeason.allSeason,
            matchScore: score,
            tags: _generateTags(top, bottom),
          ));
        }
      }
    }

    outfits.sort((a, b) => b.matchScore.compareTo(a.matchScore));

    return outfits.take(limit).toList();
  }

  double _calculateMatchScore(ClothingItem top, ClothingItem bottom) {
    double score = 0.0;

    if (top.style == bottom.style) {
      score += 0.4;
    } else if (_areStylesCompatible(top.style, bottom.style)) {
      score += 0.2;
    }

    if (_areColorsCompatible(top.colors, bottom.colors)) {
      score += 0.4;
    } else {
      score += 0.1;
    }

    score += 0.2;

    return score.clamp(0.0, 1.0);
  }

  bool _areStylesCompatible(ClothingStyle style1, ClothingStyle style2) {
    const compatibilityMap = {
      ClothingStyle.casual: [ClothingStyle.streetwear, ClothingStyle.minimalist],
      ClothingStyle.formal: [ClothingStyle.elegant],
      ClothingStyle.sporty: [ClothingStyle.casual, ClothingStyle.streetwear],
      ClothingStyle.elegant: [ClothingStyle.formal, ClothingStyle.minimalist],
      ClothingStyle.streetwear: [ClothingStyle.casual, ClothingStyle.sporty],
      ClothingStyle.bohemian: [ClothingStyle.casual],
      ClothingStyle.minimalist: [ClothingStyle.casual, ClothingStyle.elegant],
    };

    return compatibilityMap[style1]?.contains(style2) ?? false;
  }

  bool _areColorsCompatible(List<ColorFamily> colors1, List<ColorFamily> colors2) {
    const neutralColors = {
      ColorFamily.black,
      ColorFamily.white,
      ColorFamily.gray,
      ColorFamily.beige,
      ColorFamily.brown,
    };

    final hasNeutral1 = colors1.any((c) => neutralColors.contains(c));
    final hasNeutral2 = colors2.any((c) => neutralColors.contains(c));

    if (hasNeutral1 || hasNeutral2) return true;

    return colors1.any((c1) => colors2.any((c2) => _areColorsHarmonious(c1, c2)));
  }

  bool _areColorsHarmonious(ColorFamily c1, ColorFamily c2) {
    const complementary = {
      ColorFamily.red: ColorFamily.green,
      ColorFamily.blue: ColorFamily.orange,
      ColorFamily.yellow: ColorFamily.purple,
    };

    if (complementary[c1] == c2 || complementary[c2] == c1) {
      return true;
    }

    const analogous = {
      ColorFamily.red: [ColorFamily.orange, ColorFamily.pink],
      ColorFamily.blue: [ColorFamily.purple, ColorFamily.green],
      ColorFamily.yellow: [ColorFamily.orange, ColorFamily.green],
    };

    return analogous[c1]?.contains(c2) ?? false;
  }

  List<String> _generateTags(ClothingItem top, ClothingItem bottom) {
    final tags = <String>[];

    tags.add(top.style.name);
    tags.add('${top.category.name} ${bottom.category.name}');
    tags.add('match: ${(_calculateMatchScore(top, bottom) * 100).toInt()}%');

    return tags;
  }

  Future<Outfit> swapItem({
    required Outfit outfit,
    required ClothingItem oldItem,
    required ClothingItem newItem,
  }) async {
    final newItems = outfit.items.map((item) {
      return item.id == oldItem.id ? newItem : item;
    }).toList();

    final newScore = _recalculateScore(newItems);

    return outfit.copyWith(
      items: newItems,
      matchScore: newScore,
    );
  }

  double _recalculateScore(List<ClothingItem> items) {
    if (items.length < 2) return 0.5;

    double totalScore = 0.0;
    int pairs = 0;

    for (var i = 0; i < items.length; i++) {
      for (var j = i + 1; j < items.length; j++) {
        totalScore += _calculateMatchScore(items[i], items[j]);
        pairs++;
      }
    }

    return pairs > 0 ? totalScore / pairs : 0.5;
  }
}
