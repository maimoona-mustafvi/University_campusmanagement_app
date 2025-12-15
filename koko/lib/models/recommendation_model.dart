class Event {
  final String id;
  final String title;
  final String description;
  final String department;
  final DateTime date;
  final List<String> tags;
  final int popularity;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.department,
    required this.date,
    required this.tags,
    required this.popularity,
  });

  factory Event.fromMap(Map<String, dynamic> map, String id) => Event(
        id: id,
        title: map['title'] ?? '',
        description: map['description'] ?? '',
        department: map['department'] ?? '',
        date: DateTime.fromMillisecondsSinceEpoch(map['date'] ?? 0),
        tags: List<String>.from(map['tags'] ?? []),
        popularity: map['popularity'] ?? 0,
      );

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'department': department,
        'date': date.millisecondsSinceEpoch,
        'tags': tags,
        'popularity': popularity,
      };
}

class StudentProfile {
  final String id;
  final String name;
  final String department;
  final List<String> interests;
  final List<String> attendedEvents;

  StudentProfile({
    required this.id,
    required this.name,
    required this.department,
    required this.interests,
    required this.attendedEvents,
  });

  factory StudentProfile.fromMap(Map<String, dynamic> map) => StudentProfile(
        id: map['id'] ?? '',
        name: map['name'] ?? '',
        department: map['department'] ?? '',
        interests: List<String>.from(map['interests'] ?? []),
        attendedEvents: List<String>.from(map['attendedEvents'] ?? []),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'department': department,
        'interests': interests,
        'attendedEvents': attendedEvents,
      };
}

class Announcement {
  final String id;
  final String title;
  final String content;
  final String? department;
  final List<String>? tags;

  Announcement({
    required this.id,
    required this.title,
    required this.content,
    this.department,
    this.tags,
  });

  factory Announcement.fromMap(Map<String, dynamic> map, String id) => Announcement(
        id: id,
        title: map['title'] ?? '',
        content: map['content'] ?? '',
        department: map['department'],
        tags: map['tags'] != null ? List<String>.from(map['tags']) : [],
      );

  Map<String, dynamic> toMap() => {
        'title': title,
        'content': content,
        'department': department,
        'tags': tags,
      };
}
