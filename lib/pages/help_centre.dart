import 'package:flutter/material.dart';

class HelpCenterPage extends StatefulWidget {
  const HelpCenterPage({super.key});

  @override
  State<HelpCenterPage> createState() => _HelpCenterPageState();
}

class _HelpCenterPageState extends State<HelpCenterPage> {
  final Color myColor = const Color.fromARGB(255, 208, 165, 125);

  final List<Map<String, String>> faqs = [
    {'q': 'How to add favorites?', 'a': 'Tap the heart icon on any place.'},
    {'q': 'How to reset my password?', 'a': 'Go to settings and tap "Change my password".'},
    {'q': 'Is it free?', 'a': 'Yes, completely free to use.'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar( 
      backgroundColor: Color(0xFF1E1E1E),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xfff0f0f0),),
          onPressed: () => Navigator.pop(context),),),
      backgroundColor: Color(0xFF1E1E1E),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 50),
          Icon(Icons.help, size: 60, color: myColor),
          const SizedBox(height: 10),
          const Text(
            'How can we help?',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFFF0F0F0),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),

         
          ...faqs.map((faq) => _buildFAQ(faq)),

          
          _buildContactSupport(),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildFAQ(Map<String, String> faq) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        iconColor: myColor,
        collapsedIconColor: Colors.white70,
        title: Text(
          faq['q']!,
          style: const TextStyle(color:Color(0xFFF0F0F0)),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              faq['a']!,
              style: const TextStyle(color:Color(0xFFF0F0F0)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactSupport() {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        iconColor: myColor,
        collapsedIconColor: Colors.white70,
        title: Text(
          'Contact Support',
          style: TextStyle(color: myColor, fontWeight: FontWeight.bold),
        ),
        children: [
          ListTile(
            leading: const Icon(Icons.email, color: Colors.white),
            title: const Text(
              'felam7a@gmail.com',
              style: TextStyle(color: Colors.white),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.phone, color: Colors.white),
            title: const Text(
              '+20 123 456 7890',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
