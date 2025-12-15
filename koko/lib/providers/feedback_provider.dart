// lib/providers/feedback_provider.dart

import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/feedback_model.dart';
import '../models/poll_model.dart';

class FeedbackProvider with ChangeNotifier {
  final String userId;
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  
  FeedbackProvider({required this.userId});

  List<CampusFeedback> feedbacks = [];
  List<Poll> polls = [];
  bool isLoading = false;

  // Load all feedbacks for the user
  Future<void> loadFeedbacks() async {
    isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _db
          .child('users')
          .child(userId)
          .child('feedbacks')
          .get();

      if (snapshot.exists) {
        feedbacks.clear();
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        
        for (var entry in data.entries) {
          final feedbackData = Map<String, dynamic>.from(entry.value);
          feedbacks.add(CampusFeedback(
            id: entry.key,
            category: feedbackData['category'] ?? '',
            message: feedbackData['message'] ?? '',
            date: feedbackData['date'] != null
                ? DateTime.fromMillisecondsSinceEpoch(feedbackData['date'])
                : DateTime.now(),
            status: feedbackData['status'] ?? 'Pending',
          ));
        }
      }
    } catch (e) {
      debugPrint('Error loading feedbacks: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Load all polls
  Future<void> loadPolls() async {
    try {
      final snapshot = await _db.child('polls').get();

      if (snapshot.exists) {
        polls.clear();
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        
        for (var entry in data.entries) {
          final pollData = Map<String, dynamic>.from(entry.value);
          
          final options = List<String>.from(pollData['options'] ?? []);
          final votesData = pollData['votes'] ?? {};
          final votesMap = <String, int>{};
          
          if (votesData is Map) {
            votesData.forEach((k, v) {
              votesMap[k.toString()] = (v as int? ?? 0);
            });
          }

          polls.add(Poll(
            id: entry.key,
            question: pollData['question'] ?? '',
            options: options,
            votes: votesMap,
          ));
        }
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading polls: $e');
    }
  }

  // Submit a new feedback
  Future<void> submitFeedback(CampusFeedback feedback) async {
    try {
      final ref = _db
          .child('users')
          .child(userId)
          .child('feedbacks')
          .push();

      await ref.set({
        'category': feedback.category,
        'message': feedback.message,
        'date': feedback.date.millisecondsSinceEpoch,
        'status': feedback.status,
      });

      feedbacks.add(CampusFeedback(
        id: ref.key!,
        category: feedback.category,
        message: feedback.message,
        date: feedback.date,
        status: feedback.status,
      ));

      notifyListeners();
    } catch (e) {
      debugPrint('Error submitting feedback: $e');
    }
  }

  // Vote for a poll option
  Future<void> vote(String pollId, String option) async {
    try {
      final pollRef = _db.child('polls').child(pollId);

      // Get current votes
      final snapshot = await pollRef.child('votes').child(option).get();
      int currentVotes = 0;
      
      if (snapshot.exists) {
        currentVotes = snapshot.value as int? ?? 0;
      }

      // Increment vote
      await pollRef.child('votes').child(option).set(currentVotes + 1);

      // Update local copy
      final index = polls.indexWhere((p) => p.id == pollId);
      if (index != -1) {
        polls[index].votes[option] = currentVotes + 1;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error voting: $e');
    }
  }

  // Create a new poll
  Future<bool> createPoll({
    required String question,
    required List<String> options,
  }) async {
    try {
      final ref = _db.child('polls').push();
      
      final votesMap = <String, int>{};
      for (var option in options) {
        votesMap[option] = 0;
      }

      await ref.set({
        'question': question,
        'options': options,
        'votes': votesMap,
        'createdAt': ServerValue.timestamp,
        'createdBy': userId,
      });

      polls.add(Poll(
        id: ref.key!,
        question: question,
        options: options,
        votes: votesMap,
      ));

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error creating poll: $e');
      return false;
    }
  }
}