import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminReviewsPage extends StatefulWidget {
  final bool isDark;
  final ValueChanged<bool> toggleTheme;

  const AdminReviewsPage({
    super.key,
    required this.isDark,
    required this.toggleTheme,
  });

  @override
  State<AdminReviewsPage> createState() => _AdminReviewsPageState();
}

class _AdminReviewsPageState extends State<AdminReviewsPage> {
  final _firestore = FirebaseFirestore.instance;

  Future<void> _deleteReview(String reviewId) async {
    try {
      await _firestore.collection('reviews').doc(reviewId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review deleted')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Manage Reviews'),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        foregroundColor: Theme.of(context).appBarTheme.foregroundColor,
        actions: [
          IconButton(
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => widget.toggleTheme(!widget.isDark),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('reviews').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final reviews = snapshot.data!.docs;

          // Group reviews by place
          final reviewsByPlace = <String, List<QueryDocumentSnapshot>>{};
          for (final review in reviews) {
            final data = review.data() as Map<String, dynamic>;
            final placeId = data['placeId'] ?? 'unknown';
            reviewsByPlace.putIfAbsent(placeId, () => []).add(review);
          }

          return ListView.builder(
            itemCount: reviewsByPlace.length,
            itemBuilder: (context, index) {
              final placeId = reviewsByPlace.keys.elementAt(index);
              final placeReviews = reviewsByPlace[placeId]!;

              return FutureBuilder<DocumentSnapshot>(
                future: _firestore.collection('places').doc(placeId).get(),
                builder: (context, placeSnapshot) {
                  if (!placeSnapshot.hasData) {
                    return const Card(
                      margin: EdgeInsets.all(8.0),
                      child: ListTile(title: Text('Loading place...')),
                    );
                  }

                  final placeData = placeSnapshot.data!.data() as Map<String, dynamic>?;
                  final placeName = placeData?['name'] ?? 'Unknown Place';

                  return Card(
                    color: Theme.of(context).cardColor,
                    margin: const EdgeInsets.all(8.0),
                    child: ExpansionTile(
                      title: Text(
                        '$placeName (${placeReviews.length} reviews)',
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      children: placeReviews.map((review) {
                        final reviewData = review.data() as Map<String, dynamic>;
                        return ListTile(
                          title: Row(
                            children: [
                              Text(
                                'Rating: ${reviewData['rating'] ?? 0}/5',
                                style: TextStyle(
                                  color: Theme.of(context).textTheme.bodyLarge?.color,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Text(
                                reviewData['userName'] ?? 'Anonymous',
                                style: TextStyle(
                                  color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.7),
                                ),
                              ),
                            ],
                          ),
                          subtitle: Text(
                            reviewData['comment'] ?? '',
                            style: TextStyle(
                              color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.7),
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteReview(review.id),
                          ),
                        );
                      }).toList(),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}