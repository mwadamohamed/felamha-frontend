import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminReviewsPage extends StatefulWidget {
  const AdminReviewsPage({super.key});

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
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: const Text('Manage Reviews', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1E1E1E),
        foregroundColor: Colors.white,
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
            final placeId = data['placeId'];

            // ✅ تجاهل أي review مالهاش placeId صحيح
            if (placeId == null || placeId.toString().trim().isEmpty) continue;

            reviewsByPlace.putIfAbsent(placeId.toString(), () => []).add(review);
          }

          if (reviewsByPlace.isEmpty) {
            return const Center(
              child: Text(
                'No reviews found',
                style: TextStyle(color: Colors.white54),
              ),
            );
          }

          return ListView.builder(
            itemCount: reviewsByPlace.length,
            itemBuilder: (context, index) {
              final placeId = reviewsByPlace.keys.elementAt(index);
              final placeReviews = reviewsByPlace[placeId]!;

              return FutureBuilder<DocumentSnapshot>(
                future: placeId.isNotEmpty
                    ? _firestore.collection('placeDetails').doc(placeId).get()
                    : Future.value(null),
                builder: (context, placeSnapshot) {
                  if (!placeSnapshot.hasData || placeSnapshot.data == null) {
                    return const SizedBox.shrink();
                  }

                  final placeData =
                      placeSnapshot.data!.data() as Map<String, dynamic>?;
                  final placeName = placeData?['name'] ?? 'Unknown Place';

                  return Card(
                    color: const Color(0xFF2A2A2A),
                    margin: const EdgeInsets.all(8.0),
                    child: ExpansionTile(
                      title: Text(
                        '$placeName (${placeReviews.length} reviews)',
                        style: const TextStyle(
                          color: Colors.white,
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
                                style: const TextStyle(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Text(
                                reviewData['userName'] ?? 'Anonymous',
                                style: const TextStyle(
                                  color: Colors.white54,
                                ),
                              ),
                            ],
                          ),
                          subtitle: Text(
                            reviewData['comment'] ?? '',
                            style: const TextStyle(
                              color: Colors.white54,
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