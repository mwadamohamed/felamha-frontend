import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminAddDiscountPage extends StatefulWidget {
  const AdminAddDiscountPage({super.key});

  @override
  State<AdminAddDiscountPage> createState() => _AdminAddDiscountPageState();
}

class _AdminAddDiscountPageState extends State<AdminAddDiscountPage> {
  final _firestore = FirebaseFirestore.instance;
  final _discountController = TextEditingController();
  String? _selectedPlaceId;
  DateTime? _validUntil;
  bool _isLoading = false;

  @override
  void dispose() {
    _discountController.dispose();
    super.dispose();
  }

  Future<void> _addDiscount() async {
    if (_discountController.text.isEmpty ||
        _selectedPlaceId == null ||
        _validUntil == null) {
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
        'validUntil': Timestamp.fromDate(_validUntil!),
        'createdAt': FieldValue.serverTimestamp(),
      });

      await _firestore.collection('placeDetails').doc(_selectedPlaceId).update({
        'hasDiscount': true,
      });

      if (!mounted) return;
      _clearForm();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Discount added successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _clearForm() {
    _discountController.clear();
    setState(() {
      _selectedPlaceId = null;
      _validUntil = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: const Text('Add Discount', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1E1E1E),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add New Discount',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),

            // Select Place Dropdown
            StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('placeDetails').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator(
                    color: Color.fromARGB(255, 208, 165, 125),
                  );
                }

                final places = snapshot.data!.docs;
                return DropdownButtonFormField<String>(
                  initialValue: _selectedPlaceId,
                  style: const TextStyle(color: Colors.white),
                  dropdownColor: const Color(0xFF2A2A2A),
                  decoration: InputDecoration(
                    labelText: 'Select Place *',
                    labelStyle: const TextStyle(color: Colors.white54),
                    hintText: 'Choose a place',
                    hintStyle: const TextStyle(color: Colors.white38),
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
                  items: places.map((place) {
                    final data = place.data() as Map<String, dynamic>;
                    return DropdownMenuItem(
                      value: place.id,
                      child: Text(
                        data['name'] ?? 'Unknown',
                        style: const TextStyle(color: Colors.white),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedPlaceId = value);
                  },
                );
              },
            ),
            const SizedBox(height: 20),

            // Discount Input
            TextField(
              controller: _discountController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Discount Value *',
                hintText: 'e.g., 20% off, Buy 1 Get 1',
                hintStyle: TextStyle(color: Colors.white38),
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
            const SizedBox(height: 20),

            // Valid Until Input
            GestureDetector(
              onTap: () async {
                final selectedDate = await showDatePicker(
                  context: context,
                  initialDate: _validUntil ?? DateTime.now(),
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
                if (selectedDate != null) {
                  setState(() => _validUntil = selectedDate);
                }
              },
              child: AbsorbPointer(
                child: TextField(
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Valid Until *',
                    hintText: _validUntil == null
                        ? 'Choose a date'
                        : '${_validUntil!.day}/${_validUntil!.month}/${_validUntil!.year}',
                    hintStyle: const TextStyle(color: Colors.white38),
                    suffixIcon: const Icon(Icons.calendar_today, color: Colors.white54),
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
            const SizedBox(height: 32),

            // Add Discount Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _addDiscount,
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
                        'Add Discount',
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