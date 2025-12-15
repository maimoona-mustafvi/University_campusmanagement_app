class CampusFeedback {
  final String id;
  final String category;
  final String message;
  final DateTime date;
  String status;

  CampusFeedback({
    required this.id,
    required this.category,
    required this.message,
    required this.date,
    this.status = 'Pending',
  });
}
