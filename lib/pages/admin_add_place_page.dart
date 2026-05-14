import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

class AdminAddPlacePage extends StatefulWidget {
  const AdminAddPlacePage({super.key});

  @override
  State<AdminAddPlacePage> createState() => _AdminAddPlacePageState();
}

class _AdminAddPlacePageState extends State<AdminAddPlacePage> {
  final _firestore = FirebaseFirestore.instance;
  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _openHoursController = TextEditingController();

  final List<String> _imageUrls = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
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

  Future<void> _addPlace() async {
    if (_nameController.text.isEmpty ||
        _categoryController.text.isEmpty ||
        _descriptionController.text.isEmpty ||
        _locationController.text.isEmpty ||
        _openHoursController.text.isEmpty ||
        _imageUrls.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields and add at least one image')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      await _firestore.collection('placeDetails').add({
        'name': _nameController.text,
        'category': _categoryController.text,
        'description': _descriptionController.text,
        'location': _locationController.text,
        'openHours': _openHoursController.text,
        'images': _imageUrls,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      _clearForm();
      messenger.showSnackBar(
        const SnackBar(content: Text('Place added successfully')),
      );
      navigator.pop();
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _clearForm() {
    _nameController.clear();
    _categoryController.clear();
    _descriptionController.clear();
    _locationController.clear();
    _openHoursController.clear();
    setState(() => _imageUrls.clear());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: const Text('Add New Place', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1E1E1E),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Images Section
            const Text(
              'Place Images',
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

            // Place Details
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
                hintText: 'Enter place name',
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

            TextField(
              controller: _categoryController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Category *',
                labelStyle: TextStyle(color: Colors.white54),
                hintText: 'e.g., Restaurant, Cafe',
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

            TextField(
              controller: _locationController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Location *',
                labelStyle: TextStyle(color: Colors.white54),
                hintText: 'e.g., City, Area, Address',
                hintStyle: TextStyle(color: Colors.white38),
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
                labelText: 'Open Hours *',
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
                hintText: 'Describe the place',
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
              maxLines: 4,
            ),
            const SizedBox(height: 32),

            // Add Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _addPlace,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 208, 165, 125),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  disabledBackgroundColor: Colors.grey[700],
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Add Place',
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