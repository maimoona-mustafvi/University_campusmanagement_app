// lib/providers/course_provider.dart

import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/course_models.dart';

class CourseProvider extends ChangeNotifier {
  final String userId;
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  CourseProvider({required this.userId}) {
    loadCourses();
  }

  final List<Course> _courses = [];
  List<Course> get courses => _courses;

  Future<void> loadCourses() async {
    try {
      final snapshot = await _db
          .child('users')
          .child(userId)
          .child('courses')
          .get();

      if (snapshot.exists) {
        _courses.clear();
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        
        for (var entry in data.entries) {
          final courseData = Map<String, dynamic>.from(entry.value);
          _courses.add(Course.fromMap(courseData));
        }
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading courses: $e');
    }
  }

  Future<void> addCourse(Course course) async {
    if (_checkClash(course)) throw Exception("Course clashes with schedule");

    try {
      await _db
          .child('users')
          .child(userId)
          .child('courses')
          .child(course.id)
          .set(course.toMap());

      _courses.add(course);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding course: $e');
      rethrow;
    }
  }

  // Mark attendance for a course
  Future<void> markAttendance(String courseId) async {
    try {
      final courseIndex = _courses.indexWhere((c) => c.id == courseId);
      if (courseIndex == -1) return;

      // Get current attendance count
      final snapshot = await _db
          .child('users')
          .child(userId)
          .child('courses')
          .child(courseId)
          .child('attendedClasses')
          .get();

      int currentAttendance = 0;
      if (snapshot.exists) {
        currentAttendance = snapshot.value as int? ?? 0;
      }

      // Update attendance in database
      await _db
          .child('users')
          .child(userId)
          .child('courses')
          .child(courseId)
          .update({
        'attendedClasses': currentAttendance + 1,
        'lastAttendance': DateTime.now().toIso8601String(),
      });

      notifyListeners();
    } catch (e) {
      debugPrint('Error marking attendance: $e');
      rethrow;
    }
  }

  // Delete a course
  Future<void> deleteCourse(String courseId) async {
    try {
      await _db
          .child('users')
          .child(userId)
          .child('courses')
          .child(courseId)
          .remove();

      _courses.removeWhere((c) => c.id == courseId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting course: $e');
      rethrow;
    }
  }

  bool _checkClash(Course newCourse) {
    for (var course in _courses) {
      for (var day in course.days) {
        if (newCourse.days.contains(day)) {
          if (_timeOverlap(
              course.startTime, course.endTime, newCourse.startTime, newCourse.endTime)) {
            return true;
          }
        }
      }
    }
    return false;
  }

  bool _timeOverlap(String start1, String end1, String start2, String end2) {
    final s1 = TimeOfDay(
        hour: int.parse(start1.split(':')[0]),
        minute: int.parse(start1.split(':')[1]));
    final e1 = TimeOfDay(
        hour: int.parse(end1.split(':')[0]),
        minute: int.parse(end1.split(':')[1]));
    final s2 = TimeOfDay(
        hour: int.parse(start2.split(':')[0]),
        minute: int.parse(start2.split(':')[1]));
    final e2 = TimeOfDay(
        hour: int.parse(end2.split(':')[0]),
        minute: int.parse(end2.split(':')[1]));

    return !(e1.hour < s2.hour ||
        s1.hour > e2.hour ||
        (e1.hour == s2.hour && e1.minute <= s2.minute) ||
        (s1.hour == e2.hour && s1.minute >= e2.minute));
  }

  // Get courses for a specific day
  List<Course> getCoursesForDay(String day) {
    return _courses.where((course) => course.days.contains(day)).toList();
  }

  // Get total credit hours
  int get totalCreditHours {
    return _courses.fold(0, (sum, course) => sum + course.creditHours);
  }

  // Search courses
  List<Course> searchCourses(String query) {
    if (query.isEmpty) return _courses;
    
    final lowerQuery = query.toLowerCase();
    return _courses.where((course) {
      return course.title.toLowerCase().contains(lowerQuery) ||
          course.code.toLowerCase().contains(lowerQuery);
    }).toList();
  }
}