class CulturalEvent {
  const CulturalEvent({
    this.id,
    this.iconKey = 'event',
    required this.name,
    required this.subtitle,
    required this.shortDescription,
    required this.description,
    required this.imagePath,
    this.location,
    required this.date,
    this.time,
    this.quota,
    this.price,
  });

  final String? id;
  final String iconKey;
  final String name;
  final String subtitle;
  final String shortDescription;
  final String description;

  /// Path asset sekarang. Nanti diganti URL dari backend (Cloudinary).
  final String imagePath;
  final String? location;
  final DateTime date;
  final String? time;
  final int? quota;
  final int? price;

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  /// Localized date for the event.
  String get formattedDate =>
      '${date.day} ${_months[date.month - 1]} ${date.year}';

  /// Price label for the event.
  String get formattedPrice {
    if (price == null) return 'Harga belum tersedia';
    final digits = price.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return 'Rp. $buffer / Orang';
  }
}
