// lib/services/database_service.dart

import 'package:firebase_database/firebase_database.dart';
import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';

class DatabaseService {
  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  // ============ IMAGE HELPER (Base64) ============
  
  Future<String> _imageToBase64(File imageFile) async {
    try {
      Uint8List imageBytes = await imageFile.readAsBytes();
      String base64String = base64Encode(imageBytes);
      return base64String;
    } catch (e) {
      print('Error converting image to base64: $e');
      return '';
    }
  }

  // ============ ANNOUNCEMENTS ============
  
  Future<String> createAnnouncement({
    required String title,
    required String content,
    required String category,
    required String authorId,
    String? department,
    File? image,
  }) async {
    String? imageBase64;
    
    if (image != null) {
      imageBase64 = await _imageToBase64(image);
    }

    DatabaseReference ref = _database.child('announcements').push();
    
    await ref.set({
      'title': title,
      'content': content,
      'category': category,
      'authorId': authorId,
      'department': department ?? '',
      'imageBase64': imageBase64 ?? '',
      'timestamp': ServerValue.timestamp,
      'views': 0,
    });

    return ref.key!;
  }

  Stream<DatabaseEvent> getAnnouncementsStream() {
    return _database
        .child('announcements')
        .orderByChild('timestamp')
        .limitToLast(50)
        .onValue;
  }

  Future<void> updateAnnouncement(String id, Map<String, dynamic> updates) async {
    await _database.child('announcements').child(id).update(updates);
  }

  Future<void> deleteAnnouncement(String id) async {
    await _database.child('announcements').child(id).remove();
  }

  // ============ LOST & FOUND ============

  Future<String> createLostFoundItem({
    required String title,
    required String description,
    required String category,
    required String type, // 'lost' or 'found'
    required String location,
    required String reporterId,
    File? image,
  }) async {
    String? imageBase64;
    
    if (image != null) {
      imageBase64 = await _imageToBase64(image);
    }

    DatabaseReference ref = _database.child('lost_found').push();
    
    await ref.set({
      'title': title,
      'description': description,
      'category': category,
      'type': type,
      'location': location,
      'reporterId': reporterId,
      'imageBase64': imageBase64 ?? '',
      'status': 'active',
      'timestamp': ServerValue.timestamp,
    });

    return ref.key!;
  }

  Stream<DatabaseEvent> getLostFoundStream({String? type}) {
    Query query = _database.child('lost_found').orderByChild('timestamp');
    
    if (type != null) {
      query = _database.child('lost_found').orderByChild('type').equalTo(type);
    }
    
    return query.onValue;
  }

  Future<void> updateLostFoundStatus(String id, String status) async {
    await _database.child('lost_found').child(id).update({'status': status});
  }

  // ============ MARKETPLACE ============

  Future<String> createMarketplaceListing({
    required String title,
    required String description,
    required String category,
    required double price,
    required String sellerId,
    List<File>? images,
  }) async {
    List<String> imageBase64List = [];
    
    if (images != null) {
      for (File image in images) {
        String base64 = await _imageToBase64(image);
        imageBase64List.add(base64);
      }
    }

    DatabaseReference ref = _database.child('marketplace').push();
    
    await ref.set({
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'sellerId': sellerId,
      'imagesBase64': imageBase64List,
      'status': 'available',
      'timestamp': ServerValue.timestamp,
      'views': 0,
    });

    return ref.key!;
  }

  Stream<DatabaseEvent> getMarketplaceStream({String? category}) {
    Query query = _database.child('marketplace').orderByChild('timestamp');
    
    if (category != null) {
      query = _database.child('marketplace').orderByChild('category').equalTo(category);
    }
    
    return query.onValue;
  }

  // ============ FEEDBACK ============

  Future<String> createFeedback({
    required String content,
    required String department,
    required String category,
    String? userId,
    bool isAnonymous = false,
    File? image,
  }) async {
    String? imageBase64;
    
    if (image != null) {
      imageBase64 = await _imageToBase64(image);
    }

    DatabaseReference ref = _database.child('feedback').push();
    
    await ref.set({
      'content': content,
      'department': department,
      'category': category,
      'userId': isAnonymous ? '' : userId,
      'isAnonymous': isAnonymous,
      'imageBase64': imageBase64 ?? '',
      'upvotes': 0,
      'status': 'pending',
      'timestamp': ServerValue.timestamp,
    });

    return ref.key!;
  }

  Stream<DatabaseEvent> getFeedbackStream() {
    return _database
        .child('feedback')
        .orderByChild('timestamp')
        .onValue;
  }

  Future<void> upvoteFeedback(String feedbackId) async {
    DatabaseReference ref = _database.child('feedback').child(feedbackId);
    await ref.child('upvotes').runTransaction((currentValue) {
      return Transaction.success((currentValue as int? ?? 0) + 1);
    });
  }

