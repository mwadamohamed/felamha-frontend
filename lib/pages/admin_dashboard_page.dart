import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'admin_places_page.dart';
import 'admin_discounts_page.dart';
import 'admin_users_page.dart';
import 'admin_reviews_page.dart';

class AdminDashboardPage extends StatefulWidget {
  final bool isDark;
  final ValueChanged<bool> toggleTheme;

  const AdminDashboardPage({
    super.key,
    required this.isDark,
    required this.toggleTheme,
  });

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  int _placesCount = 0;
  int _restaurantsCount = 0;
  int _cafesCount = 0;
  int _usersCount = 0;
  int _reviewsCount = 0;

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  Future<void> _fetchStats() async {
    final firestore = FirebaseFirestore.instance;

    // Places stats
    final placesSnapshot = await firestore.collection('places').get();
    _placesCount = placesSnapshot.docs.length;

    // Restaurants and cafes
    int restaurants = 0;
    int cafes = 0;
    for (var doc in placesSnapshot.docs) {
      final category = doc['category']?.toLowerCase();
      if (category == 'restaurant') restaurants++;
      if (category == 'cafe') cafes++;
    }
    _restaurantsCount = restaurants;
    _cafesCount = cafes;

    // Users
    final usersSnapshot = await firestore.collection('users').get();
    _usersCount = usersSnapshot.docs.length;

    // Reviews
    final reviewsSnapshot = await firestore.collection('reviews').get();
    _reviewsCount = reviewsSnapshot.docs.length;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        foregroundColor: Theme.of(context).appBarTheme.foregroundColor,
        actions: [
          IconButton(
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => widget.toggleTheme(!widget.isDark),
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Statistics',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildStatCard('Total Places', _placesCount.toString(), Icons.place),
                  _buildStatCard('Restaurants', _restaurantsCount.toString(), Icons.restaurant),
                  _buildStatCard('Cafes', _cafesCount.toString(), Icons.local_cafe),
                  _buildStatCard('Users', _usersCount.toString(), Icons.people),
                  _buildStatCard('Reviews', _reviewsCount.toString(), Icons.reviews),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Card(
      color: Theme.of(context).cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Theme.of(context).primaryColor),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      child: ListView(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
            ),
            child: const Text(
              'Admin Panel',
              style: TextStyle(
                color: Colors.black,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.place),
            title: const Text('Places'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdminPlacesPage(
                    isDark: widget.isDark,
                    toggleTheme: widget.toggleTheme,
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.discount),
            title: const Text('Discounts'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdminDiscountsPage(
                    isDark: widget.isDark,
                    toggleTheme: widget.toggleTheme,
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.people),
            title: const Text('Users'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdminUsersPage(
                    isDark: widget.isDark,
                    toggleTheme: widget.toggleTheme,
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.reviews),
            title: const Text('Reviews'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdminReviewsPage(
                    isDark: widget.isDark,
                    toggleTheme: widget.toggleTheme,
                  ),
                ),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
          ),
        ],
      ),
    );
  }
}