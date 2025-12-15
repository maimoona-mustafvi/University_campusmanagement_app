// lib/providers/campus_provider.dart

import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/course_models.dart';
import '../models/marketplace_models.dart';

class CampusProvider extends ChangeNotifier {
  final DatabaseService db;
  final String userId;

  CampusProvider({
    required this.db,
    required this.userId,
  });

  List<Course> _courses = [];
  List<MarketplaceItem> _marketplaceItems = [];

  List<Course> get courses => _courses;
  List<MarketplaceItem> get marketplaceItems => _marketplaceItems;

  bool isLoading = false;
  String? errorMessage;

  Future<void> loadAll() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final coursesData = await db.getUserCourses(userId);
      _courses = coursesData.map((data) {
        final map = data is Map<String, dynamic> ? data : <String, dynamic>{};
        return Course.fromMap(map);
      }).toList();

      final marketplaceData = await db.getMarketplaceItems();
      _marketplaceItems = marketplaceData.map((data) {
        final map = data is Map<String, dynamic> ? data : <String, dynamic>{};
        final id = map['id'] ?? '';
        return MarketplaceItem.fromMap(map, id);
      }).toList();

      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString();
      debugPrint('Error loading data: $e');
      notifyListeners();
    }
  }

  Future<String?> registerCourse(Course course) async {
    try {
      await db.registerCourse(userId, course.toMap());
      await loadAll();
      return null;
    } catch (e) {
      debugPrint('Error registering course: $e');
      return 'Failed to register course';
    }
  }

  Future<void> createListing(MarketplaceItem item) async {
    try {
      await db.createMarketplaceListing(
        title: item.title,
        description: item.description,
        category: item.category,
        price: item.price,
        sellerId: userId,
      );
      await loadAll();
    } catch (e) {
      debugPrint('Error creating listing: $e');
      rethrow;
    }
  }

  Future<void> markSold(String itemId) async {
    try {
      await db.markItemSold(itemId);
      final index = _marketplaceItems.indexWhere((item) => item.id == itemId);
      if (index != -1) {
        _marketplaceItems[index] = _marketplaceItems[index].copyWith(isSold: true);
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error marking item as sold: $e');
      rethrow;
    }
  }

  List<MarketplaceItem> getItemsByCategory(String category) {
    if (category == 'All') return _marketplaceItems;
    return _marketplaceItems.where((e) => e.category == category).toList();
  }

  List<MarketplaceItem> searchMarketplace(String query) {
    if (query.isEmpty) return _marketplaceItems;
    return _marketplaceItems.where((item) {
      return item.title.toLowerCase().contains(query.toLowerCase()) ||
          item.description.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  bool isCourseRegistered(String courseId) {
    return _courses.any((c) => c.id == courseId);
  }

  int get totalCourses => _courses.length;
  
  int get activeListings {
    return _marketplaceItems.where((item) => !item.isSold).length;
  }

  Future<void> refresh() async {
    await loadAll();
  }
}
