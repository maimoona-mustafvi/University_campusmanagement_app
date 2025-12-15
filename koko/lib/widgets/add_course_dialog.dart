import 'package:flutter/material.dart';
import '../models/course_models.dart';

class AddCourseDialog extends StatefulWidget {
  const AddCourseDialog({super.key});

  @override
  State<AddCourseDialog> createState() => _AddCourseDialogState();
}

class _AddCourseDialogState extends State<AddCourseDialog> {
  final _form = GlobalKey<FormState>();

  String code = '';
  String title = '';
  int creditHours = 3;
  String room = '';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Course'),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              decoration: const InputDecoration(labelText: 'Code'),
              onSaved: (v) => code = v ?? '',
            ),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Title'),
              onSaved: (v) => title = v ?? '',
            ),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Room'),
              onSaved: (v) => room = v ?? '',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }

  void _save() {
    _form.currentState?.save();

    final course = Course(
      id: UniqueKey().toString(),
      code: code,
      title: title,
      creditHours: creditHours, // ✅ CORRECT PARAM
      room: room,
    );

    Navigator.pop(context, course);
  }
}
