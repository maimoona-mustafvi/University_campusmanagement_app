class PastPaper {
  final String id;
  final String title;
  final String courseCode;
  final String courseName;
  final String semester;
  final String year;
  final String examType;
  final String? fileUrl;
  final String? pdfUrl;
  final DateTime uploadedDate;
  final String uploadedBy;
  final String uploadedById;
  final int downloads;
  final String department;
  final List<String> tags;
  
  // NEW: Rating fields
  final double averageRating;
  final int totalRatings;
  final List<PaperReview> reviews;
  
  // NEW: Bookmarked by users
  final List<String> bookmarkedBy;

  PastPaper({
    required this.id,
    required this.title,
    required this.courseCode,
    required this.courseName,
    required this.semester,
    required this.year,
    required this.examType,
    this.fileUrl,
    this.pdfUrl,
    required this.uploadedDate,
    required this.uploadedBy,
    required this.uploadedById,
    this.downloads = 0,
    required this.department,
    this.tags = const [],
    this.averageRating = 0.0,
    this.totalRatings = 0,
    this.reviews = const [],
    this.bookmarkedBy = const [],
  });

  factory PastPaper.fromMap(Map<String, dynamic> map, String documentId) {
    return PastPaper(
      id: documentId,
      title: map['title'] as String? ?? '',
      courseCode: map['courseCode'] as String? ?? '',
      courseName: map['courseName'] as String? ?? '',
      semester: map['semester'] as String? ?? '',
      year: map['year'] as String? ?? '',
      examType: map['examType'] as String? ?? 'final',
      fileUrl: map['fileUrl'] as String?,
      pdfUrl: map['pdfUrl'] as String?,
      uploadedDate: map['uploadedDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['uploadedDate'] as int)
          : DateTime.now(),
      uploadedBy: map['uploadedBy'] as String? ?? 'Anonymous',
      uploadedById: map['uploadedById'] as String? ?? '',
      downloads: map['downloads'] as int? ?? 0,
      department: map['department'] as String? ?? '',
      tags: List<String>.from(map['tags'] ?? []),
      averageRating: (map['averageRating'] as num?)?.toDouble() ?? 0.0,
      totalRatings: map['totalRatings'] as int? ?? 0,
      reviews: (map['reviews'] as List?)
              ?.map((r) => PaperReview.fromMap(r))
              .toList() ??
          [],
      bookmarkedBy: List<String>.from(map['bookmarkedBy'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'courseCode': courseCode,
      'courseName': courseName,
      'semester': semester,
      'year': year,
      'examType': examType,
      if (fileUrl != null) 'fileUrl': fileUrl,
      if (pdfUrl != null) 'pdfUrl': pdfUrl,
      'uploadedDate': uploadedDate.millisecondsSinceEpoch,
      'uploadedBy': uploadedBy,
      'uploadedById': uploadedById,
      'downloads': downloads,
      'department': department,
      'tags': tags,
      'averageRating': averageRating,
      'totalRatings': totalRatings,
      'reviews': reviews.map((r) => r.toMap()).toList(),
      'bookmarkedBy': bookmarkedBy,
    };
  }

  PastPaper copyWith({
    String? id,
    String? title,
    String? courseCode,
    String? courseName,
    String? semester,
    String? year,
    String? examType,
    String? fileUrl,
    String? pdfUrl,
    DateTime? uploadedDate,
    String? uploadedBy,
    String? uploadedById,
    int? downloads,
    String? department,
    List<String>? tags,
    double? averageRating,
    int? totalRatings,
    List<PaperReview>? reviews,
    List<String>? bookmarkedBy,
  }) {
    return PastPaper(
      id: id ?? this.id,
      title: title ?? this.title,
      courseCode: courseCode ?? this.courseCode,
      courseName: courseName ?? this.courseName,
      semester: semester ?? this.semester,
      year: year ?? this.year,
      examType: examType ?? this.examType,
      fileUrl: fileUrl ?? this.fileUrl,
      pdfUrl: pdfUrl ?? this.pdfUrl,
      uploadedDate: uploadedDate ?? this.uploadedDate,
      uploadedBy: uploadedBy ?? this.uploadedBy,
      uploadedById: uploadedById ?? this.uploadedById,
      downloads: downloads ?? this.downloads,
      department: department ?? this.department,
      tags: tags ?? this.tags,
      averageRating: averageRating ?? this.averageRating,
      totalRatings: totalRatings ?? this.totalRatings,
      reviews: reviews ?? this.reviews,
      bookmarkedBy: bookmarkedBy ?? this.bookmarkedBy,
    );
  }

  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(uploadedDate);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes} minutes ago';
      }
      return '${difference.inHours} hours ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 30) {
      return '${difference.inDays} days ago';
    } else {
      return '${uploadedDate.day}/${uploadedDate.month}/${uploadedDate.year}';
    }
  }

  String get displayName => '$courseCode - $examType ($year)';

  static List<String> get semesters => [
        'Fall 2024',
        'Spring 2024',
        'Fall 2023',
        'Spring 2023',
        'Fall 2022',
        'Spring 2022',
      ];

  static List<String> get examTypes => [
        'midterm',
        'final',
        'quiz',
        'assignment',
      ];

  static List<String> get departments => [
        'Computer Science',
        'Electrical Engineering',
        'Mechanical Engineering',
        'Business Administration',
        'Mathematics',
        'Physics',
        'Chemistry',
        'Other',
      ];
}

// NEW: Review model for ratings
class PaperReview {
  final String userId;
  final String userName;
  final double rating;
  final String? comment;
  final DateTime createdAt;

  PaperReview({
    required this.userId,
    required this.userName,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  factory PaperReview.fromMap(Map<String, dynamic> map) {
    return PaperReview(
      userId: map['userId'] as String,
      userName: map['userName'] as String,
      rating: (map['rating'] as num).toDouble(),
      comment: map['comment'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'rating': rating,
      if (comment != null) 'comment': comment,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }
}

// NEW: Download history model
class DownloadHistory {
  final String paperId;
  final String userId;
  final DateTime downloadedAt;
  final String paperTitle;
  final String courseCode;

  DownloadHistory({
    required this.paperId,
    required this.userId,
    required this.downloadedAt,
    required this.paperTitle,
    required this.courseCode,
  });

  factory DownloadHistory.fromMap(Map<String, dynamic> map) {
    return DownloadHistory(
      paperId: map['paperId'] as String,
      userId: map['userId'] as String,
      downloadedAt:
          DateTime.fromMillisecondsSinceEpoch(map['downloadedAt'] as int),
      paperTitle: map['paperTitle'] as String,
      courseCode: map['courseCode'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'paperId': paperId,
      'userId': userId,
      'downloadedAt': downloadedAt.millisecondsSinceEpoch,
      'paperTitle': paperTitle,
      'courseCode': courseCode,
    };
  }
}