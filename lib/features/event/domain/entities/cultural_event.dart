class CulturalEvent {
  static const tariTopengName = 'Tari Topeng';
  static const festivalBatikName = 'Festival Batik Polowijen';
  static const megenganNyadranName = 'Megengan & Nyadran';

  const CulturalEvent({
    required this.name,
    required this.subtitle,
    required this.shortDescription,
    required this.description,
    required this.imagePath,
    required this.location,
    required this.date,
    this.time = '15.00 WIB',
    this.quota = 120,
    this.price = 50000,
  });

  final String name;
  final String subtitle;
  final String shortDescription;
  final String description;

  /// Path asset sekarang. Nanti diganti URL dari backend (Cloudinary).
  final String imagePath;
  final String location;
  final DateTime date;
  final String time;
  final int quota;
  final int price;

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  /// Contoh: "25 Okt 2026"
  String get formattedDate =>
      '${date.day} ${_months[date.month - 1]} ${date.year}';

  /// Contoh: "Rp. 50.000 / Orang"
  String get formattedPrice {
    final digits = price.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return 'Rp. $buffer / Orang';
  }
}