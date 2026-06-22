import 'package:flutter/foundation.dart';
import '../models/outfit.dart';
import '../models/clothing_item.dart';
import '../services/outfit_recommender.dart';

class OutfitProvider extends ChangeNotifier {
  List<Outfit> _recommendations = [];
  List<Outfit> _likedOutfits = [];
  List<Outfit> _dislikedOutfits = [];
  bool _isLoading = false;
  String? _error;
  OutfitOccasion? _selectedOccasion;
  OutfitSeason? _selectedSeason;

  List<Outfit> get recommendations => _recommendations;
  List<Outfit> get likedOutfits => _likedOutfits;
  List<Outfit> get dislikedOutfits => _dislikedOutfits;
  bool get isLoading => _isLoading;
  String? get error => _error;
  OutfitOccasion? get selectedOccasion => _selectedOccasion;
  OutfitSeason? get selectedSeason => _selectedSeason;

  Future<void> loadRecommendations({
    List<ClothingItem>? wardrobe,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _recommendations = await OutfitRecommender.instance.getRecommendations(
        wardrobe: wardrobe ?? [],
        occasion: _selectedOccasion,
        season: _selectedSeason,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void likeOutfit(Outfit outfit) {
    _likedOutfits.add(outfit);
    _recommendations.removeWhere((o) => o.id == outfit.id);
    notifyListeners();
  }

  void superLikeOutfit(Outfit outfit) {
    final superLiked = outfit.copyWith(isFavorite: true);
    _likedOutfits.add(superLiked);
    _recommendations.removeWhere((o) => o.id == outfit.id);
    notifyListeners();
  }

  void skipOutfit(Outfit outfit) {
    _dislikedOutfits.add(outfit);
    _recommendations.removeWhere((o) => o.id == outfit.id);
    notifyListeners();
  }

  void undoLastAction() {
    if (_likedOutfits.isNotEmpty) {
      final lastLiked = _likedOutfits.removeLast();
      _recommendations.insert(0, lastLiked);
    } else if (_dislikedOutfits.isNotEmpty) {
      final lastDisliked = _dislikedOutfits.removeLast();
      _recommendations.insert(0, lastDisliked);
    }
    notifyListeners();
  }

  void setOccasionFilter(OutfitOccasion? occasion) {
    _selectedOccasion = occasion;
    loadRecommendations();
  }

  void setSeasonFilter(OutfitSeason? season) {
    _selectedSeason = season;
    loadRecommendations();
  }

  void clearFilters() {
    _selectedOccasion = null;
    _selectedSeason = null;
    loadRecommendations();
  }

  List<Outfit> get favoriteOutfits {
    return _likedOutfits.where((o) => o.isFavorite).toList();
  }

  void toggleFavorite(Outfit outfit) {
    final index = _likedOutfits.indexWhere((o) => o.id == outfit.id);
    if (index != -1) {
      _likedOutfits[index] = _likedOutfits[index].copyWith(
        isFavorite: !_likedOutfits[index].isFavorite,
      );
      notifyListeners();
    }
  }

  Future<void> swapItem({
    required Outfit outfit,
    required ClothingItem oldItem,
    required ClothingItem newItem,
  }) async {
    final updatedOutfit = await OutfitRecommender.instance.swapItem(
      outfit: outfit,
      oldItem: oldItem,
      newItem: newItem,
    );

    final index = _recommendations.indexWhere((o) => o.id == outfit.id);
    if (index != -1) {
      _recommendations[index] = updatedOutfit;
      notifyListeners();
    }
  }
}
