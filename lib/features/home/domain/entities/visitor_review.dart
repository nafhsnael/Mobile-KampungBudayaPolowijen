class VisitorReview {
  const VisitorReview({
    required this.name,
    required this.comment,
    required this.rating,
    required this.submittedAt,
  });

  final String name;
  final String comment;
  final int rating;
  final DateTime submittedAt;

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  /// Contoh: "8 Okt 2026"
  String get formattedDate =>
      '${submittedAt.day} ${_months[submittedAt.month - 1]} ${submittedAt.year}';
}