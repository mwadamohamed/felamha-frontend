import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController firstName = TextEditingController();
  final TextEditingController location = TextEditingController();
  final fb_auth.User? user = fb_auth.FirebaseAuth.instance.currentUser;
  final supabase = Supabase.instance.client;
  
  
  
  Uint8List? _pickedImageBytes;
  String? _imageUrl;
  
  bool _isSaving = false; 

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }
  
  
  Future<void> _loadUserData() async {
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .get();

    if (!doc.exists) return;

    final data = doc.data()!;
    firstName.text = data['fullname'] ?? '';
    location.text = data['location'] ?? '';
    _imageUrl = data['photoURL'] ?? user!.photoURL;

    setState(() {});
  }


  
  
  Future<void> pickImage() async {
    final picker = ImagePicker();
    final XFile? image =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 75);

    if (image == null) return;

    _pickedImageBytes = await image.readAsBytes();
    setState(() {});
  }

  
  Future<String?> _uploadImageToSupabase() async {
    if (_pickedImageBytes == null || user == null) return _imageUrl;

    final fileName = '${user!.uid}.jpg';

    await supabase.storage.from('profileimages').uploadBinary(
          fileName,
          _pickedImageBytes!,
          fileOptions: const FileOptions(
            upsert: true,
            contentType: 'image/jpeg',
          ),
        );

    final imageUrl =
        supabase.storage.from('profileimages').getPublicUrl(fileName);

    return '$imageUrl?v=${DateTime.now().millisecondsSinceEpoch}';
  }

  
  Future<void> _saveProfile() async {
    if (_isSaving) return; 
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final imageUrl = await _uploadImageToSupabase();

      if (imageUrl != null) {
        await user!.updatePhotoURL(imageUrl);
      }

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .set({
        'fullname': firstName.text.trim(),
        'location': location.text.trim(),
        'photoURL': imageUrl,
      }, SetOptions(merge: true));

      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Something went wrong')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return "$label cannot be empty";
          }
          if (value.length < 3) {
            return "$label must be at least 3 characters";
          }
          return null;
        },
        decoration: InputDecoration(
          hintText: label,
          hintStyle: const TextStyle(color: Colors.white54),
          filled: true,
          fillColor: const Color(0xFF2A2A2A),
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(30)),
            borderSide: BorderSide(color: Colors.white24),
          ),
          enabledBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(30)),
            borderSide: BorderSide(color: Colors.white24),
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(30)),
            borderSide: BorderSide(
              color: Color.fromARGB(255, 208, 165, 125),
              width: 2,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        centerTitle: true,
        title: const Text("Edit Profile", style: TextStyle(color: Colors.white)),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _saveProfile,
            child: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color.fromARGB(255, 208, 165, 125),
                    ),
                  )
                : const Text(
                    "Done",
                    style: TextStyle(
                      color: Color.fromARGB(255, 208, 165, 125),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CircleAvatar(
                radius: 55,
                backgroundColor: Colors.grey[400],
                backgroundImage: _pickedImageBytes != null
                    ? MemoryImage(_pickedImageBytes!)
                    : (_imageUrl != null
                        ? NetworkImage(_imageUrl!)
                        : null),
              ),
              TextButton(
                onPressed: pickImage,
                child: const Text(
                  "Change Profile Picture",
                  style: TextStyle(color: Color.fromARGB(255, 208, 165, 125)),
                ),
              ),
              const SizedBox(height: 20),
              _buildField(label: "First Name", controller: firstName),
              _buildField(label: "Location", controller: location),
            ],
          ),
        ),
      ),
    );
  }
}
