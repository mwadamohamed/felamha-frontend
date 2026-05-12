import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'place_card_widget.dart';
import 'admin_place_details_page.dart';

class AdminPlacesPage extends StatefulWidget {
  const AdminPlacesPage({super.key});

  @override
  State<AdminPlacesPage> createState() => _AdminPlacesPageState();
}

class _AdminPlacesPageState extends State<AdminPlacesPage>
    with SingleTickerProviderStateMixin {
  final _firestore = FirebaseFirestore.instance;
  late TabController _tabController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _deletePlace(String placeId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        title: const Text(
          'Delete Place',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to delete this place? This action cannot be undone.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white54),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isLoading = true);
      try {
        await _firestore.collection('placeDetails').doc(placeId).delete();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Place deleted successfully')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting place: $e')),
        );
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  void _editPlace(String placeId, Map<String, dynamic> placeData) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminPlaceDetailsPage(
          placeId: placeId,
          placeData: placeData,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: const Text('Manage Places', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1E1E1E),
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color.fromARGB(255, 208, 165, 125),
          labelColor: const Color.fromARGB(255, 208, 165, 125),
          unselectedLabelColor: Colors.white54,
          tabs: const [
            Tab(text: 'All Places'),
            Tab(text: 'Restaurants'),
            Tab(text: 'Cafes'),
          ],
        ),
      ),
      body: Stack(
        children: [
          TabBarView(
            controller: _tabController,
            children: [
              _buildPlacesList(null), // All places
              _buildPlacesList('restaurant'), // Restaurants
              _buildPlacesList('cafe'), // Cafes
            ],
          ),
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(
                  color: Color.fromARGB(255, 208, 165, 125),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlacesList(String? categoryFilter) {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('placeDetails').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: const TextStyle(color: Colors.white),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color.fromARGB(255, 208, 165, 125),
            ),
          );
        }

        final allPlaces = snapshot.data!.docs;
        final filteredPlaces = categoryFilter == null
            ? allPlaces
            : allPlaces.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final category = data['category']?.toString().toLowerCase();
                return category == categoryFilter.toLowerCase();
              }).toList();

        if (filteredPlaces.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.place_outlined,
                  size: 64,
                  color: Colors.white24,
                ),
                const SizedBox(height: 16),
                Text(
                  categoryFilter == null
                      ? 'No places found'
                      : 'No ${categoryFilter}s found',
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(top: 16, bottom: 16),
          itemCount: filteredPlaces.length,
          itemBuilder: (context, index) {
            final place = filteredPlaces[index];
            final data = place.data() as Map<String, dynamic>;

            return PlaceCardWidget(
              placeData: data,
              placeId: place.id,
              onEdit: () => _editPlace(place.id, data),
              onDelete: () => _deletePlace(place.id),
            );
          },
        );
      },
    );
  }
}