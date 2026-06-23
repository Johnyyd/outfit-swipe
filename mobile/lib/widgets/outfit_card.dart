import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/outfit.dart';
import '../models/clothing_item.dart';

extension _StringExt on String {
  String get capitalize => '${this[0].toUpperCase()}${substring(1)}';
}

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
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildBackground(),
                _buildGradientOverlay(),
                _buildTopBar(),
                _buildContent(),
                if (horizontalThreshold > 0) _buildLikeStamp(opacity),
                if (horizontalThreshold < 0) _buildNopeStamp(opacity),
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
        placeholder: (context, url) => _buildDefaultBg(),
        errorWidget: (context, url, error) => _buildDefaultBg(),
      );
    }
    return _buildDefaultBg();
  }

  Widget _buildDefaultBg() {
    final colors = _getGradientForIndex();
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.checkroom_rounded,
          size: 80,
          color: Colors.white.withOpacity(0.2),
        ),
      ),
    );
  }

  List<Color> _getGradientForIndex() {
    final gradients = [
      [const Color(0xFF6C5CE7), const Color(0xFFA29BFE)],
      [const Color(0xFFE17055), const Color(0xFFFDCB6E)],
      [const Color(0xFF00B894), const Color(0xFF55EFC4)],
      [const Color(0xFFE84393), const Color(0xFFFD79A8)],
      [const Color(0xFF0984E3), const Color(0xFF74B9FF)],
    ];
    final idx = outfit.name.hashCode.abs() % gradients.length;
    return gradients[idx];
  }

  Widget _buildGradientOverlay() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        height: 280,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Colors.black.withOpacity(0.85),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    final score = (outfit.matchScore * 100).toInt();
    return Positioned(
      top: 16,
      left: 16,
      right: 16,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _getOccasionIcon(outfit.occasion),
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  outfit.occasion.name.capitalize,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _getScoreColor(score),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.auto_awesome, color: Colors.white, size: 14),
                const SizedBox(width: 4),
                Text(
                  '$score%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              outfit.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                height: 1.1,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 14),
            _buildItemTags(),
            const SizedBox(height: 14),
            _buildStyleTags(),
          ],
        ),
      ),
    );
  }

  Widget _buildItemTags() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: outfit.items.take(4).map((item) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _getCategoryIcon(item.category),
                color: Colors.white,
                size: 14,
              ),
              const SizedBox(width: 6),
              Text(
                item.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStyleTags() {
    return Row(
      children: [
        _buildMiniTag(outfit.season.name),
        const SizedBox(width: 8),
        ...outfit.tags.take(2).map((tag) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: _buildMiniTag(tag),
        )),
      ],
    );
  }

  Widget _buildMiniTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF6C5CE7).withOpacity(0.6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildLikeStamp(double opacity) {
    return Positioned(
      top: 80,
      left: 24,
      child: Opacity(
        opacity: opacity,
        child: Transform.rotate(
          angle: -0.15,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF55E6A5), width: 4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'LIKE',
              style: TextStyle(
                color: Color(0xFF55E6A5),
                fontSize: 28,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNopeStamp(double opacity) {
    return Positioned(
      top: 80,
      right: 24,
      child: Opacity(
        opacity: opacity,
        child: Transform.rotate(
          angle: 0.15,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFFF6B6B), width: 4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'NOPE',
              style: TextStyle(
                color: Color(0xFFFF6B6B),
                fontSize: 28,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 80) return const Color(0xFF55E6A5);
    if (score >= 60) return const Color(0xFFFFBE76);
    return const Color(0xFFFF6B6B);
  }

  IconData _getOccasionIcon(OutfitOccasion occasion) {
    switch (occasion) {
      case OutfitOccasion.work:
        return Icons.work_outline;
      case OutfitOccasion.date:
        return Icons.favorite_outline;
      case OutfitOccasion.casual:
        return Icons.weekend_outlined;
      case OutfitOccasion.party:
        return Icons.celebration_outlined;
      case OutfitOccasion.gym:
        return Icons.fitness_center_outlined;
      case OutfitOccasion.travel:
        return Icons.flight_outlined;
      case OutfitOccasion.wedding:
        return Icons.ring_volume_outlined;
      case OutfitOccasion.interview:
        return Icons.business_center_outlined;
    }
  }

  IconData _getCategoryIcon(ClothingCategory category) {
    switch (category) {
      case ClothingCategory.top:
        return Icons.checkroom_rounded;
      case ClothingCategory.bottom:
        return Icons.checkroom_rounded;
      case ClothingCategory.dress:
        return Icons.woman_rounded;
      case ClothingCategory.outerwear:
        return Icons.ac_unit_rounded;
      case ClothingCategory.shoes:
        return Icons.directions_walk_rounded;
      case ClothingCategory.accessory:
        return Icons.watch_rounded;
      case ClothingCategory.bag:
        return Icons.shopping_bag_rounded;
      case ClothingCategory.hat:
        return Icons.face_rounded;
      case ClothingCategory.jewelry:
        return Icons.diamond_rounded;
    }
  }
}