  // ============ POLLS ============

  Future<String> createPoll({
    required String question,
    required List<String> options,
    required String creatorId,
    DateTime? expiresAt,
  }) async {
    DatabaseReference ref = _database.child('polls').push();
    
    await ref.set({
      'question': question,
      'options': options,
      'votes': {},
      'creatorId': creatorId,
      'expiresAt': expiresAt?.millisecondsSinceEpoch ?? 0,
      'timestamp': ServerValue.timestamp,
    });

    return ref.key!;
  }

  Stream<DatabaseEvent> getPollsStream() {
    return _database
        .child('polls')
        .orderByChild('timestamp')
        .onValue;
  }

  Future<void> votePoll(String pollId, String userId, int optionIndex) async {
    await _database
        .child('polls')
        .child(pollId)
        .child('votes')
        .child(userId)
        .set(optionIndex);
  }

  // ============ PAST PAPERS ============

  Future<String> createPastPaper({
    required String courseCode,
    required String courseName,
    required String semester,
    required int year,
    required String fileUrl, // Google Drive link
    required String uploaderId,
  }) async {
    DatabaseReference ref = _database.child('past_papers').push();
    
    await ref.set({
      'courseCode': courseCode,
      'courseName': courseName,
      'semester': semester,
      'year': year,
      'fileUrl': fileUrl,
      'uploaderId': uploaderId,
      'downloads': 0,
      'timestamp': ServerValue.timestamp,
    });

    return ref.key!;
  }

  Stream<DatabaseEvent> getPastPapersStream({String? courseCode}) {
    Query query = _database.child('past_papers').orderByChild('year');
    
    if (courseCode != null) {
      query = _database.child('past_papers').orderByChild('courseCode').equalTo(courseCode);
    }
    
    return query.onValue;
  }

  // ============ COURSES ============

  Future<String> createCourse({
    required String code,
    required String name,
    required String instructor,
    required Map<String, List<String>> schedule,
    required String room,
    required int creditHours,
  }) async {
    DatabaseReference ref = _database.child('courses').push();
    
    await ref.set({
      'code': code,
      'name': name,
      'instructor': instructor,
      'schedule': schedule,
      'room': room,
      'creditHours': creditHours,
    });

    return ref.key!;
  }

  Stream<DatabaseEvent> getCoursesStream() {
    return _database.child('courses').onValue;
  }

  // ============ USER PROFILE ============

  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      DataSnapshot snapshot = await _database.child('users').child(userId).get();
      if (snapshot.exists) {
        return Map<String, dynamic>.from(snapshot.value as Map);
      }
      return null;
    } catch (e) {
      print('Error getting user profile: $e');
      return null;
    }
  }

  Future<void> saveUserProfile(String userId, Map<String, dynamic> data) async {
    try {
      await _database.child('users').child(userId).update(data);
    } catch (e) {
      print('Error saving user profile: $e');
      rethrow;
    }
  }

  // ============ HELPER METHODS ============

  Future<Map<String, dynamic>?> getItemById(String path, String id) async {
    DataSnapshot snapshot = await _database.child(path).child(id).get();
    if (snapshot.exists) {
      return Map<String, dynamic>.from(snapshot.value as Map);
    }
    return null;
  }
  // ============ CAMPUS PROVIDER METHODS ============

  Future<List<dynamic>> getUserCourses(String userId) async {
    try {
      final snapshot = await _database
          .child('users')
          .child(userId)
          .child('courses')
          .get();
      
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        return data.entries.map((e) => {
          'id': e.key,
          ...Map<String, dynamic>.from(e.value as Map),
        }).toList();
      }
      return [];
    } catch (e) {
      print('Error getting user courses: $e');
      return [];
    }
  }

  Future<List<dynamic>> getMarketplaceItems() async {
    try {
      final snapshot = await _database.child('marketplace').get();
      
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        return data.entries.map((e) => {
          'id': e.key,
          ...Map<String, dynamic>.from(e.value as Map),
        }).toList();
      }
      return [];
    } catch (e) {
      print('Error getting marketplace items: $e');
      return [];
    }
  }

  Future<void> registerCourse(String userId, dynamic course) async {
    try {
      final courseMap = course is Map ? course : {'data': course.toString()};
      await _database
          .child('users')
          .child(userId)
          .child('courses')
          .push()
          .set(courseMap);
    } catch (e) {
      print('Error registering course: $e');
      rethrow;
    }
  }

  Future<void> markItemSold(String itemId) async {
    try {
      await _database.child('marketplace').child(itemId).update({
        'isSold': true,
        'soldAt': ServerValue.timestamp,
      });
    } catch (e) {
      print('Error marking item as sold: $e');
      rethrow;
    }
  }
}