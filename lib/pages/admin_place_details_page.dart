import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'discount_card_widget.dart';

class AdminPlaceDetailsPage extends StatefulWidget {
  final String placeId;
  final Map<String, dynamic> placeData;

  const AdminPlaceDetailsPage({
    super.key,
    required this.placeId,
    required this.placeData,
  });

  @override
  State<AdminPlaceDetailsPage> createState() => _AdminPlaceDetailsPageState();
}

class _AdminPlaceDetailsPageState extends State<AdminPlaceDetailsPage> {
  final _firestore = FirebaseFirestore.instance;
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController();
  final _locationController = TextEditingController();
  final _openHoursController = TextEditingController();

  List<String> _imageUrls = [];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadPlaceData();
  }

  void _loadPlaceData() {
    _nameController.text = widget.placeData['name'] ?? '';
    _descriptionController.text = widget.placeData['description'] ?? '';
    _categoryController.text = widget.placeData['category'] ?? '';
    _locationController.text = widget.placeData['location'] ?? '';
    _openHoursController.text = widget.placeData['openHours'] ?? '';

    final images = widget.placeData['images'] as List<dynamic>? ?? [];
    _imageUrls = images.map((e) => e.toString()).toList();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    _locationController.dispose();
    _openHoursController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageUrls.add('https://via.placeholder.com/300');
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _imageUrls.removeAt(index);
    });
  }

  Future<void> _saveChanges() async {
    if (_nameController.text.isEmpty ||
        _descriptionController.text.isEmpty ||
        _categoryController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await _firestore.collection('placeDetails').doc(widget.placeId).update({
        'name': _nameController.text,
        'description': _descriptionController.text,
        'category': _categoryController.text,
        'location': _locationController.text,
        'openHours': _openHoursController.text,
        'images': _imageUrls,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Place updated successfully')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _deleteDiscount(String discountId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        title: const Text(
          'Delete Discount',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to delete this discount?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _firestore.collection('discounts').doc(discountId).delete();
        final remaining = await _firestore
            .collection('discounts')
            .where('placeId', isEqualTo: widget.placeId)
            .get();
        if (remaining.docs.isEmpty) {
          await _firestore.collection('placeDetails').doc(widget.placeId).update({
            'hasDiscount': false,
          });
        }
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Discount deleted successfully')),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  DateTime? _parseValidUntil(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  Future<void> _editDiscount(String discountId, Map<String, dynamic> data) async {
    final discountController = TextEditingController(text: data['discount']?.toString() ?? '');
    DateTime? validUntil = _parseValidUntil(data['validUntil']);

    await showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Edit Discount',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: discountController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Discount Value',
                      labelStyle: TextStyle(color: Colors.white54),
                      hintStyle: TextStyle(color: Colors.white38),
                      border: OutlineInputBorder(),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.white24),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                            color: Color.fromARGB(255, 208, 165, 125)),
                      ),
                      filled: true,
                      fillColor: Color(0xFF2A2A2A),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () async {
                      final selected = await showDatePicker(
                        context: context,
                        initialDate: validUntil ?? DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(DateTime.now().year + 5),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: const ColorScheme.dark(
                                primary: Color.fromARGB(255, 208, 165, 125),
                                onPrimary: Colors.white,
                                surface: Color(0xFF2A2A2A),
                                onSurface: Colors.white,
                              ),
                              dialogTheme: const DialogThemeData(
                                backgroundColor: Color(0xFF1E1E1E),
                                  ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (selected != null) {
                        validUntil = selected;
                        setModalState(() {});
                      }
                    },
                    child: AbsorbPointer(
                      child: TextField(
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Valid Until',
                          hintText: validUntil == null
                              ? 'Choose date'
                              : '${validUntil!.day}/${validUntil!.month}/${validUntil!.year}',
                          hintStyle: const TextStyle(color: Colors.white38),
                          suffixIcon: const Icon(Icons.calendar_today,
                              color: Colors.white54),
                          labelStyle: const TextStyle(color: Colors.white54),
                          border: const OutlineInputBorder(),
                          enabledBorder: const OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.white24),
                          ),
                          focusedBorder: const OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color.fromARGB(255, 208, 165, 125)),
                          ),
                          filled: true,
                          fillColor: const Color(0xFF2A2A2A),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.white24),
                          ),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            if (discountController.text.isEmpty ||
                                validUntil == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        'Please enter discount value and expiry date')),
                              );
                              return;
                            }
                            final bottomSheetNavigator = Navigator.of(context);
                            final bottomSheetMessenger = ScaffoldMessenger.of(context);
                            try {
                              await _firestore
                                  .collection('discounts')
                                  .doc(discountId)
                                  .update({
                                'discount': discountController.text,
                                'validUntil':
                                    Timestamp.fromDate(validUntil!),
                                'updatedAt': FieldValue.serverTimestamp(),
                              });
                              if (!mounted) return;
                              bottomSheetNavigator.pop();
                              bottomSheetMessenger.showSnackBar(
                                const SnackBar(
                                    content:
                                        Text('Discount updated successfully')),
                              );
                            } catch (e) {
                              if (!mounted) return;
                              bottomSheetMessenger.showSnackBar(
                                SnackBar(content: Text('Error: $e')),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color.fromARGB(255, 208, 165, 125),
                          ),
                          child: const Text('Save'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: const Text('Edit Place', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1E1E1E),
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _saveChanges,
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color.fromARGB(255, 208, 165, 125),
                    ),
                  )
                : const Text(
                    'Save',
                    style: TextStyle(
                      color: Color.fromARGB(255, 208, 165, 125),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Images Section
            const Text(
              'Images',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _imageUrls.length + 1,
                itemBuilder: (context, index) {
                  if (index == _imageUrls.length) {
                    return Container(
                      width: 100,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.add_photo_alternate,
                            color: Colors.white54),
                        onPressed: _pickImage,
                      ),
                    );
                  }

                  return Container(
                    width: 100,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      image: DecorationImage(
                        image: NetworkImage(_imageUrls[index]),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 4,
                          right: 4,
                          child: IconButton(
                            icon: const Icon(Icons.close,
                                color: Colors.redAccent, size: 20),
                            onPressed: () => _removeImage(index),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // Form Fields
            const Text(
              'Place Details',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _nameController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Place Name *',
                labelStyle: TextStyle(color: Colors.white54),
                border: OutlineInputBorder(),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      color: Color.fromARGB(255, 208, 165, 125)),
                ),
                filled: true,
                fillColor: Color(0xFF2A2A2A),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _categoryController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Category *',
                labelStyle: TextStyle(color: Colors.white54),
                border: OutlineInputBorder(),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      color: Color.fromARGB(255, 208, 165, 125)),
                ),
                filled: true,
                fillColor: Color(0xFF2A2A2A),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _locationController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Location',
                labelStyle: TextStyle(color: Colors.white54),
                prefixIcon: Icon(Icons.location_on, color: Colors.white54),
                border: OutlineInputBorder(),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      color: Color.fromARGB(255, 208, 165, 125)),
                ),
                filled: true,
                fillColor: Color(0xFF2A2A2A),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _openHoursController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Open Hours',
                labelStyle: TextStyle(color: Colors.white54),
                hintText: 'e.g., 9:00 AM - 11:00 PM, Open 24 Hours',
                hintStyle: TextStyle(color: Colors.white38),
                prefixIcon: Icon(Icons.access_time, color: Colors.white54),
                border: OutlineInputBorder(),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      color: Color.fromARGB(255, 208, 165, 125)),
                ),
                filled: true,
                fillColor: Color(0xFF2A2A2A),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _descriptionController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Description *',
                labelStyle: TextStyle(color: Colors.white54),
                border: OutlineInputBorder(),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      color: Color.fromARGB(255, 208, 165, 125)),
                ),
                filled: true,
                fillColor: Color(0xFF2A2A2A),
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 32),

            // Discounts Section
            const Text(
              'Discounts',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),

            StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('discounts')
                  .where('placeId', isEqualTo: widget.placeId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Color.fromARGB(255, 208, 165, 125),
                    ),
                  );
                }

                final discounts = snapshot.data!.docs;

                if (discounts.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                      child: Column(
                        children: [
                          Icon(
                            Icons.local_offer_outlined,
                            size: 48,
                            color: Colors.white24,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No discounts yet',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white54,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Add discounts from the Discounts page',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white38,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: discounts.length,
                  itemBuilder: (context, index) {
                    final discount = discounts[index];
                    final data = discount.data() as Map<String, dynamic>;

                    return DiscountCardWidget(
                      discountData: data,
                      discountId: discount.id,
                      onEdit: () => _editDiscount(discount.id, data),
                      onDelete: () => _deleteDiscount(discount.id),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 32),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveChanges,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 208, 165, 125),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Save Changes',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}