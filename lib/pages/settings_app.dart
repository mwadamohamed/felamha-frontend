import 'package:felamhafinal/pages/Change_password.dart';
import 'package:felamhafinal/pages/about_app.dart';
import 'package:felamhafinal/pages/help_centre.dart';
import 'package:felamhafinal/pages/privacyPolicy.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

const Color _kPrimaryDarkColor = Color(0xFF1E1E1E);
const Color _kSurfaceColor = Color(0xFF1E1E1E);
const Color _kAccentColor = Color(0xFFC89B6D);
const Color _kTextColor = Color(0xFFF0F0F0);
const Color _kSubtitleColor = Colors.grey;
const Color _kHeaderColor = Color(0xFF8D8D8D);

class SettingsTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final IconData leadingIcon;
  final Color iconColor;
  final VoidCallback onTap;

  const SettingsTile({
    required this.title,
    this.subtitle,
    this.trailing,
    required this.leadingIcon,
    this.iconColor = _kAccentColor,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(leadingIcon, color: iconColor),
      ),
      title: Text(title, style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color)),
      subtitle: subtitle != null
          ? Text(subtitle!, style: TextStyle(color: Colors.grey))
          : null,
      trailing: trailing ??
          Icon(
            CupertinoIcons.chevron_right,
            size: 18,
            color: Colors.grey,
          ),
      onTap: onTap,
    );
  }
}

class SettingsPage extends StatefulWidget {
  final bool isDark;
  final ValueChanged<bool> onThemeChanged;

  const SettingsPage({
    super.key,
    required this.isDark,
    required this.onThemeChanged,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  Widget _buildDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Divider(
        height: 1,
        thickness: 0.5,
        color: Color(0xFF3A3A3A),
      ),
    );
  }

  Widget _buildHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, top: 25, bottom: 10),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: _kHeaderColor,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kPrimaryDarkColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xfff0f0f0),),
          onPressed: () => Navigator.pop(context),),  
        backgroundColor: _kPrimaryDarkColor,
        title: const Text(
          'Settings',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: _kTextColor,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),

      body: ListView(
        children: [
          _buildHeader('ACCOUNT & PERSONALIZATION'),

          SettingsTile(
            title: 'Change Password',
            leadingIcon: CupertinoIcons.lock_fill,
            iconColor: Colors.red,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ChangePasswordScreen(),
                ),
              );
            },
          ),
          _buildDivider(),

          SettingsTile(
            title: 'Theme',
            subtitle: widget.isDark ? 'Dark' : 'Light',
            leadingIcon: widget.isDark ? CupertinoIcons.moon_fill : CupertinoIcons.sun_max_fill,
            iconColor: _kAccentColor,
            trailing: Switch(
              value: widget.isDark,
              onChanged: (value) {
                widget.onThemeChanged(!widget.isDark);
              },
              activeThumbColor: _kAccentColor,
            ),
            onTap: () {
              widget.onThemeChanged(!widget.isDark);
            },
          ),
          _buildDivider(),

          _buildHeader('PRIVACY & SUPPORT'),

          SettingsTile(
            title: 'Privacy Policy',
            leadingIcon: CupertinoIcons.shield_lefthalf_fill,
            iconColor: Colors.green,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PrivacyPolicyPage(),
                ),
              );
            },
          ),
          _buildDivider(),

          SettingsTile(
            title: 'Help Center',
            leadingIcon: CupertinoIcons.question_circle_fill,
            iconColor: Colors.blue,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const HelpCenterPage(),
                ),
              );
            },
          ),

          _buildHeader('ABOUT APP'),

          SettingsTile(
            title: 'About App',
            subtitle: 'Version 1.0.0',
            leadingIcon: CupertinoIcons.info_circle_fill,
            iconColor: _kAccentColor,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AboutAppPage(),
                ),
              );
            },
          ),

          const SizedBox(height: 50),
        ],
      ),
    );
  }
}
