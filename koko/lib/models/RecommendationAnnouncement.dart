// lib/models/RecommendationAnnouncement.dart

// NO IMPORTS NEEDED - Using only Realtime Database

class Announcement {
  final String id;
  final String title;
  final String content;
  final String category;
  final String author;
  final String authorId;
  final DateTime createdAt;
  final List<String> tags;
  final String? department;
  final bool isPinned;
  final int priority;

  Announcement({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.author,
    required this.authorId,
    required this.createdAt,
    this.tags = const [],
    this.department,
    this.isPinned = false,
    this.priority = 0,
  });

  // From Realtime Database (general use)
  factory Announcement.fromMap(String id, Map<String, dynamic> data) {
    return Announcement(
      id: id,
      title: data['title'] ?? '',
      content: data['content'] ?? data['description'] ?? '',
      category: data['category'] ?? 'General',
      author: data['author'] ?? 'Campus',
      authorId: data['authorId'] ?? 'system',
      createdAt: data['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(data['createdAt'])
          : DateTime.now(),
      tags: List<String>.from(data['tags'] ?? []),
      department: data['department'],
      isPinned: data['isPinned'] ?? false,
      priority: data['priority'] ?? 0,
    );
  }

  // For Recommendation Provider (same as fromMap)
  factory Announcement.fromRecommendation(String id, Map<String, dynamic> data) {
    final timestamp = data['createdAt'];
    DateTime createdDate;
    
    if (timestamp is int) {
      createdDate = DateTime.fromMillisecondsSinceEpoch(timestamp);
    } else {
      createdDate = DateTime.now();
    }

    return Announcement(
      id: id,
      title: data['title'] ?? '',
      content: data['content'] ?? data['description'] ?? '',
      category: data['category'] ?? 'General',
      author: data['author'] ?? 'Campus',
      authorId: data['authorId'] ?? 'system',
      createdAt: createdDate,
      tags: List<String>.from(data['tags'] ?? []),
      department: data['department'],
      isPinned: data['isPinned'] ?? false,
      priority: data['priority'] ?? 0,
    );
  }

  // To Realtime Database
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'category': category,
      'author': author,
      'authorId': authorId,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'tags': tags,
      'department': department,
      'isPinned': isPinned,
      'priority': priority,
    };
  }
}