import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:felamhafinal/pages/review_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class PlaceDetailsPage extends StatefulWidget {
  final String placeId;
  const PlaceDetailsPage({super.key, required this.placeId});

  @override
  State<PlaceDetailsPage> createState() => _PlaceDetailsPageState();
}

class _PlaceDetailsPageState extends State<PlaceDetailsPage>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {


  final Color primaryDarkBackground = const Color(0xFF1E1E1E);
  final Color primaryTextColor = const Color(0xFFF0F0F0);
  final Color highlightColor = const Color.fromARGB(255, 208, 165, 125);


  bool isLoading = true;
  bool isFav = false;
  int currentImageIndex = 0;


  late TabController _tabController;
  late PageController _pageController;


  
  Map<String, dynamic>? placeData;
  List<Map<String, dynamic>> discounts = [];
  List<Map<String, dynamic>> reviews = [];
  double averageRating = 0.0;


  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 3, vsync: this);
    _pageController = PageController();

    
    _loadPlaceData();
    _checkIfFavorite();

  }


  @override
  void dispose() {
    _tabController.dispose();
    _pageController.dispose();
    super.dispose();
  }



  Future<void> _loadPlaceData() async {
    try {

      final placeDoc = await FirebaseFirestore.instance
          .collection('placeDetails')
          .doc(widget.placeId)
          .get();

      if (placeDoc.exists) {
        setState(() {
          placeData = placeDoc.data()!;
        });

        
        final discountsSnapshot = await FirebaseFirestore.instance
            .collection('discounts')
            .where('placeId', isEqualTo: widget.placeId)
            .get();

        setState(() {
          discounts = discountsSnapshot.docs
              .map((doc) => {'id': doc.id, ...doc.data()})
              .toList();
        });

       
        await _loadReviews();
      }
    } catch (e) {
      print('Error loading place data: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }




  Future<void> _loadReviews() async {
    try {
      final reviewsSnapshot = await FirebaseFirestore.instance
          .collection('reviews')
          .where('placeId', isEqualTo: widget.placeId)
          .orderBy('createdAt', descending: true)
          .limit(3)
          .get();

      if (reviewsSnapshot.docs.isNotEmpty) {
        setState(() {
          reviews = reviewsSnapshot.docs
              .map((doc) => {'id': doc.id, ...doc.data()})
              .toList();
          
         
          if (reviews.isNotEmpty) {
            double total = 0;
            for (var review in reviews) {
              total += (review['rating'] as num).toDouble();
            }
            averageRating = total / reviews.length;
          }
        });
      }
    } catch (e) {
      print('Error loading reviews: $e');
    }
  }



  Future<void> _checkIfFavorite() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (userDoc.exists) {
      final favorites = userDoc.data()!['favourites'] as List<dynamic>? ?? [];
      setState(() {
        isFav = favorites.contains(widget.placeId);
      });
    }
  }



  Future<void> toggleFavorite() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid);

    final userDoc = await userRef.get();

    if (userDoc.exists) {
      List<dynamic> favorites = userDoc.data()!['favourites'] as List<dynamic>? ?? [];
      
      setState(() {
        isFav = !isFav;
        if (isFav) {
          favorites.add(widget.placeId);
        } else {
          favorites.remove(widget.placeId);
        }
      });

      await userRef.update({'favourites': favorites});

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.black87,
          content: Text(
            isFav ? 'Added to favorites' : 'Removed from favorites',
            style: const TextStyle(fontSize: 18),
          ),
        ),
      );
    }
  }



  void changeImage(int index) {
    setState(() {
      currentImageIndex = index;
    });
  }


  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return 'Unknown date';
    
    try {
      DateTime dateTime;
      
      if (timestamp is Timestamp) {
        dateTime = timestamp.toDate();
      } else {
        return timestamp.toString();
      }
      
      final day = dateTime.day.toString().padLeft(2, '0');
      final month = _getMonthName(dateTime.month);
      final year = dateTime.year.toString();
      
      return '$day $month $year';
    } catch (e) {
      print('Error formatting timestamp: $e');
      return 'Invalid date';
    }
  }


  String _getMonthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }


  @override
  bool get wantKeepAlive => true;


  @override
  Widget build(BuildContext context) {
    super.build(context);


    if (isLoading) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: const Center(
          child: CircularProgressIndicator(
            color: Color.fromARGB(255, 208, 165, 125),
          ),
        ),
      );
    }



    if (placeData == null) {
      return Scaffold(
        backgroundColor: primaryDarkBackground,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Text(
            'Place not found',
            style: TextStyle(
              color: Theme.of(context).textTheme.bodyLarge?.color,
              fontSize: 18,
            ),
          ),
        ),
      );
    }



    final images = List<String>.from(placeData!['images'] ?? []);
    final name = placeData!['name'] ?? 'Unknown Place';
    final location = placeData!['LocationText'] ?? 'Unknown Location';
    final description = placeData!['description'] ?? 'No description available';
    final rawFeatures = placeData!['features'];
    final List<String> features = rawFeatures is List
        ? rawFeatures.map((e) => e.toString()).toList()
        : rawFeatures is String
            ? [rawFeatures]
            : [];
    final openHours = placeData!['openHours']?.toString() ?? '';


    return Scaffold(
      backgroundColor: primaryDarkBackground,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                backgroundColor: Colors.transparent,
                expandedHeight: 300,
                floating: false,
                pinned: false,
                snap: false,
                flexibleSpace: LayoutBuilder(
                  builder: (context, constraints) {
                    final double expandRatio =
                        (constraints.maxHeight - kToolbarHeight) /
                            (300 - kToolbarHeight);
                    final double opacity = expandRatio.clamp(0.0, 1.0);

                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        if (images.isNotEmpty)
                          Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(
                                images[currentImageIndex],
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: Colors.grey[800],
                                    child: const Icon(
                                      Icons.image_not_supported,
                                      color: Colors.white54,
                                      size: 60,
                                    ),
                                  );
                                },
                              ),


                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.center,
                                    colors: [
                                      Theme.of(context).scaffoldBackgroundColor,
                                      Theme.of(context).scaffoldBackgroundColor.withOpacity(0.0),
                                    ],
                                    stops: const [0.0, 0.7],
                                  ),
                                ),
                              ),
                            ],
                          )


                        else
                          Container(
                            color: Colors.grey[800],
                            child: const Center(
                              child: Icon(
                                Icons.location_on,
                                color: Colors.white54,
                                size: 80,
                              ),
                            ),
                          ),


                        
                        Positioned(
                          top: MediaQuery.of(context).padding.top + 12,
                          right: 16,
                          child: Opacity(
                            opacity: opacity,
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.6),
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: Icon(
                                  isFav
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: isFav ? Colors.red : Colors.white,
                                  size: 22,
                                ),
                                onPressed: toggleFavorite,
                                padding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                leading: Container(),
              ),



              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),


                      Text(
                        name,
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),


                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (averageRating >= 0.5) ...[
                            for (int i = 0; i < 5; i++)
                              Icon(
                                i < averageRating.floor()
                                    ? Icons.star
                                    : (i < averageRating.ceil()
                                        ? Icons.star_half
                                        : Icons.star_border),
                                color: Colors.amber,
                                size: 20,
                              ),
                            const SizedBox(width: 8),
                            Text(
                              '${averageRating.toStringAsFixed(1)} Rating',
                              style: TextStyle(
                                color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                                fontSize: 14,
                              ),
                            ),
                          ] else
                            Text(
                              'No ratings yet',
                              style: TextStyle(
                                color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                                fontSize: 14,
                              ),
                            ),
                        ],
                      ),


                      const SizedBox(height: 24),


                      if (images.isNotEmpty)
                        SizedBox(
                          height: 90,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: images.length,
                            itemBuilder: (context, index) {
                              return GestureDetector(
                                onTap: () => changeImage(index),
                                child: Container(
                                  width: 85,
                                  height: 85,
                                  margin: EdgeInsets.only(
                                    right: index < images.length - 1 ? 16 : 0,
                                    left: index == 0 ? 4 : 0,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: currentImageIndex == index
                                          ? highlightColor
                                          : Colors.white.withOpacity(0.4),
                                      width: 2.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.3),
                                        blurRadius: 6,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.network(
                                      images[index],
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          color: Colors.grey[800],
                                          child: const Icon(
                                            Icons.image_not_supported,
                                            color: Colors.white54,
                                            size: 24,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),


                      const SizedBox(height: 28),

                      SizedBox(
                        height: 40,
                        child: TabBar(
                          controller: _tabController,
                          onTap: (index) {
                            _pageController.animateToPage(
                              index,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          },

                          indicatorColor: highlightColor,
                          labelColor: highlightColor,
                          unselectedLabelColor:
                              Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                          tabs: const [
                            Tab(text: 'Description'),
                            Tab(text: 'Discounts'),
                            Tab(text: 'Reviews'),
                          ],
                          overlayColor: WidgetStateProperty.all(
                              Colors.transparent),
                        ),
                      ),

                      SizedBox(
                        height: _getPageViewHeight(context),
                        child: PageView(
                          controller: _pageController,
                          onPageChanged: (index) {
                            _tabController.animateTo(index);
                          },
                          
                          
                            children: [
                            SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              child: _buildDescriptionSection(
                                description: description,
                                features: features,
                                openHours: openHours,
                                location: location,
                              ),
                            ),
                            SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              child: _buildDiscountsSection(),
                            ),
                            SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              child: _buildReviewsSection(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

        //back
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 16,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 22,
                ),
                onPressed: () => Navigator.pop(context),
                padding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _getPageViewHeight(BuildContext context) {
    return MediaQuery.of(context).size.height * 0.5;
  }


  Widget _buildDescriptionSection({
    required String description,
    required List<String> features,
    required String openHours,
    required String location,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),

          Text(
            description,
            style: TextStyle(
              color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.8),
              fontSize: 16,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          

        
          _buildInfoRow(Icons.location_on, location),
          
          
          if (openHours.isNotEmpty) ...[
            _buildInfoRow(Icons.access_time, 'Opening Hours'),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 32, bottom: 8),
              child: Text(
                openHours,
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),
            ),
          ],
          
          
          if (features.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildInfoRow(Icons.check_circle, 'Features'),
            const SizedBox(height: 8),
            for (var feature in features)
              Padding(
                padding: const EdgeInsets.only(left: 32, bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• ',
                      style: TextStyle(
                        color: highlightColor,
                        fontSize: 14,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        feature,
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildDiscountsSection() {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          
          if (discounts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'No discounts available',
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6),
                  fontSize: 16,
                ),
              ),
            )
          else
            for (var discount in discounts)
              _buildDiscountCard(
                discount['details']?.toString() ?? 'Discount',
                discount['validUntil'] != null 
                    ? 'Valid until: ${_formatTimestamp(discount['validUntil'])}'
                    : 'No expiration date',
              ),
        ],
      ),
    );
  }


  Widget _buildReviewsSection() {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [


          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              
              Text(
                'Reviews',
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              
              
              if (reviews.isNotEmpty)
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => ReviewPage(placeId: widget.placeId)),
                    );
                  },
                  child: Text(
                    'See All',
                    style: TextStyle(color: highlightColor),
                  ),
                ),
            ],
          ),


          const SizedBox(height: 16),
          
          if (reviews.isEmpty)
            _buildNoReviewsSection()
          else
            _buildExistingReviewsSection(),
        ],
      ),
    );
  }

  Widget _buildNoReviewsSection() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          margin: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: primaryDarkBackground.withOpacity(0.3),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: highlightColor.withOpacity(0.2),
            ),
          ),
          child: Column(
            children: [
              Icon(
                Icons.reviews_outlined,
                color: highlightColor,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                'No reviews yet',
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Be the first to share your experience!',
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ReviewPage(placeId: widget.placeId),
                    ),
                  );
                },
                
                style: ElevatedButton.styleFrom(
                  backgroundColor: highlightColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 12,
                  ),
                ),
                
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Add Your Review',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExistingReviewsSection() {
    return Column(
      children: [
        for (var review in reviews.take(3))
          FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance
                .collection('users')
                .doc(review['userId'])
                .get(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(
                  height: 100,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Color.fromARGB(255, 208, 165, 125),
                    ),
                  ),
                );
              }
              
              final userData = snapshot.data?.data() as Map<String, dynamic>?;
              final userName = userData?['fullname'] ?? 'Unknown User';
              final userPhotoUrl = userData?['photoURL']?.toString();
              final rating = (review['rating'] as num?)?.toDouble() ?? 0.0;
              
              return _buildReviewCard(
                userName,
                userPhotoUrl,
                rating,
                review['comment']?.toString() ?? '',
                review['createdAt'] != null 
                    ? _formatTimestamp(review['createdAt'])
                    : '',
              );
            },
          ),
      ],
    );
  }



  Widget _buildInfoRow(IconData icon, String text) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start, 
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2), 
          child: Icon(icon, color: highlightColor, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Text(
              text,
              style: TextStyle(
                color: primaryTextColor.withOpacity(0.8),
                fontSize: 16,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}



  Widget _buildDiscountCard(String title, String subtitle) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: primaryDarkBackground.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: highlightColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.local_offer_outlined,
                  color: highlightColor, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 28),
            child: Text(
              subtitle,
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(
      String name, String? photoUrl, double rating, String comment, String date) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: primaryDarkBackground.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: highlightColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: highlightColor.withOpacity(0.3),
                    width: 1.5,
                  ),
                  image: photoUrl != null && photoUrl.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(photoUrl),
                          fit: BoxFit.cover,
                        )
                      : null,
                  color: photoUrl == null || photoUrl.isEmpty
                      ? highlightColor.withOpacity(0.2)
                      : null,
                ),
                child: photoUrl == null || photoUrl.isEmpty
                    ? Icon(
                        Icons.person,
                        color: highlightColor,
                        size: 24,
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star,
                            color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          rating.toStringAsFixed(1),
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.8),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (date.isNotEmpty)
                          Text(
                            '• $date',
                            style: TextStyle(
                              color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6),
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            comment,
            style: TextStyle(
              color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }
}