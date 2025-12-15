import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  final String userId = FirebaseAuth.instance.currentUser?.uid ?? '';

  // Notification Settings
  bool _announcementsNotif = true;
  bool _academicNotif = true;
  bool _eventsNotif = true;
  bool _alertsNotif = true;
  bool _lostFoundNotif = true;
  bool _marketplaceNotif = true;
  bool _pollsNotif = true;

  // Privacy Settings
  bool _profileVisible = true;
  bool _showEmail = true;
  bool _showPhone = false;
  bool _allowMessaging = true;

  // App Settings
  String _language = 'English';

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      setState(() {
        _announcementsNotif = prefs.getBool('notif_announcements') ?? true;
        _academicNotif = prefs.getBool('notif_academic') ?? true;
        _eventsNotif = prefs.getBool('notif_events') ?? true;
        _alertsNotif = prefs.getBool('notif_alerts') ?? true;
        _lostFoundNotif = prefs.getBool('notif_lostfound') ?? true;
        _marketplaceNotif = prefs.getBool('notif_marketplace') ?? true;
        _pollsNotif = prefs.getBool('notif_polls') ?? true;
        _profileVisible = prefs.getBool('privacy_profile_visible') ?? true;
        _showEmail = prefs.getBool('privacy_show_email') ?? true;
        _showPhone = prefs.getBool('privacy_show_phone') ?? false;
        _allowMessaging = prefs.getBool('privacy_allow_messaging') ?? true;
        _language = prefs.getString('app_language') ?? 'English';
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading settings: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveNotificationSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notif_$key', value);
  }

  Future<void> _savePrivacySetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('privacy_$key', value);
    await _db.child('users/$userId/privacy').update({key: value});
  }

  Future<void> _saveAppSetting(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) {
      await prefs.setBool('app_$key', value);
    } else if (value is String) {
      await prefs.setString('app_$key', value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppTheme.getBackgroundColor(context),
        appBar: AppBar(title: const Text('Settings')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(title: const Text('Settings'), elevation: 0),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader('Notifications', Icons.notifications),
          _buildSettingsCard([
            _buildSwitchTile('Announcements', 'General campus announcements', _announcementsNotif, (v) {
              setState(() => _announcementsNotif = v);
              _saveNotificationSetting('announcements', v);
            }),
            const Divider(height: 1),
            _buildSwitchTile('Academic Notices', 'Important academic updates', _academicNotif, (v) {
              setState(() => _academicNotif = v);
              _saveNotificationSetting('academic', v);
            }),
            const Divider(height: 1),
            _buildSwitchTile('Events', 'Upcoming campus events', _eventsNotif, (v) {
              setState(() => _eventsNotif = v);
              _saveNotificationSetting('events', v);
            }),
            const Divider(height: 1),
            _buildSwitchTile('Alerts', 'Urgent campus alerts', _alertsNotif, (v) {
              setState(() => _alertsNotif = v);
              _saveNotificationSetting('alerts', v);
            }),
            const Divider(height: 1),
            _buildSwitchTile('Lost & Found', 'Item match notifications', _lostFoundNotif, (v) {
              setState(() => _lostFoundNotif = v);
              _saveNotificationSetting('lostfound', v);
            }),
            const Divider(height: 1),
            _buildSwitchTile('Marketplace', 'Messages and listing updates', _marketplaceNotif, (v) {
              setState(() => _marketplaceNotif = v);
              _saveNotificationSetting('marketplace', v);
            }),
            const Divider(height: 1),
            _buildSwitchTile('Polls & Feedback', 'New polls and feedback responses', _pollsNotif, (v) {
              setState(() => _pollsNotif = v);
              _saveNotificationSetting('polls', v);
            }),
          ]),
          const SizedBox(height: 24),
          _buildSectionHeader('Privacy', Icons.lock),
          _buildSettingsCard([
            _buildSwitchTile('Profile Visibility', 'Allow others to see your profile', _profileVisible, (v) {
              setState(() => _profileVisible = v);
              _savePrivacySetting('profile_visible', v);
            }),
            const Divider(height: 1),
            _buildSwitchTile('Show Email', 'Display email on your profile', _showEmail, (v) {
              setState(() => _showEmail = v);
              _savePrivacySetting('show_email', v);
            }),
            const Divider(height: 1),
            _buildSwitchTile('Show Phone Number', 'Display phone on your profile', _showPhone, (v) {
              setState(() => _showPhone = v);
              _savePrivacySetting('show_phone', v);
            }),
            const Divider(height: 1),
            _buildSwitchTile('Allow Messaging', 'Let other students message you', _allowMessaging, (v) {
              setState(() => _allowMessaging = v);
              _savePrivacySetting('allow_messaging', v);
            }),
          ]),
          const SizedBox(height: 24),
          _buildSectionHeader('Appearance', Icons.palette),
          _buildSettingsCard([
            SwitchListTile(
              title: Text('Dark Mode', style: TextStyle(color: AppTheme.getTextColor(context), fontWeight: FontWeight.w500)),
              subtitle: Text(isDark ? 'Midnight Blue theme' : 'Light Rain theme', style: TextStyle(color: AppTheme.getSecondaryTextColor(context))),
              value: isDark,
              onChanged: (v) => themeProvider.toggleTheme(),
              secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode, color: AppTheme.getPrimaryColor(context)),
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(Icons.language, color: AppTheme.getPrimaryColor(context)),
              title: Text('Language', style: TextStyle(color: AppTheme.getTextColor(context), fontWeight: FontWeight.w500)),
              subtitle: Text(_language, style: TextStyle(color: AppTheme.getSecondaryTextColor(context))),
              trailing: Icon(Icons.arrow_forward_ios, color: AppTheme.getSecondaryTextColor(context), size: 16),
              onTap: _showLanguageDialog,
            ),
          ]),
          const SizedBox(height: 24),
          _buildSectionHeader('Account', Icons.person),
          _buildSettingsCard([
            ListTile(
              leading: Icon(Icons.password, color: AppTheme.getPrimaryColor(context)),
              title: Text('Change Password', style: TextStyle(color: AppTheme.getTextColor(context), fontWeight: FontWeight.w500)),
              trailing: Icon(Icons.arrow_forward_ios, color: AppTheme.getSecondaryTextColor(context), size: 16),
              onTap: _showChangePasswordDialog,
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.delete_forever, color: AppTheme.error),
              title: const Text('Delete Account', style: TextStyle(color: AppTheme.error, fontWeight: FontWeight.w500)),
              trailing: Icon(Icons.arrow_forward_ios, color: AppTheme.getSecondaryTextColor(context), size: 16),
              onTap: _showDeleteAccountDialog,
            ),
          ]),
          const SizedBox(height: 24),
          _buildLogoutButton(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.getPrimaryColor(context), size: 24),
          const SizedBox(width: 8),
          Text(title, style: TextStyle(color: AppTheme.getTextColor(context), fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Card(color: AppTheme.getCardColor(context), child: Column(children: children));
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      title: Text(title, style: TextStyle(color: AppTheme.getTextColor(context), fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: TextStyle(color: AppTheme.getSecondaryTextColor(context))),
      value: value,
      onChanged: onChanged,
    );
  }

  Widget _buildLogoutButton() {
    return ElevatedButton.icon(
      onPressed: () async {
        await FirebaseAuth.instance.signOut();
        if (mounted) Navigator.of(context).pushReplacementNamed('/');
      },
      icon: const Icon(Icons.logout),
      label: const Text('Logout'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.error,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        minimumSize: const Size(double.infinity, 50),
      ),
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.getCardColor(context),
        title: Text('Select Language', style: TextStyle(color: AppTheme.getTextColor(context))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['English', 'Urdu', 'Arabic'].map((lang) {
            return RadioListTile<String>(
              title: Text(lang, style: TextStyle(color: AppTheme.getTextColor(context))),
              value: lang,
              groupValue: _language,
              onChanged: (value) {
                setState(() => _language = value!);
                _saveAppSetting('language', value!);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showChangePasswordDialog() {
    final oldPass = TextEditingController();
    final newPass = TextEditingController();
    final confirmPass = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.getCardColor(context),
        title: Text('Change Password', style: TextStyle(color: AppTheme.getTextColor(context))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: oldPass, obscureText: true, decoration: const InputDecoration(labelText: 'Current Password')),
            TextField(controller: newPass, obscureText: true, decoration: const InputDecoration(labelText: 'New Password')),
            TextField(controller: confirmPass, obscureText: true, decoration: const InputDecoration(labelText: 'Confirm Password')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (newPass.text != confirmPass.text) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Passwords do not match')));
                return;
              }
              try {
                final user = FirebaseAuth.instance.currentUser;
                final cred = EmailAuthProvider.credential(email: user!.email!, password: oldPass.text);
                await user.reauthenticateWithCredential(cred);
                await user.updatePassword(newPass.text);
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password changed')));
                }
              } catch (e) {
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
              }
            },
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.getCardColor(context),
        title: Text('Delete Account', style: TextStyle(color: AppTheme.getTextColor(context))),
        content: Text('Are you sure? This cannot be undone.', style: TextStyle(color: AppTheme.getSecondaryTextColor(context))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              try {
                await _db.child('users/$userId').remove();
                await FirebaseAuth.instance.currentUser?.delete();
                if (mounted) Navigator.of(context).pushReplacementNamed('/');
              } catch (e) {
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}