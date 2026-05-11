import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReviewPage extends StatefulWidget {
  final String placeId;

  const ReviewPage({super.key, required this.placeId});

  @override
  State<ReviewPage> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends State<ReviewPage> {
  Color background = const Color(0xFF1E1E1E);
  Color buttonColor = const Color.fromARGB(255, 208, 165, 125);
  Color reviewTextColor = const Color(0xFFF0F0F0);

  final TextEditingController reviewController = TextEditingController();
  int selectedStars = 0;
  bool _showStarsError = false; 

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  
  double calculateAverage(List<QueryDocumentSnapshot> reviews) {
    if (reviews.isEmpty) return 0;

    double total = 0;
    for (var r in reviews) {
      total += (r['rating'] as int? ?? 0);
    }
    return total / reviews.length;
  }

  Map<int, int> calculateStarCount(List<QueryDocumentSnapshot> reviews) {
    Map<int, int> count = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};

    for (var r in reviews) {
      int rating = r['rating'] as int? ?? 0;
      if (rating >= 1 && rating <= 5) {
        count[rating] = count[rating]! + 1;
      }
    }
    return count;
  }

  Future<void> addReview() async {
    
    if (selectedStars == 0) {
      setState(() {
        _showStarsError = true;
      });
      return;
    }

    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore.collection('reviews').add({
      'comment': reviewController.text.trim(), 
      'rating': selectedStars,
      'placeId': widget.placeId,
      'userId': user.uid,
      'createdAt': Timestamp.now(),
    });

    reviewController.clear();
    setState(() {
      selectedStars = 0;
      _showStarsError = false; 
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('reviews')
            .where('placeId', isEqualTo: widget.placeId)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          final reviews = snapshot.data!.docs;
          final averageRating = calculateAverage(reviews);
          final starCount = calculateStarCount(reviews);

          return CustomScrollView(
            slivers: [
              
              SliverToBoxAdapter(
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                    child: Row(
                      children: [
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          borderRadius: BorderRadius.circular(30),
                          child: const Padding(
                            padding: EdgeInsets.all(6),
                            child: Icon(Icons.arrow_back_ios,
                                color: Colors.white, size: 26),
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Text(
                          "Reviews",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),

              
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            averageRating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 48,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: List.generate(5, (i) {
                                  return Icon(
                                    i < averageRating.round()
                                        ? Icons.star
                                        : Icons.star_border,
                                    color: Colors.amber,
                                    size: 22,
                                  );
                                }),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "${reviews.length} reviews",
                                style:
                                    const TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 25),

                      
                      Column(
                        children: List.generate(5, (i) {
                          int star = 5 - i;
                          int count = starCount[star] ?? 0;
                          double ratio =
                              reviews.isEmpty ? 0 : count / reviews.length;

                          return Row(
                            children: [
                              Text("$star",
                                  style:
                                      const TextStyle(color: Colors.white)),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Container(
                                  height: 10,
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6),
                                    border:
                                        Border.all(color: Colors.grey),
                                  ),
                                  child: FractionallySizedBox(
                                    alignment: Alignment.centerLeft,
                                    widthFactor: ratio,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.amber,
                                        borderRadius:
                                            BorderRadius.circular(6),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text("$count",
                                  style:
                                      const TextStyle(color: Colors.white)),
                            ],
                          );
                        }),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final review = reviews[index];

                    return FutureBuilder<DocumentSnapshot>(
                      future: _firestore
                          .collection('users')
                          .doc(review['userId'])
                          .get(),
                      builder: (context, userSnapshot) {
                        String name = "User";
                        String photo = "";

                        if (userSnapshot.hasData &&
                            userSnapshot.data!.exists) {
                          final userData = userSnapshot.data!.data()
                              as Map<String, dynamic>;
                          name = userData['fullname'] ?? "User";
                          photo = userData['photoURL'] ?? "";
                        }

                        return Container(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 6),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: Colors.grey.shade700),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundImage: photo.isNotEmpty
                                    ? NetworkImage(photo)
                                    : null,
                                child: photo.isEmpty
                                    ? const Icon(Icons.person,
                                        color: Colors.white54)
                                    : null,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: TextStyle(
                                        color: reviewTextColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    if ((review['comment'] ?? "")
                                        .toString()
                                        .isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        review['comment'],
                                        style: const TextStyle(
                                            color: Colors.white70),
                                      ),
                                    ],
                                    const SizedBox(height: 8),
                                    Row(
                                      children:
                                          List.generate(5, (i) {
                                        return Icon(
                                          i <
                                                  (review['rating']
                                                          as int? ??
                                                      0)
                                              ? Icons.star
                                              : Icons.star_border,
                                          color: Colors.amber,
                                          size: 20,
                                        );
                                      }),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                  childCount: reviews.length,
                ),
              ),

          
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    
                    
                    if (_showStarsError)
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.red.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error_outline, color: Colors.red, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "Please select a star rating first!",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    
                    
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Text(
                        "Select stars to rate (required)",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return IconButton(
                          icon: Icon(
                            index < selectedStars
                                ? Icons.star
                                : Icons.star_border,
                            color: Colors.amber,
                            size: 32,
                          ),
                          onPressed: () {
                            setState(() {
                              selectedStars = index + 1;
                              _showStarsError = false; 
                            });
                          },
                        );
                      }),
                    ),
                    
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: TextField(
                        controller: reviewController,
                        style:
                            const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: background,
                          hintText: "Write a comment (optional)",
                          hintStyle: const TextStyle(
                              color: Colors.white70),
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: buttonColor,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                      ),
                      onPressed: addReview,
                      child: const Text(
                        "Add Review",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}