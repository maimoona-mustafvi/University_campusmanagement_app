class Poll {
  final String id;
  final String question;
  final List<String> options;
  final Map<String, int> votes;

  Poll({
    required this.id,
    required this.question,
    required this.options,
    required this.votes,
  });
}
