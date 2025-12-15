class Course {
  final String id;
  final String title;
  final String code;
  final String room;
  final int creditHours;
  final List<String> days;
  final String startTime;
  final String endTime;
  final bool attendanceMarked;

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
      };

  factory Course.fromMap(Map<String, dynamic> map) => Course(
        id: map['id'] ?? '',
        title: map['title'] ?? '',
        code: map['code'] ?? '',
        room: map['room'] ?? '',
        creditHours: map['creditHours'] ?? 0,
        days: List<String>.from(map['days'] ?? []),
        startTime: map['startTime'] ?? '',
        endTime: map['endTime'] ?? '',
        attendanceMarked: map['attendanceMarked'] ?? false,
      );
}
