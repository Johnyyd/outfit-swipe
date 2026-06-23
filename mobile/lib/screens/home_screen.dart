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

  final List<Widget> _screens = const [
    SwipeScreen(),
    WardrobeScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() => _currentIndex = index);
          },
          backgroundColor: Colors.white,
          elevation: 0,
          height: 70,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.explore_outlined, size: 26),
              selectedIcon: Icon(Icons.explore, size: 26, color: Color(0xFF6C5CE7)),
              label: 'Discover',
            ),
            NavigationDestination(
              icon: Icon(Icons.checkroom_outlined, size: 26),
              selectedIcon: Icon(Icons.checkroom, size: 26, color: Color(0xFF6C5CE7)),
              label: 'Wardrobe',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline, size: 26),
              selectedIcon: Icon(Icons.person, size: 26, color: Color(0xFF6C5CE7)),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
