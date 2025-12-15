// lib/providers/lost_found_provider.dart

import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/lost_found_model.dart';

class LostFoundProvider with ChangeNotifier {
  final String userId;
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  
  LostFoundProvider({required this.userId});
  
  List<LostFoundItem> lostItems = [];
  List<LostFoundItem> foundItems = [];
  List<ContactRequest> contactRequests = [];
  bool isLoading = false;

  Future<void> loadLostFound() async {
    isLoading = true;
    notifyListeners();

    try {
      // Load lost items
      final lostSnap = await _db.child('lost_found').orderByChild('type').equalTo('lost').get();
      if (lostSnap.exists) {
        lostItems.clear();
        final data = Map<String, dynamic>.from(lostSnap.value as Map);
        for (var entry in data.entries) {
          final itemData = Map<String, dynamic>.from(entry.value);
          lostItems.add(LostFoundItem.fromMap(itemData, entry.key));
        }
      }

      // Load found items
      final foundSnap = await _db.child('lost_found').orderByChild('type').equalTo('found').get();
      if (foundSnap.exists) {
        foundItems.clear();
        final data = Map<String, dynamic>.from(foundSnap.value as Map);
        for (var entry in data.entries) {
          final itemData = Map<String, dynamic>.from(entry.value);
          foundItems.add(LostFoundItem.fromMap(itemData, entry.key));
        }
      }

      // Load contact requests for current user
      await loadContactRequests();
    } catch (e) {
      debugPrint('Error loading lost & found items: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addLostItem(LostFoundItem item) async {
    try {
      await _db.child('lost_found').child(item.id).set(item.toMap());
      lostItems.add(item);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding lost item: $e');
      rethrow;
    }
  }

  Future<void> addFoundItem(LostFoundItem item) async {
    try {
      await _db.child('lost_found').child(item.id).set(item.toMap());
      foundItems.add(item);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding found item: $e');
      rethrow;
    }
  }

  Future<void> updateItemStatus(
    String itemId,
    String newStatus,
    bool isLost,
  ) async {
    try {
      await _db.child('lost_found').child(itemId).update({
        'status': newStatus,
      });

      if (isLost) {
        final index = lostItems.indexWhere((item) => item.id == itemId);
        if (index != -1) {
          lostItems[index] = lostItems[index].copyWith(status: newStatus);
        }
      } else {
        final index = foundItems.indexWhere((item) => item.id == itemId);
        if (index != -1) {
          foundItems[index] = foundItems[index].copyWith(status: newStatus);
        }
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error updating item status: $e');
      rethrow;
    }
  }

  Future<void> deleteItem(String itemId, bool isLost) async {
    try {
      await _db.child('lost_found').child(itemId).remove();

      if (isLost) {
        lostItems.removeWhere((item) => item.id == itemId);
      } else {
        foundItems.removeWhere((item) => item.id == itemId);
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting item: $e');
      rethrow;
    }
  }

  // Contact item owner
  Future<bool> contactOwner({
    required LostFoundItem item,
    required String message,
    required bool isLost,
  }) async {
    try {
      // Create contact request
      final request = ContactRequest(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        itemId: item.id,
        itemTitle: item.title,
        requesterId: userId,
        requesterName: 'Current User',
        ownerId: item.reportedById,
        ownerName: item.reportedBy,
        message: message,
        timestamp: DateTime.now(),
      );

      // Save to database
      await _db
          .child('contactRequests')
          .child(request.id)
          .set(request.toMap());

      // Update item's contacted list
      final updatedContactedBy = List<String>.from(item.contactedBy);
      if (!updatedContactedBy.contains(userId)) {
        updatedContactedBy.add(userId);
      }

      await _db.child('lost_found').child(item.id).update({
        'contactedBy': updatedContactedBy,
        'contactCount': item.contactCount + 1,
      });

      // Update local state
      final updatedItem = item.copyWith(
        contactedBy: updatedContactedBy,
        contactCount: item.contactCount + 1,
      );

      if (isLost) {
        final index = lostItems.indexWhere((i) => i.id == item.id);
        if (index != -1) lostItems[index] = updatedItem;
      } else {
        final index = foundItems.indexWhere((i) => i.id == item.id);
        if (index != -1) foundItems[index] = updatedItem;
      }

      contactRequests.add(request);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error contacting owner: $e');
      return false;
    }
  }

  // Load contact requests
  Future<void> loadContactRequests() async {
    try {
      final snapshot = await _db
          .child('contactRequests')
          .orderByChild('ownerId')
          .equalTo(userId)
          .get();

      if (snapshot.exists) {
        contactRequests.clear();
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        
        for (var entry in data.entries) {
          final requestData = Map<String, dynamic>.from(entry.value);
          contactRequests.add(ContactRequest.fromMap(requestData));
        }

        // Sort by newest first
        contactRequests.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading contact requests: $e');
    }
  }

  // Mark contact request as read
  Future<void> markRequestAsRead(String requestId) async {
    try {
      await _db
          .child('contactRequests')
          .child(requestId)
          .update({'isRead': true});

      final index = contactRequests.indexWhere((r) => r.id == requestId);
      if (index != -1) {
        contactRequests[index] = ContactRequest(
          id: contactRequests[index].id,
          itemId: contactRequests[index].itemId,
          itemTitle: contactRequests[index].itemTitle,
          requesterId: contactRequests[index].requesterId,
          requesterName: contactRequests[index].requesterName,
          ownerId: contactRequests[index].ownerId,
          ownerName: contactRequests[index].ownerName,
          message: contactRequests[index].message,
          timestamp: contactRequests[index].timestamp,
          isRead: true,
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error marking request as read: $e');
    }
  }

  // Check if user has already contacted this item
  bool hasContactedItem(String itemId) {
    return contactRequests.any((r) => 
      r.itemId == itemId && r.requesterId == userId
    );
  }

  // Get unread contact requests count
  int get unreadContactsCount {
    return contactRequests.where((r) => !r.isRead).length;
  }

  List<Map<String, dynamic>> findMatches({double threshold = 0.5}) {
    List<Map<String, dynamic>> matches = [];

    for (var lost in lostItems) {
      if (lost.status != 'active') continue;

      for (var found in foundItems) {
        if (found.status != 'active') continue;

        double score = _calculateConfidence(lost, found);
        if (score >= threshold) {
          matches.add({
            'lost': lost,
            'found': found,
            'confidence': (score * 100).toInt(),
          });
        }
      }
    }

    matches.sort((a, b) => 
      (b['confidence'] as int).compareTo(a['confidence'] as int)
    );

    return matches;
  }

  double _calculateConfidence(LostFoundItem lost, LostFoundItem found) {
    double score = 0.0;

    if (lost.category == found.category) {
      score += 0.6;
    }

    double textScore = _textSimilarity(lost.description, found.description);
    score += textScore * 0.3;

    if (lost.location.toLowerCase() == found.location.toLowerCase()) {
      score += 0.1;
    }

    return score;
  }

  double _textSimilarity(String a, String b) {
    if (a.isEmpty || b.isEmpty) return 0.0;

    final wordsA = a.toLowerCase().split(RegExp(r'\s+'));
    final wordsB = b.toLowerCase().split(RegExp(r'\s+'));

    final stopWords = {'a', 'an', 'the', 'is', 'was', 'are', 'were', 'in', 'on', 'at'};
    final filteredA = wordsA.where((w) => !stopWords.contains(w)).toList();
    final filteredB = wordsB.where((w) => !stopWords.contains(w)).toList();

    if (filteredA.isEmpty || filteredB.isEmpty) return 0.0;

    final common = filteredA.where((w) => filteredB.contains(w)).length;
    final total = filteredA.length > filteredB.length 
        ? filteredA.length 
        : filteredB.length;

    return total == 0 ? 0.0 : common / total;
  }

  List<LostFoundItem> searchLostItems(String query) {
    if (query.isEmpty) return lostItems;

    final lowerQuery = query.toLowerCase();
    return lostItems.where((item) {
      return item.title.toLowerCase().contains(lowerQuery) ||
          item.description.toLowerCase().contains(lowerQuery) ||
          item.category.toLowerCase().contains(lowerQuery) ||
          item.location.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  List<LostFoundItem> searchFoundItems(String query) {
    if (query.isEmpty) return foundItems;

    final lowerQuery = query.toLowerCase();
    return foundItems.where((item) {
      return item.title.toLowerCase().contains(lowerQuery) ||
          item.description.toLowerCase().contains(lowerQuery) ||
          item.category.toLowerCase().contains(lowerQuery) ||
          item.location.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  List<LostFoundItem> filterByCategory(List<LostFoundItem> items, String category) {
    if (category.isEmpty || category == 'All') return items;
    return items.where((item) => item.category == category).toList();
  }
}