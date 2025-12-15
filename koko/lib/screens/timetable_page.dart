import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/campus_provider.dart';
import '../providers/course_provider.dart';
import '../models/course_models.dart';
import '../widgets/add_course_dialog.dart';
import '../widgets/course_card.dart';

class TimetablePage extends StatefulWidget {
  const TimetablePage({super.key});

  @override
  State<TimetablePage> createState() => _TimetablePageState();
}

class _TimetablePageState extends State<TimetablePage> {
  final DateTime focusedDate = DateTime.now();
  final String viewMode = 'week';

  @override
  Widget build(BuildContext context) {
    final campusProvider = context.watch<CampusProvider>();
    final courseProvider = context.watch<CourseProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Course & Timetable'),
      ),
      body: Column(
        children: [
          ListTile(
            title: Text(DateFormat.yMMMMd().format(focusedDate)),
            trailing: IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: campusProvider.loadAll,
            ),
          ),
          Expanded(
            child: _weekView(courseProvider),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          final messenger = ScaffoldMessenger.of(context);
          final course = await showDialog<Course?>(
            context: context,
            builder: (_) => const AddCourseDialog(),
          );
          if (!mounted) return;
          if (course != null) {
            courseProvider.addCourse(course);
            messenger.showSnackBar(
              const SnackBar(content: Text('Course added')),
            );
          }
        },
      ),
    );
  }

  Widget _weekView(CourseProvider courseProvider) {
    return ListView.builder(
      itemCount: courseProvider.courses.length,
      itemBuilder: (context, index) {
        final course = courseProvider.courses[index];
        return CourseCard(
          course: course,
          onMarkAttendance: () async {
            final messenger = ScaffoldMessenger.of(context);
            try {
              await courseProvider.markAttendance(course.id);
              if (!mounted) return;
              messenger.showSnackBar(
                SnackBar(content: Text('Attendance marked for ${course.title}')),
              );
            } catch (e) {
              if (!mounted) return;
              messenger.showSnackBar(
                SnackBar(content: Text('Error: $e')),
              );
            }
          },
        );
      },
    );
  }
}