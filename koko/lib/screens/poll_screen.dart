import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/feedback_provider.dart';

class PollScreen extends StatelessWidget {
  const PollScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FeedbackProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Campus Polls')),
      body: ListView.builder(
        itemCount: provider.polls.length,
        itemBuilder: (_, i) {
          final poll = provider.polls[i];
          return Card(
            child: Column(
              children: poll.options.map((o) {
                return ListTile(
                  title: Text(o),
                  trailing: Text('${poll.votes[o] ?? 0}'),
                  onTap: () => provider.vote(poll.id, o),
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }
}
