import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/outfit.dart';
import '../models/clothing_item.dart';

class OutfitCard extends StatelessWidget {
  final Outfit outfit;
  final double horizontalThreshold;

  const OutfitCard({
    super.key,
    required this.outfit,
    this.horizontalThreshold = 0,
  });

  @override
  Widget build(BuildContext context) {
    final opacity = (horizontalThreshold.abs() / 100).clamp(0.0, 1.0);

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildBackground(),
                _buildGradientOverlay(),
                _buildContent(),
                if (horizontalThreshold > 0)
                  _buildLikeOverlay(opacity),
                if (horizontalThreshold < 0)
                  _buildNopeOverlay(opacity),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBackground() {
    final topItem = outfit.topItem;

    if (topItem?.imageUrl != null) {
      return CachedNetworkImage(
        imageUrl: topItem!.imageUrl!,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          color: Colors.grey[300],
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        ),
        errorWidget: (context, url, error) => _buildDefaultBackground(),
      );
    }

    return _buildDefaultBackground();
  }

  Widget _buildDefaultBackground() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.purple.shade300,
            Colors.blue.shade300,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.checkroom,
          size: 80,
          color: Colors.white.withOpacity(0.5),
        ),
      ),
    );
  }

  Widget _buildGradientOverlay() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Colors.black.withOpacity(0.8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    outfit.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _buildMatchScoreBadge(),
              ],
            ),
            const SizedBox(height: 8),
            _buildItemChips(),
            const SizedBox(height: 12),
            _buildTags(),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchScoreBadge() {
    final score = (outfit.matchScore * 100).toInt();
    Color color;

    if (score >= 80) {
      color = Colors.green;
    } else if (score >= 60) {
      color = Colors.orange;
    } else {
      color = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$score% Match',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildItemChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: outfit.items.take(4).map((item) {
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _getCategoryIcon(item.category),
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                item.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTags() {
    return Wrap(
      spacing: 8,
      children: outfit.tags.take(3).map((tag) {
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: Colors.purple.withOpacity(0.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            tag,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLikeOverlay(double opacity) {
    return Positioned(
      top: 20,
      left: 20,
      child: Opacity(
        opacity: opacity,
        child: Transform.rotate(
          angle: -0.2,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.green, width: 3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'LIKE',
              style: TextStyle(
                color: Colors.green,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNopeOverlay(double opacity) {
    return Positioned(
      top: 20,
      right: 20,
      child: Opacity(
        opacity: opacity,
        child: Transform.rotate(
          angle: 0.2,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.red, width: 3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'NOPE',
              style: TextStyle(
                color: Colors.red,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(ClothingCategory category) {
    switch (category) {
      case ClothingCategory.top:
        return Icons.checkroom;
      case ClothingCategory.bottom:
        return Icons.checkroom;
      case ClothingCategory.dress:
        return Icons.woman;
      case ClothingCategory.outerwear:
        return Icons.ac_unit;
      case ClothingCategory.shoes:
        return Icons.shopping_bag;
      case ClothingCategory.accessory:
        return Icons.watch;
      case ClothingCategory.bag:
        return Icons.shopping_bag;
      case ClothingCategory.hat:
        return Icons.face;
      case ClothingCategory.jewelry:
        return Icons.diamond;
    }
  }
}
