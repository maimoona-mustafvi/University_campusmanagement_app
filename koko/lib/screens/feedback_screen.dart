import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/feedback_provider.dart';
import '../models/feedback_model.dart';

class FeedbackScreen extends StatelessWidget {
  const FeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FeedbackProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Campus Feedback')),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          provider.submitFeedback(
            CampusFeedback(
              id: DateTime.now().toString(),
              category: 'Academics',
              message: 'More lab time required',
              date: DateTime.now(),
            ),
          );
        },
      ),
      body: ListView.builder(
        itemCount: provider.feedbacks.length,
        itemBuilder: (_, i) {
          final f = provider.feedbacks[i];
          return ListTile(
            title: Text(f.category),
            subtitle: Text(f.message),
            trailing: Text(f.status),
          );
        },
      ),
    );
  }
}
