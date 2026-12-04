class VisitorReview {
  const VisitorReview({
    required this.id,
    required this.name,
    required this.comment,
    required this.rating,
    required this.submittedAt,
    this.avatarUrl,
  });

  final String id;
  final String name;
  final String comment;
  final int rating;
  final DateTime submittedAt;
  final String? avatarUrl;

  factory VisitorReview.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final comment = json['comment'];
    final rating = json['rating'];
    final submittedAt = json['createdAt'] ?? json['created_at'];
    if (id is! String ||
        name is! String ||
        comment is! String ||
        rating is! num ||
        submittedAt is! String) {
      throw StateError('Format data ulasan dari API tidak sesuai.');
    }
    final parsedDate = DateTime.tryParse(submittedAt);
    if (rating < 1 || rating > 5 || parsedDate == null) {
      throw StateError('Format data ulasan dari API tidak sesuai.');
    }

    return VisitorReview(
      id: id,
      name: name,
      comment: comment,
      rating: rating.toInt(),
      submittedAt: parsedDate,
      avatarUrl: json['avatarUrl'] is String
          ? json['avatarUrl'] as String
          : json['avatar_url'] is String
              ? json['avatar_url'] as String
              : null,
    );
  }

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  /// Contoh: "8 Okt 2026"
  String get formattedDate =>
      '${submittedAt.day} ${_months[submittedAt.month - 1]} ${submittedAt.year}';
}