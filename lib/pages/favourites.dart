import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:felamhafinal/pages/place_details.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF1E1E1E),
        body: Center(
          child: Text(
            'Please login first',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .snapshots(),
        builder: (context, userSnapshot) {
          if (userSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color.fromARGB(255, 208, 165, 125),
              ),
            );
          }

          if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
            return _buildEmpty();
          }

          final data = userSnapshot.data!.data() as Map<String, dynamic>;
          final List<dynamic> favourites = data['favourites'] ?? [];

          if (favourites.isEmpty) {
            return Column(
              children: [
                _buildHeader(),
                Expanded(child: _buildEmpty()),
              ],
            );
          }

          return FutureBuilder<QuerySnapshot>(
            future: FirebaseFirestore.instance
                .collection('placeDetails')
                .where(FieldPath.documentId, whereIn: favourites)
                .get(),
            builder: (context, placesSnapshot) {
              if (placesSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: Color.fromARGB(255, 208, 165, 125),
                  ),
                );
              }

              if (!placesSnapshot.hasData || placesSnapshot.data!.docs.isEmpty) {
                return Column(
                  children: [
                    _buildHeader(),
                    Expanded(child: _buildEmpty()),
                  ],
                );
              }

              final places = placesSnapshot.data!.docs.map((doc) {
                final placeData = doc.data() as Map<String, dynamic>;
                return {
                  "id": doc.id,
                  "name": placeData["name"] ?? "Unknown",
                  "location": placeData["LocationText"] ?? "No location",
                  "image": (placeData["images"] != null &&
                          placeData["images"] is List &&
                          placeData["images"].isNotEmpty)
                      ? placeData["images"][0]
                      : null,
                };
              }).toList();

              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _buildHeader()),
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final place = places[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          child: Material(
                            color: const Color(0xFF2A2A2A),
                            borderRadius: BorderRadius.circular(18),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(16),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PlaceDetailsPage(
                                      placeId: place["id"],
                                    ),
                                  ),
                                );
                              },
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: place["image"] != null
                                    ? Image.network(
                                        place["image"],
                                        width: 56,
                                        height: 56,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            width: 56,
                                            height: 56,
                                            color: Colors.grey[800],
                                            child: const Icon(
                                              Icons.broken_image,
                                              color: Colors.white54,
                                            ),
                                          );
                                        },
                                        loadingBuilder: (context, child, loadingProgress) {
                                          if (loadingProgress == null) return child;
                                          return Container(
                                            width: 56,
                                            height: 56,
                                            color: Colors.grey[800],
                                            child: const Center(
                                              child: CircularProgressIndicator(
                                                color: Color.fromARGB(255, 208, 165, 125),
                                                strokeWidth: 2,
                                              ),
                                            ),
                                          );
                                        },
                                      )
                                    : Container(
                                        width: 56,
                                        height: 56,
                                        color: Colors.grey[800],
                                        child: const Icon(
                                          Icons.photo,
                                          color: Colors.white54,
                                        ),
                                      ),
                              ),
                              title: Text(
                                place["name"],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                place["location"],
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 14,
                                ),
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: Color.fromARGB(255, 208, 165, 125),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                      childCount: places.length,
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Row(
          children: const [
            Text(
              "Favorites",
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.favorite_border, size: 80, color: Colors.white54),
          SizedBox(height: 16),
          Text(
            "No favorites yet",
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            "Start exploring and add places you love",
            style: TextStyle(color: Colors.white54, fontSize: 14),
          ),
        ],
      ),
    );
  }
}