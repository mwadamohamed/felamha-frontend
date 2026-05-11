import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'homepage.dart';
import 'favourites.dart';
import 'discounts_page.dart';
import 'profile_page.dart';

class MainNavigationPage extends StatefulWidget {
  final bool isDark;
  final ValueChanged<bool> toggleTheme;

  const MainNavigationPage({
    super.key,
    required this.isDark,
    required this.toggleTheme,
  });

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _selectedIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      HomePage(
        isDark: widget.isDark,
        toggleTheme: widget.toggleTheme,
      ),
      FavoritesPage(
        userId: FirebaseAuth.instance.currentUser!.uid,
        isDark: widget.isDark,
        toggleTheme: widget.toggleTheme,
      ),
      DiscountsPage(
        isDark: widget.isDark,
        toggleTheme: widget.toggleTheme,
      ),
      ProfilePage(
        isDark: widget.isDark,
        toggleTheme: widget.toggleTheme,
      ),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        height: 70,
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(Icons.home, 'Home', 0),
            _navItem(Icons.favorite_border, 'Favourites', 1),
            _navItem(Icons.person_outline, 'Profile', 2),
            _navItem(Icons.local_offer_outlined, 'Discounts', 3),
          ],
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, String text, int index) {
    final color = _selectedIndex == index
        ? const Color.fromARGB(255, 208, 165, 125)
        : Colors.white54;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: () => _onItemTapped(index),
          icon: Icon(icon, color: color),
        ),
        Text(text, style: TextStyle(color: color, fontSize: 12)),
      ],
    );
  }
}