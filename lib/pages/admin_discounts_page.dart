import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminDiscountsPage extends StatefulWidget {
  final bool isDark;
  final ValueChanged<bool> toggleTheme;

  const AdminDiscountsPage({
    super.key,
    required this.isDark,
    required this.toggleTheme,
  });

  @override
  State<AdminDiscountsPage> createState() => _AdminDiscountsPageState();
}

class _AdminDiscountsPageState extends State<AdminDiscountsPage> {
  final _firestore = FirebaseFirestore.instance;
  final _discountController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedPlaceId;
  bool _isLoading = false;

  @override
  void dispose() {
    _discountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _addDiscount() async {
    if (_discountController.text.isEmpty ||
        _descriptionController.text.isEmpty ||
        _selectedPlaceId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _firestore.collection('discounts').add({
        'placeId': _selectedPlaceId,
        'discount': _discountController.text,
        'description': _descriptionController.text,
        'createdAt': FieldValue.serverTimestamp(),
      });

      _clearForm();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Discount added successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _clearForm() {
    _discountController.clear();
    _descriptionController.clear();
    setState(() => _selectedPlaceId = null);
  }

  Future<void> _deleteDiscount(String discountId) async {
    try {
      await _firestore.collection('discounts').doc(discountId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Discount deleted')),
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
        title: const Text('Manage Discounts'),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        foregroundColor: Theme.of(context).appBarTheme.foregroundColor,
        actions: [
          IconButton(
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => widget.toggleTheme(!widget.isDark),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('discounts').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final discounts = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: discounts.length,
                  itemBuilder: (context, index) {
                    final discount = discounts[index];
                    final data = discount.data() as Map<String, dynamic>;

                    return FutureBuilder<DocumentSnapshot>(
                      future: _firestore.collection('places').doc(data['placeId']).get(),
                      builder: (context, placeSnapshot) {
                        if (!placeSnapshot.hasData) {
                          return const Card(
                            margin: EdgeInsets.all(8.0),
                            child: ListTile(title: Text('Loading...')),
                          );
                        }

                        final placeData = placeSnapshot.data!.data() as Map<String, dynamic>?;
                        final placeName = placeData?['name'] ?? 'Unknown Place';

                        return Card(
                          color: Theme.of(context).cardColor,
                          margin: const EdgeInsets.all(8.0),
                          child: ListTile(
                            title: Text(
                              '${data['discount'] ?? ''} - $placeName',
                              style: TextStyle(
                                color: Theme.of(context).textTheme.bodyLarge?.color,
                              ),
                            ),
                            subtitle: Text(
                              data['description'] ?? '',
                              style: TextStyle(
                                color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.7),
                              ),
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteDiscount(discount.id),
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Add New Discount',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                StreamBuilder<QuerySnapshot>(
                  stream: _firestore.collection('places').snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const CircularProgressIndicator();
                    }

                    final places = snapshot.data!.docs;
                    return DropdownButtonFormField<String>(
                      value: _selectedPlaceId,
                      decoration: InputDecoration(
                        labelText: 'Select Place',
                        border: Theme.of(context).inputDecorationTheme.border,
                        enabledBorder: Theme.of(context).inputDecorationTheme.enabledBorder,
                        focusedBorder: Theme.of(context).inputDecorationTheme.focusedBorder,
                        filled: true,
                        fillColor: Theme.of(context).inputDecorationTheme.fillColor,
                      ),
                      items: places.map((place) {
                        final data = place.data() as Map<String, dynamic>;
                        return DropdownMenuItem(
                          value: place.id,
                          child: Text(data['name'] ?? ''),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => _selectedPlaceId = value);
                      },
                    );
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _discountController,
                  decoration: InputDecoration(
                    labelText: 'Discount (e.g., 20% off)',
                    border: Theme.of(context).inputDecorationTheme.border,
                    enabledBorder: Theme.of(context).inputDecorationTheme.enabledBorder,
                    focusedBorder: Theme.of(context).inputDecorationTheme.focusedBorder,
                    filled: true,
                    fillColor: Theme.of(context).inputDecorationTheme.fillColor,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    border: Theme.of(context).inputDecorationTheme.border,
                    enabledBorder: Theme.of(context).inputDecorationTheme.enabledBorder,
                    focusedBorder: Theme.of(context).inputDecorationTheme.focusedBorder,
                    filled: true,
                    fillColor: Theme.of(context).inputDecorationTheme.fillColor,
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _isLoading ? null : _addDiscount,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.black,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : const Text('Add Discount'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}