import 'package:flutter/material.dart';

class AboutAppPage extends StatelessWidget {
  final Color myColor = const Color.fromARGB(255, 208, 165, 125);

  const AboutAppPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(

          appBar: AppBar( leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xfff0f0f0),),
          onPressed: () => Navigator.pop(context),),
          backgroundColor: Color(0xFF1E1E1E),
          ),
      backgroundColor: Color(0xFF1E1E1E),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 50),

            Icon(Icons.travel_explore, size: 80, color: myColor),

            const SizedBox(height: 20),

            const Text(
              'Felam7a Egypt App',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Version 1.0.0',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 20),

            const Text(
              'felamha app helps you discover amazing places in Egypt.',
              style: TextStyle(fontSize: 16, color: Color(0xFFF0F0F0)),
            ),

            const SizedBox(height: 20),

            _buildFeature('Explore Egyptian landmarks'),
            _buildFeature('Save favorite places'),
            _buildFeature('View available offers'),

            const Spacer(),

            const Text(
              '© 2025 Felam7a app',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildFeature(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(Icons.check, color: myColor),
          const SizedBox(width: 10),
          Text(text, style: const TextStyle(color:Color(0xFFF0F0F0))),
        ],
      ),
    );
  }
}