import 'package:flutter/material.dart';
import 'swipe_screen.dart';
import 'wardrobe_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const SwipeScreen(),
    const WardrobeScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.swipe),
            selectedIcon: Icon(Icons.swipe, color: Colors.purple),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Icon(Icons.checkroom),
            selectedIcon: Icon(Icons.checkroom, color: Colors.purple),
            label: 'Wardrobe',
          ),
          NavigationDestination(
            icon: Icon(Icons.person),
            selectedIcon: Icon(Icons.person, color: Colors.purple),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
