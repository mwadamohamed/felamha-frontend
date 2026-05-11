import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:felamhafinal/pages/place_details.dart';
import 'package:flutter/material.dart';

class DiscountsPage extends StatefulWidget {
  final bool isDark;
  final ValueChanged<bool> toggleTheme;

  const DiscountsPage({
    super.key,
    required this.isDark,
    required this.toggleTheme,
  });

  @override
  State<DiscountsPage> createState() => _DiscountsPageState();
}
  
class _DiscountsPageState extends State<DiscountsPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
        
          SliverToBoxAdapter(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Discounts",
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
                      onPressed: () => widget.toggleTheme?.call(!widget.isDark),
                    ),
                  ],
                ),
              ),
            ),
          ),

          
          StreamBuilder<QuerySnapshot>(
            stream: _firestore
                .collection('discounts')
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: 60),
                    child: Center(
                        child: CircularProgressIndicator(color: Colors.white)),
                  ),
                );
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: 60),
                    child: Center(
                      child: Text(
                        "No discounts available",
                        style: TextStyle(color: Colors.white54, fontSize: 16),
                      ),
                    ),
                  ),
                );
              }

              final discountsDocs = snapshot.data!.docs;

              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final discount = discountsDocs[index];
                    final String placeId = discount['placeId'];
                    final String details = discount['details'];

                    return FutureBuilder<DocumentSnapshot>(
                      future: _firestore
                          .collection('placeDetails')
                          .doc(placeId)
                          .get(),
                      builder: (context, placeSnapshot) {
                        if (!placeSnapshot.hasData) {
                          return const SizedBox.shrink();
                        }

                        final placeData =
                            placeSnapshot.data!.data() as Map<String, dynamic>;

                        final String placeName = placeData['name'] ?? '';
                        final List images =
                            placeData['images'] ?? [];

                        final String imageUrl =
                            images.isNotEmpty ? images.first : '';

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
                                    builder: (context) =>
                                        PlaceDetailsPage(placeId: placeId),
                                  ),
                                );
                              },
                              leading: CircleAvatar(
                                radius: 28,
                                backgroundColor: Colors.white,
                                backgroundImage: imageUrl.isNotEmpty
                                    ? NetworkImage(imageUrl)
                                    : null,
                                child: imageUrl.isEmpty
                                    ? const Icon(Icons.store,
                                        color: Colors.black)
                                    : null,
                              ),
                              title: Text(
                                placeName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                details,
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 14,
                                ),
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color:
                                      Color.fromARGB(255, 208, 165, 125),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.arrow_forward_ios,
                                    size: 16, color: Colors.black),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                  childCount: discountsDocs.length,
                ),
              );
            },
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}