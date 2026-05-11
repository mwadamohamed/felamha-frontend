import 'package:flutter/material.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar( leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xfff0f0f0),),
          onPressed: () => Navigator.pop(context),),
          backgroundColor: Color(0xFF1E1E1E),
          ),
      backgroundColor:Color(0xFF1E1E1E),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

            
              Center(
                child: Text(
                  "Privacy Policy",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: const Color.fromARGB(255, 208, 165, 125),
                  ),
                ),
              ),

              const SizedBox(height: 20),

           
              Text(
                _privacyText,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.6,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const String _privacyText = """
This Privacy Policy describes how we collect, use, and protect your information when you use this application. By accessing our application, you acknowledge that you have read this policy and agree to its terms.

We may collect certain information to ensure the proper functionality of the app. This may include details you voluntarily provide during registration or usage, as well as basic device or analytics data.

Information is collected only to improve and personalize your experience. We may analyze app usage trends to enhance features and performance. Some anonymized data may be shared with trusted third-party services.

We take security seriously and apply all necessary measures to protect your data. You are encouraged to use the app responsibly and manage permissions as needed.

Continued use of the app means you accept the terms of this Privacy Policy. We may update this policy and will inform you of any changes.
""";
