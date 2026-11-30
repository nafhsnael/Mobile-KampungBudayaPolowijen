import '../domain/entities/cultural_event.dart';

/// Satu-satunya pintu ambil data event.
/// Sekarang hardcode; nanti ganti isi getEvents() jadi panggilan API backend.
class EventRepository {
  List<CulturalEvent> getEvents() {
    return [
      CulturalEvent(
        name: CulturalEvent.tariTopengName,
        subtitle: 'Warisan tari topeng khas Malang.',
        shortDescription: 'Warisan tari topeng khas Malang.',
        description:
            'Saksikan tari Topeng Malangan dengan gerak, iringan musik, dan karakter yang khas. Kenali cerita di balik setiap topeng serta pesan simbolik dalam merawat warisan budaya Polowijen.',
        imagePath: 'assets/images/taritopeng.png',
        date: DateTime(2026, 10, 25),
        location: 'Kampung Budaya Polowijen, Malang',
      ),
      CulturalEvent(
        name: CulturalEvent.festivalBatikName,
        subtitle: 'Ragam batik dan cerita budaya lokal.',
        shortDescription:
            'Kenali batik khas Polowijen melalui karya dan tradisi lokal.',
        description:
            'Kenali ragam motif batik dan karya perajin Polowijen. Temukan cerita di balik proses membatik serta semangat warga dalam merawat kerajinan dan budaya lokal.',
        imagePath: 'assets/images/mbatik.png',
        date: DateTime(2026, 11, 8),
        location: 'Kampung Budaya Polowijen, Malang',
      ),
      CulturalEvent(
        name: CulturalEvent.megenganNyadranName,
        subtitle: 'Tradisi syukur dan kebersamaan warga.',
        shortDescription:
            'Mengenal tradisi masyarakat dalam menyambut Ramadan dan menghormati leluhur.',
        description:
            'Megengan dan Nyadran menjadi ruang untuk bersyukur, mengenang leluhur, dan mempererat kebersamaan. Kenali tradisi warga Polowijen melalui doa bersama dan sajian khas yang penuh makna.',
        imagePath: 'assets/images/nyadran.png',
        date: DateTime(2027, 3, 20),
        location: 'Kampung Budaya Polowijen, Malang',
      ),
    ];
  }
}