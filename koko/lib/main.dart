import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme/app_theme.dart';
import 'providers/theme_provider.dart';
import 'services/database_service.dart';
import 'providers/campus_provider.dart';
import 'providers/feedback_provider.dart';
import 'providers/past_papers_provider.dart';
import 'providers/lost_found_provider.dart';
import 'providers/recommendation_provider.dart';
import 'providers/course_provider.dart';
import 'screens/home_page.dart';
import 'screens/timetable_page.dart';
import 'screens/marketplace_page.dart';
import 'screens/feedback_screen.dart';
import 'screens/poll_screen.dart';
import 'screens/past_papers_screen.dart';
import 'screens/lost_found_screen.dart';
import 'screens/personalized_feed_screen.dart';
import 'screens/settings_screen.dart';
import 'models/recommendation_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  
  // Load theme preference
  final prefs = await SharedPreferences.getInstance();
  final isDarkMode = prefs.getBool('app_dark_mode') ?? true;
  
  runApp(CampusConnectApp(isDarkMode: isDarkMode));
}

class CampusConnectApp extends StatelessWidget {
  final bool isDarkMode;
  
  const CampusConnectApp({super.key, required this.isDarkMode});

  @override
  Widget build(BuildContext context) {
    final dbService = DatabaseService();
    final userId = FirebaseAuth.instance.currentUser?.uid ?? 'guest';

    return MultiProvider(
      providers: [
        // Theme Provider
        ChangeNotifierProvider(
          create: (_) => ThemeProvider()
            ..setThemeMode(isDarkMode ? ThemeMode.dark : ThemeMode.light),
        ),
        // Existing Providers
        ChangeNotifierProvider(
          create: (_) => CampusProvider(db: dbService, userId: userId)..loadAll(),
        ),
        ChangeNotifierProvider(
          create: (_) => FeedbackProvider(userId: userId),
        ),
        ChangeNotifierProvider(
          create: (_) => PastPapersProvider(userId: userId),
        ),
        ChangeNotifierProvider(
          create: (_) => LostFoundProvider(userId: userId),
        ),
        ChangeNotifierProvider(
          create: (_) => RecommendationProvider(userId: userId),
        ),
        ChangeNotifierProvider(
          create: (_) => CourseProvider(userId: userId),
        ),
        Provider<DatabaseService>.value(value: dbService),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Campus Connect',
            debugShowCheckedModeBanner: false,
            
            // Theme Configuration
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            
            home: const HomeScreen(),
            routes: {
              '/timetable': (_) => const TimetablePage(),
              '/marketplace': (_) => const MarketplacePage(),
              '/feedback': (_) => const FeedbackScreen(),
              '/polls': (_) => const PollScreen(),
              '/pastpapers': (_) => const PastPapersScreen(),
              '/lostfound': (_) => const LostFoundScreen(),
              '/settings': (_) => const SettingsScreen(),
              '/personalized_feed': (_) => PersonalizedFeedScreen(
                    profile: StudentProfile(
                      id: userId,
                      name: "Student",
                      department: "Computer Science",
                      interests: ["AI", "Tech"],
                      attendedEvents: [],
                    ),
                  ),
            },
          );
        },
      ),
    );
  }
}