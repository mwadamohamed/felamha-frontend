import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:felamhafinal/pages/place_details.dart';

class FavoritesPage extends StatefulWidget {
  final String userId;
  final bool isDark;
  final ValueChanged<bool> toggleTheme;

  const FavoritesPage({
    super.key,
    required this.userId,
    required this.isDark,
    required this.toggleTheme,
  });

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  List<Map<String, dynamic>> favoritePlaces = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchFavorites();
  }

  Future<void> _fetchFavorites() async {
    try {
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .get();

      if (userDoc.exists) {
        List<dynamic> favourites = userDoc['favourites'] ?? [];

        if (favourites.isNotEmpty) {
          QuerySnapshot placesSnap = await FirebaseFirestore.instance
              .collection('placeDetails')
              .where(FieldPath.documentId, whereIn: favourites)
              .get();

          favoritePlaces = placesSnap.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return {
              "id": doc.id,
              "name": data["name"] ?? "Unknown",
              "location": data["LocationText"] ?? "No location",
              "image": (data["images"] != null &&
                      data["images"] is List &&
                      data["images"].isNotEmpty)
                  ? data["images"][0]
                  : null,
            };
          }).toList();
        }
      }
    } catch (e) {
      print("Error fetching favorites: $e");
    }

    setState(() {
      isLoading = false;
    });
  }

 
  Widget _buildHeader(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Favorites",
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyLarge?.color,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
              onPressed: () => widget.toggleTheme(!widget.isDark),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color.fromARGB(255, 208, 165, 125),
              ),
            )
          : favoritePlaces.isEmpty
            
              ? Column(
                  children: [
                    _buildHeader(context),
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(
                              Icons.favorite_border,
                              size: 80,
                              color: Colors.white54,
                            ),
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
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
             
              : CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: _buildHeader(context),
                    ),
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final place = favoritePlaces[index];

                          return Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            child: Material(
                              color: Theme.of(context).cardColor,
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
                                        )
                                      : Container(
                                          width: 56,
                                          height: 56,
                                          color: Colors.grey,
                                          child: Icon(Icons.photo,
                                              color: Theme.of(context).textTheme.bodyLarge?.color),
                                        ),
                                ),
                                title: Text(
                                  place["name"],
                                  style: TextStyle(
                                    color: Theme.of(context).textTheme.bodyLarge?.color,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  place["location"],
                                  style: TextStyle(
                                    color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.4),
                                    fontSize: 14,
                                  ),
                                ),
                                trailing: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).primaryColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.arrow_forward_ios,
                                      size: 16, color: Theme.of(context).textTheme.bodyLarge?.color),
                                ),
                              ),
                            ),
                          );
                        },
                        childCount: favoritePlaces.length,
                      ),
                    ),
                    const SliverToBoxAdapter(
                      child: SizedBox(height: 24),
                    ),
                  ],
                ),
    );
  }
}
