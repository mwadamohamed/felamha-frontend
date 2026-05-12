import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'admin_add_place_page.dart';
import 'admin_places_page.dart';
import 'admin_add_discount_page.dart';
import 'admin_users_page.dart';
import 'admin_reviews_page.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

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

    // ✅ غيرنا من 'places' لـ 'placeDetails'
    final placesSnapshot = await firestore.collection('placeDetails').get();
    _placesCount = placesSnapshot.docs.length;

    int restaurants = 0;
    int cafes = 0;
    for (var doc in placesSnapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final category = data['category']?.toString().toLowerCase();
      if (category == 'restaurant') restaurants++;
      if (category == 'cafe') cafes++;
    }
    _restaurantsCount = restaurants;
    _cafesCount = cafes;

    final usersSnapshot = await firestore.collection('users').get();
    _usersCount = usersSnapshot.docs.length;

    final reviewsSnapshot = await firestore.collection('reviews').get();
    _reviewsCount = reviewsSnapshot.docs.length;

    setState(() {});
  }

  void _navigate(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1E1E1E),
        foregroundColor: Colors.white,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      drawer: _buildDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Statistics',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildStatCard(
                    'Total Places',
                    _placesCount.toString(),
                    Icons.place,
                    onTap: () => _navigate(const AdminPlacesPage()),
                  ),
                  _buildStatCard(
                    'Restaurants',
                    _restaurantsCount.toString(),
                    Icons.restaurant,
                    onTap: () => _navigate(const AdminPlacesPage()),
                  ),
                  _buildStatCard(
                    'Cafes',
                    _cafesCount.toString(),
                    Icons.local_cafe,
                    onTap: () => _navigate(const AdminPlacesPage()),
                  ),
                  _buildStatCard(
                    'Users',
                    _usersCount.toString(),
                    Icons.people,
                    onTap: () => _navigate(const AdminUsersPage()),
                  ),
                  _buildStatCard(
                    'Reviews',
                    _reviewsCount.toString(),
                    Icons.reviews,
                    onTap: () => _navigate(const AdminReviewsPage()),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon,
      {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        color: const Color(0xFF2A2A2A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 40, color: const Color.fromARGB(255, 208, 165, 125)),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(title, style: const TextStyle(color: Colors.white54)),
              const SizedBox(height: 8),
              const Icon(Icons.arrow_forward_ios,
                  size: 12, color: Colors.white38),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: const Color(0xFF1E1E1E),
      child: ListView(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(
              color: Color.fromARGB(255, 208, 165, 125),
            ),
            child: Text(
              'Admin Panel',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard, color: Colors.white),
            title:
                const Text('Dashboard', style: TextStyle(color: Colors.white)),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.place, color: Colors.white),
            title: const Text('Add Place', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              _navigate(const AdminAddPlacePage());
            },
          ),
          ListTile(
            leading: const Icon(Icons.discount, color: Colors.white),
            title:
                const Text('Discounts', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              _navigate(const AdminAddDiscountPage());
            },
          ),
          ListTile(
            leading: const Icon(Icons.people, color: Colors.white),
            title: const Text('Users', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              _navigate(const AdminUsersPage());
            },
          ),
          ListTile(
            leading: const Icon(Icons.reviews, color: Colors.white),
            title:
                const Text('Reviews', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              _navigate(const AdminReviewsPage());
            },
          ),
          const Divider(color: Colors.white24),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text('Logout',
                style: TextStyle(color: Colors.redAccent)),
            onTap: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
          ),
        ],
      ),
    );
  }
}