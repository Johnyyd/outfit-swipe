import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/clothing_item.dart';
import '../services/ml_service.dart';
import '../services/api_service.dart';

class WardrobeProvider extends ChangeNotifier {
  List<ClothingItem> _items = [];
  bool _isLoading = false;
  String? _error;
  ClothingCategory? _selectedCategory;

  List<ClothingItem> get items => _items;
  bool get isLoading => _isLoading;
  String? get error => _error;
  ClothingCategory? get selectedCategory => _selectedCategory;

  List<ClothingItem> getItemsByCategory(ClothingCategory category) {
    return _items.where((item) => item.category == category).toList();
  }

  Map<ClothingCategory, List<ClothingItem>> get itemsByCategory {
    final map = <ClothingCategory, List<ClothingItem>>{};
    for (final item in _items) {
      map.putIfAbsent(item.category, () => []).add(item);
    }
    return map;
  }

  Future<void> loadWardrobe() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.instance.get('/wardrobe');
      final items = (response['items'] as List)
          .map((i) => ClothingItem.fromJson(i))
          .toList();
      _items = items;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ClothingItem> addItemFromImage(File imageFile) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final detectionResult = await MLService.instance.detectClothing(imageFile);

      final newItem = ClothingItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _generateItemName(detectionResult['category']),
        imagePath: imageFile.path,
        category: detectionResult['category'] as ClothingCategory,
        colors: detectionResult['colors'] as List<ColorFamily>,
        style: detectionResult['style'] as ClothingStyle,
        confidence: detectionResult['confidence'] as double,
      );

      _items.add(newItem);
      notifyListeners();

      await _syncToServer(newItem);

      return newItem;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addItemManually(ClothingItem item) async {
    _items.add(item);
    notifyListeners();
    await _syncToServer(item);
  }

  Future<void> removeItem(String itemId) async {
    _items.removeWhere((item) => item.id == itemId);
    notifyListeners();

    try {
      await ApiService.instance.delete('/wardrobe/$itemId');
    } catch (e) {
      print('Failed to delete item from server: $e');
    }
  }

  Future<void> updateItem(ClothingItem updatedItem) async {
    final index = _items.indexWhere((i) => i.id == updatedItem.id);
    if (index != -1) {
      _items[index] = updatedItem;
      notifyListeners();

      try {
        await ApiService.instance.put(
          '/wardrobe/${updatedItem.id}',
          updatedItem.toJson(),
        );
      } catch (e) {
        print('Failed to update item on server: $e');
      }
    }
  }

  Future<void> _syncToServer(ClothingItem item) async {
    try {
      await ApiService.instance.post('/wardrobe', item.toJson());
    } catch (e) {
      print('Failed to sync item to server: $e');
    }
  }

  String _generateItemName(ClothingCategory category) {
    final names = {
      ClothingCategory.top: 'New Top',
      ClothingCategory.bottom: 'New Bottom',
      ClothingCategory.dress: 'New Dress',
      ClothingCategory.outerwear: 'New Outerwear',
      ClothingCategory.shoes: 'New Shoes',
      ClothingCategory.accessory: 'New Accessory',
      ClothingCategory.bag: 'New Bag',
      ClothingCategory.hat: 'New Hat',
      ClothingCategory.jewelry: 'New Jewelry',
    };
    return names[category] ?? 'New Item';
  }

  void setCategoryFilter(ClothingCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  List<ClothingItem> get filteredItems {
    if (_selectedCategory == null) return _items;
    return _items.where((i) => i.category == _selectedCategory).toList();
  }

  List<ClothingItem> searchItems(String query) {
    if (query.isEmpty) return _items;

    final lowerQuery = query.toLowerCase();
    return _items.where((item) {
      return item.name.toLowerCase().contains(lowerQuery) ||
          item.category.name.toLowerCase().contains(lowerQuery) ||
          item.style.name.toLowerCase().contains(lowerQuery) ||
          (item.brand?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }
}
