import 'package:flutter/material.dart';
import '../models/course_models.dart';

class CourseCard extends StatelessWidget {
  final Course course;
  final VoidCallback? onMarkAttendance;

  const CourseCard({
    Key? key,
    required this.course,
    this.onMarkAttendance,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.indigo[900],
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              course.title, // ✅ CORRECT FIELD
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Code: ${course.code} | Room: ${course.room}',
              style: const TextStyle(color: Colors.white70),
            ),
            Text(
              'Credit Hours: ${course.creditHours}',
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: onMarkAttendance,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
              ),
              child: const Text('Mark Attendance'),
            ),
          ],
        ),
      ),
    );
  }
}
