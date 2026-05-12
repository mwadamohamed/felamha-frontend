import 'package:felamhafinal/pages/place_details.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SearchResultPage extends StatefulWidget {
  const SearchResultPage({super.key});

  @override
  State<SearchResultPage> createState() => _SearchResultPageState();
}

class _SearchResultPageState extends State<SearchResultPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final ScrollController _scrollController = ScrollController();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<Map<String, dynamic>> allPlaces = [];
  List<Map<String, dynamic>> shownPlaces = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fetchPlaces();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
  }


  Future<void> _fetchPlaces() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final placesSnapshot =
          await _firestore.collection('placeDetails').get();

      final userId = _auth.currentUser?.uid;
      List<String> favourites = [];

      if (userId != null) {
        final userDoc =
            await _firestore.collection('users').doc(userId).get();
        favourites = List<String>.from(userDoc.data()?['favourites'] ?? []);
      }

      List<Map<String, dynamic>> tempPlaces = [];

      for (var doc in placesSnapshot.docs) {
        final data = doc.data();


        final reviewsSnapshot = await _firestore
            .collection('reviews')
            .where('placeId', isEqualTo: doc.id)
            .get();

        double avgRating = 0;
        if (reviewsSnapshot.docs.isNotEmpty) {
          double total = 0;
          for (var review in reviewsSnapshot.docs) {
            total += (review.data()['rating'] ?? 0).toDouble();
          }
          avgRating = total / reviewsSnapshot.docs.length;
        }

        tempPlaces.add({
          "id": doc.id,
          "name": data["name"] ?? "",
          "rating": avgRating, 
          "img": (data["images"] != null && data["images"].isNotEmpty)
              ? data["images"][0]
              : null,
          "saved": favourites.contains(doc.id),
        });
      }

      allPlaces = tempPlaces;
      shownPlaces = List.from(allPlaces);

      sortResults();
    } catch (e) {
      print('Error fetching places: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  
  void sortResults() {
    shownPlaces.sort(
      (a, b) => b["rating"].compareTo(a["rating"]),
    );

    if(!mounted) return;

    setState(() {});
    _controller.forward(from: 0);
  }

  
  void search(String text) {
    shownPlaces = allPlaces
        .where((place) =>
            place["name"].toLowerCase().contains(text.toLowerCase()))
        .toList();

    sortResults();
  }

  
  Future<void> toggleFavorite(String placeId, bool isSaved) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    final userRef = _firestore.collection('users').doc(userId);

    if (isSaved) {
      await userRef.update({
        "favourites": FieldValue.arrayRemove([placeId])
      });
    } else {
      await userRef.update({
        "favourites": FieldValue.arrayUnion([placeId])
      });
    }
  }

  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xfff0f0f0)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Search Results",
          style: TextStyle(
            color: Color(0xfff0f0f0),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: TextFormField(
              onChanged: search,
              style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
              decoration: InputDecoration(
                hintText: "Search places...",
                hintStyle: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.4)),
                prefixIcon:
                    Icon(Icons.search, color: Theme.of(context).textTheme.bodyLarge?.color),
                filled: true,
                fillColor: Theme.of(context).inputDecorationTheme.fillColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: Color.fromARGB(255, 208, 165, 125),
                    width: 2,
                  ),
                ),
              ),
            ),
          ),

          Expanded(
            child: _isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          color: Theme.of(context).primaryColor,
                        ),
                        SizedBox(height: 20),
                        Text(
                          'Loading places...',
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  )
                : shownPlaces.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              color: Colors.white54,
                              size: 60,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'No places found',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 18,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Try searching for something else',
                              style: TextStyle(
                                color: Colors.white38,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(14),
                        itemCount: shownPlaces.length,
                        itemBuilder: (context, index) {
                          final place = shownPlaces[index];

                          return InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PlaceDetailsPage(placeId: place["id"]),
                                ),
                              );
                            },
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2A2A2D),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(18),
                                    child: place["img"] == null
                                        ? Container(
                                            width: 120,
                                            height: 120,
                                            color: Colors.grey[800],
                                            child: const Icon(
                                              Icons.image_not_supported,
                                              color: Colors.white54,
                                              size: 40,
                                            ),
                                          )
                                        : Image.network(
                                            place["img"],
                                            width: 120,
                                            height: 120,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) {
                                              return Container(
                                                width: 120,
                                                height: 120,
                                                color: Colors.grey[800],
                                                child: const Icon(
                                                  Icons.image_not_supported,
                                                  color: Colors.white54,
                                                  size: 40,
                                                ),
                                              );
                                            },
                                          ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(place["name"],
                                            style: const TextStyle(
                                                color: Color(0xfff0f0f0),
                                                fontSize: 17,
                                                fontWeight: FontWeight.bold)),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            const Icon(Icons.star,
                                                color: Color(0xFFDCC7A1),
                                                size: 18),
                                            const SizedBox(width: 4),
                                            Text(
                                              place["rating"]
                                                  .toStringAsFixed(1),
                                              style: const TextStyle(
                                                  color: Color(0xfff0f0f0),
                                                  fontWeight:
                                                      FontWeight.w600),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      place["saved"]
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: place["saved"]
                                          ? Colors.redAccent
                                          : Colors.white38,
                                    ),
                                    onPressed: () async {
                                      await toggleFavorite(
                                          place["id"], place["saved"]);
                                      setState(() {
                                        place["saved"] = !place["saved"];
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}