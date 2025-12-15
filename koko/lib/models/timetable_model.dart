class TimetableEvent {
  final String id;
  final DateTime start;
  final DateTime end;
  final String type; // Lecture, Lab, Exam
  final String notes;

  TimetableEvent({
    required this.id,
    required this.start,
    required this.end,
    required this.type,
    this.notes = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
        'type': type,
        'notes': notes,
      };

  factory TimetableEvent.fromMap(Map<dynamic, dynamic> m) => TimetableEvent(
        id: m['id'] ?? '',
        start: DateTime.parse(m['start']),
        end: DateTime.parse(m['end']),
        type: m['type'] ?? '',
        notes: m['notes'] ?? '',
      );
}

class Course {
  final String id;
  final String title;
  final String code;
  final String room;
  final int creditHours;
  final List<String> days; // e.g., ['Mon', 'Wed']
  final String startTime; // '09:00'
  final String endTime;   // '10:30'
  bool attendanceMarked;
  final List<TimetableEvent> events;

  Course({
    required this.id,
    required this.title,
    required this.code,
    required this.room,
    required this.creditHours,
    this.days = const [],
    this.startTime = '',
    this.endTime = '',
    this.attendanceMarked = false,
    this.events = const [],
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'code': code,
        'room': room,
        'creditHours': creditHours,
        'days': days,
        'startTime': startTime,
        'endTime': endTime,
        'attendanceMarked': attendanceMarked,
        'events': events.map((e) => e.toMap()).toList(),
      };

  factory Course.fromMap(Map<dynamic, dynamic> m) => Course(
        id: m['id'] ?? '',
        title: m['title'] ?? '',
        code: m['code'] ?? '',
        room: m['room'] ?? '',
        creditHours: (m['creditHours'] ?? 0).toInt(),
        days: List<String>.from(m['days'] ?? []),
        startTime: m['startTime'] ?? '',
        endTime: m['endTime'] ?? '',
        attendanceMarked: m['attendanceMarked'] ?? false,
        events: (m['events'] as List? ?? [])
            .map((e) => TimetableEvent.fromMap(e))
            .toList(),
      );
}
