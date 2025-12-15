import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../screens/announcements_screens.dart';
import '../screens/timetable_page.dart';
import '../screens/marketplace_page.dart';
import '../screens/lost_found_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/personalized_feed_screen.dart';
import '../screens/settings_screen.dart'; // Note: your file is named setting_screen.dart

import '../providers/recommendation_provider.dart';
import '../models/recommendation_model.dart';
import '../providers/theme_provider.dart'; // Use your existing theme_provider.dart
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  bool _loadingProfile = false;

  final List<Widget> _screens = [
    const AnnouncementsScreen(),
    const TimetablePage(),
    const MarketplacePage(),
    const LostFoundScreen(),
    const ProfileScreen(),
  ];
  // =========================
  // Navigate to Personalized Feed
  // =========================
  Future<void> _openPersonalizedFeed(BuildContext context) async {
    setState(() => _loadingProfile = true);

    final provider =
        Provider.of<RecommendationProvider>(context, listen: false);

    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';

    final StudentProfile profile = await provider.fetchUserProfile(uid);

    if (!mounted) return;
    
    setState(() => _loadingProfile = false);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PersonalizedFeedScreen(profile: profile),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      drawer: Drawer(
        backgroundColor: AppTheme.getCardColor(context),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: AppTheme.getPrimaryColor(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Icon(
                    Icons.school,
                    size: 48,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Campus Connect',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            _drawerItem(
              icon: Icons.announcement,
              title: 'Announcements',
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 0);
              },
            ),

            _drawerItem(
              icon: Icons.store,
              title: 'Marketplace',
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 2);
              },
            ),

            _drawerItem(
              icon: Icons.feed,
              title: 'Personalized Feed',
              onTap: () {
                Navigator.pop(context);
                _openPersonalizedFeed(context);
              },
            ),

            _drawerItem(
              icon: Icons.settings,
              title: 'Settings',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),

            const Divider(),

            ListTile(
              leading: Icon(
                Theme.of(context).brightness == Brightness.dark
                    ? Icons.light_mode
                    : Icons.dark_mode,
                color: AppTheme.getPrimaryColor(context),
              ),
              title: Text(
                Theme.of(context).brightness == Brightness.dark
                    ? 'Light Mode'
                    : 'Dark Mode',
                style: TextStyle(color: AppTheme.getTextColor(context)),
              ),
              onTap: () {
                Provider.of<ThemeProvider>(context, listen: false).toggleTheme();
              },
            ),
          ],
        ),
      ),

      body: Stack(
        children: [
          _screens[_currentIndex],
          if (_loadingProfile)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: AppTheme.getPrimaryColor(context),
        unselectedItemColor: AppTheme.getSecondaryTextColor(context),
        backgroundColor: AppTheme.getCardColor(context),
        type: BottomNavigationBarType.fixed,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.announcement),
            label: 'Announcements',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.schedule),
            label: 'Timetable',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.store),
            label: 'Marketplace',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Lost & Found',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // =========================
  // Drawer Item Helper
  // =========================
  Widget _drawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.getPrimaryColor(context)),
      title: Text(
        title,
        style: TextStyle(color: AppTheme.getTextColor(context)),
      ),
      onTap: onTap,
    );
  }
}