import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import '../providers/outfit_provider.dart';
import '../models/outfit.dart';
import '../widgets/outfit_card.dart';

class SwipeScreen extends StatefulWidget {
  const SwipeScreen({super.key});

  @override
  State<SwipeScreen> createState() => _SwipeScreenState();
}

class _SwipeScreenState extends State<SwipeScreen> {
  final CardSwiperController _controller = CardSwiperController();
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OutfitProvider>().loadRecommendations();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'OutfitMatch',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Consumer<OutfitProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.recommendations.isEmpty) {
            return _buildEmptyState();
          }

          return Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: CardSwiper(
                    controller: _controller,
                    cardsCount: provider.recommendations.length,
                    onSwipe: (previousIndex, currentIndex, direction) {
                      return _onSwipe(previousIndex, currentIndex, direction);
                    },
                    onUndo: (previousIndex, currentIndex, direction) {
                      _onUndo();
                      return true;
                    },
                    numberOfCardsDisplayed: 3,
                    backCardOffset: const Offset(40, 40),
                    cardBuilder: (context, index, horizontalThreshold, verticalThreshold) {
                      return OutfitCard(
                        outfit: provider.recommendations[index],
                        horizontalThreshold: horizontalThreshold.toDouble(),
                      );
                    },
                  ),
                ),
              ),
              _buildActionButtons(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.checkroom_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No outfits to show',
            style: TextStyle(
              fontSize: 20,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add clothes to your wardrobe to get started',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add),
            label: const Text('Add Clothes'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildActionButton(
            icon: Icons.close,
            color: Colors.red,
            onTap: () => _controller.swipe(CardSwiperDirection.left),
          ),
          _buildActionButton(
            icon: Icons.replay,
            color: Colors.orange,
            onTap: () => _controller.undo(),
            size: 40,
          ),
          _buildActionButton(
            icon: Icons.favorite,
            color: Colors.green,
            onTap: () => _controller.swipe(CardSwiperDirection.right),
          ),
          _buildActionButton(
            icon: Icons.star,
            color: Colors.purple,
            onTap: () => _onSuperLike(),
            size: 40,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    double size = 50,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 2),
        ),
        child: Icon(icon, color: color, size: size * 0.5),
      ),
    );
  }

  bool _onSwipe(int previousIndex, int? currentIndex, CardSwiperDirection direction) {
    final provider = context.read<OutfitProvider>();
    final outfit = provider.recommendations[previousIndex];

    if (direction == CardSwiperDirection.right) {
      provider.likeOutfit(outfit);
      _showMatchDialog(outfit);
    } else {
      provider.skipOutfit(outfit);
    }

    setState(() {
      _currentIndex = currentIndex ?? 0;
    });

    return true;
  }

  void _onUndo() {
    final provider = context.read<OutfitProvider>();
    provider.undoLastAction();
  }

  void _onSuperLike() {
    final provider = context.read<OutfitProvider>();
    if (_currentIndex < provider.recommendations.length) {
      provider.superLikeOutfit(provider.recommendations[_currentIndex]);
      _controller.swipe(CardSwiperDirection.right);
    }
  }

  void _showMatchDialog(Outfit outfit) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.favorite,
              color: Colors.pink,
              size: 60,
            ),
            const SizedBox(height: 16),
            const Text(
              'Outfit Saved!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              outfit.name,
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Match Score: ${(outfit.matchScore * 100).toInt()}%',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filter Outfits',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text('Occasion'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: OutfitOccasion.values.map((occasion) {
                return ChoiceChip(
                  label: Text(occasion.name),
                  selected: false,
                  onSelected: (selected) {},
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text('Season'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: OutfitSeason.values.map((season) {
                return ChoiceChip(
                  label: Text(season.name),
                  selected: false,
                  onSelected: (selected) {},
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Apply Filters'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
