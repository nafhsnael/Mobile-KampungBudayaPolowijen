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
    this.capacity,
    this.ticketPrice,
    this.status = 'Upcoming',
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
  final String? capacity;
  final String? ticketPrice;
  final String status;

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

  String get formattedCapacity {
    final value = capacity?.trim();
    if (value != null && value.isNotEmpty) return value;
    return quota?.toString() ?? 'Belum ditentukan';
  }

  String get formattedEventCapacity {
    final value = capacity?.trim();
    if (value != null && value.isNotEmpty) return value;
    return quota == null ? 'Kuota belum tersedia' : '$quota Kursi';
  }

  /// Price label for the event.
  String get formattedPrice {
    final value = ticketPrice?.trim();
    if (value != null && value.isNotEmpty) return value;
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
