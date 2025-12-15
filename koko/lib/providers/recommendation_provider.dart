import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
// REMOVED: cloud_firestore - we're using Realtime Database only
import '../models/recommendation_model.dart' hide Announcement;
import '../models/RecommendationAnnouncement.dart';

class RecommendationProvider with ChangeNotifier {
  final String userId;
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  RecommendationProvider({required this.userId});

  // Internal Data Stores
  final List<Announcement> _allAnnouncements = [];
  final List<Event> _allEvents = [];
  
  final List<Announcement> _recommendedAnnouncements = [];
  final List<Event> _recommendedEvents = [];
  List<Event> _collaborativeEvents = [];
  List<Event> _trendingEvents = [];
  List<String> _suggestedSocieties = [];
  
  Map<String, double> _userEngagement = {};
  StudentProfile? _currentProfile;
  
  bool isLoading = false;

  // Getters
  List<Announcement> get recommendedAnnouncements => _recommendedAnnouncements;
  List<Event> get recommendedEvents => _recommendedEvents;
  List<Event> get collaborativeEvents => _collaborativeEvents;
  List<Event> get trendingEvents => _trendingEvents;
  List<String> get suggestedSocieties => _suggestedSocieties;
  StudentProfile? get currentProfile => _currentProfile;

  // =========================
  // Load All Data
  // =========================
  Future<void> loadData() async {
    isLoading = true;
    notifyListeners();

    try {
      // Load announcements
      final annSnap = await _db.child('announcements').get();
      if (annSnap.exists) {
        _allAnnouncements.clear();
        final data = Map<String, dynamic>.from(annSnap.value as Map);
        for (var entry in data.entries) {
          final itemData = Map<String, dynamic>.from(entry.value);
          _allAnnouncements.add(Announcement.fromRecommendation(entry.key, itemData));
        }
      }

      // Load events
      final eventSnap = await _db.child('events').get();
      if (eventSnap.exists) {
        _allEvents.clear();
        final data = Map<String, dynamic>.from(eventSnap.value as Map);
        for (var entry in data.entries) {
          final itemData = Map<String, dynamic>.from(entry.value);
          _allEvents.add(Event(
            id: entry.key,
            title: itemData['title'] ?? '',
            description: itemData['description'] ?? '',
            department: itemData['department'] ?? '',
            date: DateTime.fromMillisecondsSinceEpoch(itemData['date'] ?? 0),
            tags: List<String>.from(itemData['tags'] ?? []),
            popularity: itemData['popularity'] ?? 0,
          ));
        }
      }

      // Load user engagement data
      await _loadUserEngagement();
      
    } catch (e) {
      debugPrint('Error loading recommendation data: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // =========================
  // Load User Engagement History (Using Realtime Database)
  // =========================
  Future<void> _loadUserEngagement() async {
    try {
      final engagementSnap = await _db
          .child('users')
          .child(userId)
          .child('engagement')
          .get();

      if (engagementSnap.exists) {
        _userEngagement.clear();
        final data = Map<String, dynamic>.from(engagementSnap.value as Map);
        data.forEach((key, value) {
          if (value is Map) {
            final itemData = Map<String, dynamic>.from(value);
            _userEngagement[key] = (itemData['score'] ?? 0.0).toDouble();
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading user engagement: $e');
    }
  }

  // =========================
  // Fetch User Profile
  // =========================
  Future<StudentProfile> fetchUserProfile([String? uid]) async {
    final targetUid = uid ?? userId;
    final snapshot = await _db.child('users').child(targetUid).get();

    if (!snapshot.exists) {
      return StudentProfile(
        id: targetUid,
        name: 'Guest',
        department: '',
        interests: [],
        attendedEvents: [],
      );
    }

    final data = Map<String, dynamic>.from(snapshot.value as Map);
    return StudentProfile(
      id: targetUid,
      name: data['name'] ?? 'Student',
      department: data['department'] ?? '',
      interests: List<String>.from(data['interests'] ?? []),
      attendedEvents: List<String>.from(data['attendedEvents'] ?? []),
    );
  }

  // =========================
  // MAIN AI RECOMMENDATION PIPELINE
  // =========================
  Future<void> generateRecommendations(StudentProfile profile) async {
    _currentProfile = profile;
    isLoading = true;
    notifyListeners();

    try {
      // 1. Content-Based Filtering
      await _generateContentBasedRecommendations(profile);

      // 2. Collaborative Filtering
      _collaborativeEvents = await _generateCollaborativeEvents(profile);

      // 3. Trending Events (Popularity-Based)
      _trendingEvents = _generateTrendingEvents();

      // 4. Hybrid Recommendations (Combine all approaches)
      await _generateHybridRecommendations(profile);

      // 5. Society Suggestions
      _suggestedSocieties = _suggestSocieties(profile.interests);

    } catch (e) {
      debugPrint('Error generating recommendations: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // =========================
  // Update User Profile
  // =========================
  Future<void> updateUserProfile(StudentProfile profile) async {
    try {
      await _db.child('users').child(profile.id).set({
        'name': profile.name,
        'department': profile.department,
        'interests': profile.interests,
        'attendedEvents': profile.attendedEvents,
      });
      
      _currentProfile = profile;
      await generateRecommendations(profile);
      
    } catch (e) {
      debugPrint('Error updating user profile: $e');
    }
  }

  // =========================
  // Track User Engagement (Using Realtime Database)
  // =========================
  Future<void> trackEngagement(String itemId, String type, double score) async {
    try {
      final key = '${type}_$itemId';
      _userEngagement[key] = (_userEngagement[key] ?? 0) + score;

      // Save to Realtime Database instead of Firestore
      await _db
          .child('users')
          .child(userId)
          .child('engagement')
          .child(key)
          .set({
        'score': _userEngagement[key],
        'lastUpdated': ServerValue.timestamp, // Using Realtime DB ServerValue
      });
      
    } catch (e) {
      debugPrint('Error tracking engagement: $e');
    }
  }
  
  // =========================
  // Mark Event as Attended
  // =========================
  Future<void> markEventAttended(String eventId) async {
    try {
      if (_currentProfile == null) return;

      final updatedEvents = [..._currentProfile!.attendedEvents, eventId];
      final updatedProfile = StudentProfile(
        id: _currentProfile!.id,
        name: _currentProfile!.name,
        department: _currentProfile!.department,
        interests: _currentProfile!.interests,
        attendedEvents: updatedEvents,
      );

      await updateUserProfile(updatedProfile);
      await trackEngagement(eventId, 'event', 5.0);
      
    } catch (e) {
      debugPrint('Error marking event attended: $e');
    }
  }

  // =========================
  // Refresh Recommendations
  // =========================
  Future<void> refresh() async {
    if (_currentProfile != null) {
      await loadData();
      await generateRecommendations(_currentProfile!);
    }
  }
  
  // =========================
  // Helper Methods (Stubs - implement as needed)
  // =========================
  Future<void> _generateContentBasedRecommendations(StudentProfile profile) async {
    // Simple implementation: match by department and interests
    _recommendedAnnouncements.clear();
    for (var announcement in _allAnnouncements) {
      if (announcement.department == profile.department ||
          profile.interests.any((interest) => 
            announcement.title.toLowerCase().contains(interest.toLowerCase()))) {
        _recommendedAnnouncements.add(announcement);
      }
    }
  }
  
  Future<List<Event>> _generateCollaborativeEvents(StudentProfile currentUser) async {
    // Simple implementation: events from same department
    return _allEvents.where((event) => 
      event.department == currentUser.department
    ).toList();
  }
  
  List<Event> _generateTrendingEvents() {
    // Sort by popularity
    final trending = List<Event>.from(_allEvents);
    trending.sort((a, b) => b.popularity.compareTo(a.popularity));
    return trending.take(5).toList();
  }
  
  Future<void> _generateHybridRecommendations(StudentProfile profile) async {
    // Combine content-based and collaborative
    _recommendedEvents.clear();
    _recommendedEvents.addAll(_collaborativeEvents);
  }
  
  List<String> _suggestSocieties(List<String> interests) {
    // Simple mapping of interests to societies
    final societies = <String>[];
    if (interests.contains('technology') || interests.contains('coding')) {
      societies.add('Computer Science Society');
    }
    if (interests.contains('sports') || interests.contains('fitness')) {
      societies.add('Sports Club');
    }
    if (interests.contains('art') || interests.contains('music')) {
      societies.add('Arts & Culture Society');
    }
    return societies;
  }
}