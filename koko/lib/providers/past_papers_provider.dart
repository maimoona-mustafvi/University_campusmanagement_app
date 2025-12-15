import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/past_paper_model.dart';

class PastPapersProvider with ChangeNotifier {
  final String userId;
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  
  PastPapersProvider({required this.userId});
  
  List<PastPaper> papers = [];
  List<PastPaper> bookmarkedPapers = [];
  List<DownloadHistory> downloadHistory = [];
  bool isLoading = false;
  String? errorMessage;

  Future<void> loadPapers() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final snapshot = await _db.child('past_papers').get();
      
      if (snapshot.exists) {
        papers.clear();
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        
        for (var entry in data.entries) {
          final paperData = Map<String, dynamic>.from(entry.value);
          papers.add(PastPaper.fromMap(paperData, entry.key));
        }

        papers.sort((a, b) => b.uploadedDate.compareTo(a.uploadedDate));
      }

      // Load bookmarks and download history
      await loadBookmarks();
      await loadDownloadHistory();

      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      errorMessage = 'Error loading papers: $e';
      debugPrint('Error loading papers: $e');
      notifyListeners();
    }
  }

  Future<bool> addPaper(PastPaper paper) async {
    try {
      await _db.child('past_papers').child(paper.id).set(paper.toMap());
      papers.insert(0, paper);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error adding paper: $e');
      return false;
    }
  }

  Future<bool> updatePaper(PastPaper paper) async {
    try {
      await _db.child('past_papers').child(paper.id).update(paper.toMap());
      
      final index = papers.indexWhere((p) => p.id == paper.id);
      if (index != -1) {
        papers[index] = paper;
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint('Error updating paper: $e');
      return false;
    }
  }

  Future<bool> deletePaper(String paperId) async {
    try {
      await _db.child('past_papers').child(paperId).remove();
      papers.removeWhere((p) => p.id == paperId);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error deleting paper: $e');
      return false;
    }
  }

  // Download with tracking
  Future<bool> downloadPaper(PastPaper paper) async {
    try {
      // Increment download count
      final updatedPaper = paper.copyWith(downloads: paper.downloads + 1);
      await _db.child('past_papers').child(paper.id).update({
        'downloads': updatedPaper.downloads,
      });

      // Add to download history
      final history = DownloadHistory(
        paperId: paper.id,
        userId: userId,
        downloadedAt: DateTime.now(),
        paperTitle: paper.title,
        courseCode: paper.courseCode,
      );

      final historyRef = _db
          .child('users')
          .child(userId)
          .child('downloadHistory')
          .push();
      
      await historyRef.set(history.toMap());

      // Update local state
      final index = papers.indexWhere((p) => p.id == paper.id);
      if (index != -1) {
        papers[index] = updatedPaper;
      }
      downloadHistory.insert(0, history);
      
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error downloading paper: $e');
      return false;
    }
  }

  // Load download history
  Future<void> loadDownloadHistory() async {
    try {
      final snapshot = await _db
          .child('users')
          .child(userId)
          .child('downloadHistory')
          .get();

      if (snapshot.exists) {
        downloadHistory.clear();
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        
        for (var entry in data.entries) {
          final historyData = Map<String, dynamic>.from(entry.value);
          downloadHistory.add(DownloadHistory.fromMap(historyData));
        }
        
        // Sort by date
        downloadHistory.sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt));
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading download history: $e');
    }
  }

  // Bookmark/unbookmark paper
  Future<bool> toggleBookmark(String paperId) async {
    try {
      final paper = papers.firstWhere((p) => p.id == paperId);
      final isBookmarked = paper.bookmarkedBy.contains(userId);

      List<String> updatedBookmarks = List.from(paper.bookmarkedBy);
      if (isBookmarked) {
        updatedBookmarks.remove(userId);
      } else {
        updatedBookmarks.add(userId);
      }

      await _db.child('past_papers').child(paperId).update({
        'bookmarkedBy': updatedBookmarks,
      });

      final updatedPaper = paper.copyWith(bookmarkedBy: updatedBookmarks);
      final index = papers.indexWhere((p) => p.id == paperId);
      if (index != -1) {
        papers[index] = updatedPaper;
      }

      // Update bookmarked papers list
      if (isBookmarked) {
        bookmarkedPapers.removeWhere((p) => p.id == paperId);
      } else {
        bookmarkedPapers.add(updatedPaper);
      }

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error toggling bookmark: $e');
      return false;
    }
  }

  // Load bookmarked papers
  Future<void> loadBookmarks() async {
    try {
      bookmarkedPapers = papers
          .where((p) => p.bookmarkedBy.contains(userId))
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading bookmarks: $e');
    }
  }

  // Check if paper is bookmarked
  bool isBookmarked(String paperId) {
    try {
      final paper = papers.firstWhere((p) => p.id == paperId);
      return paper.bookmarkedBy.contains(userId);
    } catch (e) {
      return false;
    }
  }

  // Add rating/review to paper
  Future<bool> addReview(String paperId, double rating, String? comment) async {
    try {
      final paper = papers.firstWhere((p) => p.id == paperId);
      
      final review = PaperReview(
        userId: userId,
        userName: 'Current User', // Replace with actual user name
        rating: rating,
        comment: comment,
        createdAt: DateTime.now(),
      );

      // Remove existing review by this user if any
      final existingReviews = paper.reviews
          .where((r) => r.userId != userId)
          .toList();
      
      final updatedReviews = [...existingReviews, review];
      
      // Calculate new average
      final totalRating = updatedReviews.fold(0.0, (sum, r) => sum + r.rating);
      final averageRating = totalRating / updatedReviews.length;

      await _db.child('past_papers').child(paperId).update({
        'reviews': updatedReviews.map((r) => r.toMap()).toList(),
        'averageRating': averageRating,
        'totalRatings': updatedReviews.length,
      });

      final updatedPaper = paper.copyWith(
        reviews: updatedReviews,
        averageRating: averageRating,
        totalRatings: updatedReviews.length,
      );

      final index = papers.indexWhere((p) => p.id == paperId);
      if (index != -1) {
        papers[index] = updatedPaper;
      }

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error adding review: $e');
      return false;
    }
  }

  // Get user's rating for a paper
  double? getUserRating(String paperId) {
    try {
      final paper = papers.firstWhere((p) => p.id == paperId);
      final userReview = paper.reviews.firstWhere((r) => r.userId == userId);
      return userReview.rating;
    } catch (e) {
      return null;
    }
  }

  List<PastPaper> searchPapers(String query) {
    if (query.isEmpty) return papers;

    final lowerQuery = query.toLowerCase();
    return papers.where((paper) =>
        paper.title.toLowerCase().contains(lowerQuery) ||
        paper.courseCode.toLowerCase().contains(lowerQuery) ||
        paper.courseName.toLowerCase().contains(lowerQuery) ||
        paper.department.toLowerCase().contains(lowerQuery)).toList();
  }

  List<PastPaper> filterByDepartment(String department) {
    if (department == 'All') return papers;
    return papers.where((paper) => paper.department == department).toList();
  }

  List<PastPaper> filterByExamType(String examType) {
    if (examType == 'All') return papers;
    return papers.where((paper) => paper.examType == examType).toList();
  }

  List<PastPaper> filterByYear(String year) {
    if (year == 'All') return papers;
    return papers.where((paper) => paper.year == year).toList();
  }

  List<PastPaper> filterBySemester(String semester) {
    if (semester == 'All') return papers;
    return papers.where((paper) => paper.semester == semester).toList();
  }

  List<PastPaper> getPapersByCourse(String courseCode) {
    return papers
        .where((paper) => paper.courseCode.toLowerCase() == courseCode.toLowerCase())
        .toList();
  }

  List<PastPaper> getMostDownloaded({int limit = 10}) {
    final sorted = List<PastPaper>.from(papers);
    sorted.sort((a, b) => b.downloads.compareTo(a.downloads));
    return sorted.take(limit).toList();
  }

  // Get highest rated papers
  List<PastPaper> getHighestRated({int limit = 10}) {
    final sorted = List<PastPaper>.from(papers)
      ..sort((a, b) => b.averageRating.compareTo(a.averageRating));
    return sorted.where((p) => p.totalRatings > 0).take(limit).toList();
  }

  List<PastPaper> getRecentPapers({int days = 30}) {
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    return papers
        .where((paper) => paper.uploadedDate.isAfter(cutoffDate))
        .toList();
  }

  List<PastPaper> getPapersByTag(String tag) {
    return papers
        .where((paper) => paper.tags.contains(tag.toLowerCase()))
        .toList();
  }

  List<String> get uniqueCourseCodes {
    final codes = papers.map((p) => p.courseCode).toSet().toList();
    codes.sort();
    return codes;
  }

  List<String> get uniqueYears {
    final years = papers.map((p) => p.year).toSet().toList();
    years.sort((a, b) => b.compareTo(a));
    return years;
  }

  List<String> get uniqueDepartments {
    final departments = papers.map((p) => p.department).toSet().toList();
    departments.sort();
    return departments;
  }

  Map<String, int> get paperCountByDepartment {
    final counts = <String, int>{};
    for (var paper in papers) {
      counts[paper.department] = (counts[paper.department] ?? 0) + 1;
    }
    return counts;
  }

  Map<String, int> get paperCountByExamType {
    final counts = <String, int>{};
    for (var paper in papers) {
      counts[paper.examType] = (counts[paper.examType] ?? 0) + 1;
    }
    return counts;
  }

  Future<void> refresh() async {
    await loadPapers();
  }

  int get totalPapers => papers.length;
  int get totalDownloads => papers.fold(0, (sum, paper) => sum + paper.downloads);
  int get bookmarkedCount => bookmarkedPapers.length;
}