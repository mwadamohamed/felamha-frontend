import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:felamhafinal/pages/discounts_page.dart';
import 'package:felamhafinal/pages/favourites.dart';
import 'package:felamhafinal/pages/place_details.dart';
import 'package:felamhafinal/pages/profile_page.dart';
import 'package:felamhafinal/pages/search_page.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  final bool isDark;
  final ValueChanged<bool> toggleTheme;

  const HomePage({
    super.key,
    required this.isDark,
    required this.toggleTheme,
  });

  @override
  State<HomePage> createState() => _DiscoverPlacesHomeState();
}

class _DiscoverPlacesHomeState extends State<HomePage> {
  int _selectedIndex = 0;

  final List<bool> _firstListFavorites = [];
  final List<bool> _secondListFavorites = [];

  static const String fallbackImage =
      'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee';

  
  Future<void> _toggleFavoriteFirestore(
      String placeId,
      int listIndex,
      int itemIndex,
      ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userRef =
        FirebaseFirestore.instance.collection('users').doc(user.uid);

    final isFav = listIndex == 0
        ? _firstListFavorites[itemIndex]
        : _secondListFavorites[itemIndex];

    setState(() {
      if (listIndex == 0) {
        _firstListFavorites[itemIndex] = !isFav;
      } else {
        _secondListFavorites[itemIndex] = !isFav;
      }
    });

    if (!isFav) {
      await userRef.update({
        'favourites': FieldValue.arrayUnion([placeId])
      });
    } else {
      await userRef.update({
        'favourites': FieldValue.arrayRemove([placeId])
      });
    }
  }

  void _openPlaceDetails(String placeId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlaceDetailsPage(placeId: placeId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeaderWithImage()),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  _buildTrendingHeader("Trending Spots"),
                  const SizedBox(height: 20),

                 
                  SizedBox(
                    height: 250,
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('placeDetails')
                          .limit(5)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }

                        final docs = snapshot.data!.docs;

                        if (_firstListFavorites.length != docs.length) {
                          _firstListFavorites
                            ..clear()
                            ..addAll(List.generate(docs.length, (_) => false));
                        }

                        return ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: docs.length,
                          itemBuilder: (context, index) {
                            final data =
                                docs[index].data() as Map<String, dynamic>;

                            String imageUrl = fallbackImage;
                            if (data['images'] is List &&
                                data['images'].isNotEmpty) {
                              imageUrl = data['images'][0];
                            }

                            return _buildTrendingCard(
                              imageUrl,
                              data['name'] ?? '',
                              data['LocationText'] ?? '',
                              0,
                              index,
                              _firstListFavorites[index],
                              docs[index].id,
                            );
                          },
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 30),
                  _buildTrendingHeader("Popular This Week"),
                  const SizedBox(height: 20),

                  SizedBox(
                    height: 250,
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('placeDetails')
                          .where('hasDiscounts', isEqualTo: true)
                          .limit(5)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }

                        final docs = snapshot.data!.docs;

                        if (_secondListFavorites.length != docs.length) {
                          _secondListFavorites
                            ..clear()
                            ..addAll(List.generate(docs.length, (_) => false));
                        }

                        return ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: docs.length,
                          itemBuilder: (context, index) {
                            final data =
                                docs[index].data() as Map<String, dynamic>;

                            String imageUrl = fallbackImage;
                            if (data['images'] is List &&
                                data['images'].isNotEmpty) {
                              imageUrl = data['images'][0];
                            }

                            return _buildTrendingCard(
                              imageUrl,
                              data['name'] ?? '',
                              data['LocationText'] ?? '',
                              1,
                              index,
                              _secondListFavorites[index],
                              docs[index].id,
                            );
                          },
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  
  Widget _buildHeaderWithImage() {
    return Stack(
      children: [
        SizedBox(
          height: 250,
          width: double.infinity,
          child: Image.network(
            'https://images.unsplash.com/photo-1481833761820-0509d3217039',
            fit: BoxFit.cover,
          ),
        ),
        Container(
          height: 250,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Theme.of(context).scaffoldBackgroundColor.withOpacity(0.1),
                Theme.of(context).scaffoldBackgroundColor,
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Discover Places',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.search,
                    color: Colors.white, size: 42),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => SearchResultPage()),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTrendingHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }

  Widget _buildTrendingCard(
    String imageUrl,
    String title,
    String location,
    int listIndex,
    int itemIndex,
    bool isFavorite,
    String placeId,
  ) {
    return GestureDetector(
      onTap: () => _openPlaceDetails(placeId),
      child: Container(
        width: 200,
        margin: const EdgeInsets.only(right: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 150,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    image: DecorationImage(
                      image: NetworkImage(imageUrl),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: IconButton(
                    onPressed: () => _toggleFavoriteFirestore(
                        placeId, listIndex, itemIndex),
                    icon: Icon(
                      isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: isFavorite ? Colors.red : Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(title,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold)),
            Row(
               crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on,
                    size: 14, color: Colors.white54),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    location,
                    style: const TextStyle(color: Colors.white54),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}