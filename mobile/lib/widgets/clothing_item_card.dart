import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/clothing_item.dart';

extension _StringExt on String {
  String get capitalize => '${this[0].toUpperCase()}${substring(1)}';
}

class ClothingItemCard extends StatelessWidget {
  final ClothingItem item;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const ClothingItemCard({
    super.key,
    required this.item,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildImage(),
              _buildGradientOverlay(),
              _buildContent(),
              if (onDelete != null) _buildDeleteBtn(),
              if (item.confidence != null) _buildConfidenceBadge(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (item.imageFile != null) {
      return Image.file(
        item.imageFile!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildDefaultBg(),
      );
    }
    if (item.imageUrl != null) {
      return CachedNetworkImage(
        imageUrl: item.imageUrl!,
        fit: BoxFit.cover,
        placeholder: (_, __) => _buildDefaultBg(),
        errorWidget: (_, __, ___) => _buildDefaultBg(),
      );
    }
    return _buildDefaultBg();
  }

  Widget _buildDefaultBg() {
    final colors = _getCategoryGradient();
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
          _getCategoryIcon(),
          size: 40,
          color: Colors.white.withOpacity(0.3),
        ),
      ),
    );
  }

  List<Color> _getCategoryGradient() {
    switch (item.category) {
      case ClothingCategory.top:
        return [const Color(0xFF6C5CE7), const Color(0xFFA29BFE)];
      case ClothingCategory.bottom:
        return [const Color(0xFF00B894), const Color(0xFF55EFC4)];
      case ClothingCategory.dress:
        return [const Color(0xFFE84393), const Color(0xFFFD79A8)];
      case ClothingCategory.outerwear:
        return [const Color(0xFFE17055), const Color(0xFFFDCB6E)];
      case ClothingCategory.shoes:
        return [const Color(0xFF0984E3), const Color(0xFF74B9FF)];
      case ClothingCategory.accessory:
        return [const Color(0xFF00CEC9), const Color(0xFF81ECEC)];
      case ClothingCategory.bag:
        return [const Color(0xFFE17055), const Color(0xFFFFBE76)];
      case ClothingCategory.hat:
        return [const Color(0xFF6C5CE7), const Color(0xFFA29BFE)];
      case ClothingCategory.jewelry:
        return [const Color(0xFFFDCB6E), const Color(0xFFFFEAA7)];
    }
  }

  Widget _buildGradientOverlay() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        height: 70,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Colors.black.withOpacity(0.7),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Positioned(
      bottom: 10,
      left: 12,
      right: 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            '${_getCategoryLabel()} • ${item.style.name.capitalize}',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeleteBtn() {
    return Positioned(
      top: 6,
      right: 6,
      child: GestureDetector(
        onTap: onDelete,
        child: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.4),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.close_rounded, color: Colors.white, size: 14),
        ),
      ),
    );
  }

  Widget _buildConfidenceBadge() {
    final confidence = (item.confidence! * 100).toInt();
    return Positioned(
      top: 6,
      left: 6,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: _getConfidenceColor(confidence),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '$confidence%',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Color _getConfidenceColor(int confidence) {
    if (confidence >= 80) return const Color(0xFF55E6A5);
    if (confidence >= 60) return const Color(0xFFFFBE76);
    return const Color(0xFFFF6B6B);
  }

  String _getCategoryLabel() {
    switch (item.category) {
      case ClothingCategory.top: return 'Top';
      case ClothingCategory.bottom: return 'Bottom';
      case ClothingCategory.dress: return 'Dress';
      case ClothingCategory.outerwear: return 'Outerwear';
      case ClothingCategory.shoes: return 'Shoes';
      case ClothingCategory.accessory: return 'Accessory';
      case ClothingCategory.bag: return 'Bag';
      case ClothingCategory.hat: return 'Hat';
      case ClothingCategory.jewelry: return 'Jewelry';
    }
  }

  IconData _getCategoryIcon() {
    switch (item.category) {
      case ClothingCategory.top: return Icons.checkroom_rounded;
      case ClothingCategory.bottom: return Icons.checkroom_rounded;
      case ClothingCategory.dress: return Icons.woman_rounded;
      case ClothingCategory.outerwear: return Icons.ac_unit_rounded;
      case ClothingCategory.shoes: return Icons.directions_walk_rounded;
      case ClothingCategory.accessory: return Icons.watch_rounded;
      case ClothingCategory.bag: return Icons.shopping_bag_rounded;
      case ClothingCategory.hat: return Icons.face_rounded;
      case ClothingCategory.jewelry: return Icons.diamond_rounded;
    }
  }
}


