import '../domain/entities/package_entities.dart';

/// Satu-satunya pintu ambil data paket & jadwal rutin.
/// Sekarang hardcode; nanti ganti isinya jadi panggilan API backend.
class PackageRepository {
  List<VisitPackage> getPackages() {
    return const [
      VisitPackage(
        name: 'Paket Sambang Kampung',
        description: 'Jelajahi budaya dan keseharian warga Polowijen.',
        pricePerPerson: 50000,
        duration: '3 jam',
        facilities: ['Pemandu lokal', 'Dokumentasi', 'Edukasi budaya'],
        imageAsset: 'assets/images/festivalkampung.jpeg',
      ),
      VisitPackage(
        name: 'Paket Jelajah Budaya',
        description: 'Kenali sejarah dan tradisi Kampung Budaya Polowijen.',
        pricePerPerson: 35000,
        duration: '2 jam',
        facilities: ['Pemandu lokal', 'Edukasi budaya'],
        imageAsset: 'assets/images/nyadran.png',
      ),
      VisitPackage(
        name: 'Paket Tari Tradisi',
        description: 'Saksikan dan pelajari ragam tari tradisional Malang.',
        pricePerPerson: 50000,
        duration: '2 jam',
        facilities: ['Pertunjukan tari', 'Pemandu lokal'],
        imageAsset: 'assets/images/taritopeng.png',
      ),
      VisitPackage(
        name: 'Paket Belajar Topeng',
        description: 'Belajar mengenal dan mewarnai topeng Malangan.',
        pricePerPerson: 50000,
        duration: '2 jam',
        facilities: ['Topeng', 'Alat dan bahan', 'Pemandu'],
        imageAsset: 'assets/images/topeng.jpg',
      ),
      VisitPackage(
        name: 'Paket Sinau Budaya',
        description: 'Pengalaman belajar budaya bersama warga setempat.',
        pricePerPerson: 35000,
        duration: '2 jam',
        facilities: ['Pemandu lokal', 'Edukasi budaya'],
        imageAsset: 'assets/images/gamelan.png',
      ),
    ];
  }

  List<RoutineActivity> getActivities() {
    return const [
      RoutineActivity(
        name: 'Sarasehan Budaya Malang',
        day: 'Jumat',
        time: '19.00–21.00',
        description: 'Berbagi pengalaman, melihat kehidupan serta melestarikan '
            'kesenian dan budaya di Kampung Polowijen.',
        imageAsset: 'assets/images/nyadran.png',
      ),
      RoutineActivity(
        name: 'Bantengan/Jaranan',
        day: 'Sabtu',
        time: '19.00–21.00',
        description: 'Menyaksikan kesenian Bantengan dan Jaranan yang tumbuh di '
            'tengah masyarakat Kampung Polowijen.',
        imageAsset: 'assets/images/festivalkampung.jpeg',
      ),
      RoutineActivity(
        name: 'Gladhi Tari Tradisi',
        day: 'Minggu',
        time: '15.00–17.00',
        description: 'Latihan tari tradisional untuk mengenal gerak dan cerita '
            'di balik kesenian Malang.',
        imageAsset: 'assets/images/taritopeng.png',
      ),
      RoutineActivity(
        name: 'Hasta Karya/Liwetan',
        day: 'Sabtu',
        time: '10.00–12.00',
        description: 'Berkegiatan kreatif dan menikmati kebersamaan melalui '
            'tradisi warga Kampung Polowijen.',
        imageAsset: 'assets/images/mbatik.png',
      ),
      RoutineActivity(
        name: 'Gladhi Tari Topeng',
        day: 'Minggu',
        time: '15.00–17.00',
        description: 'Belajar dasar tari topeng dan mengenal karakter dalam '
            'kesenian Topeng Malangan.',
        imageAsset: 'assets/images/topeng.jpg',
      ),
      RoutineActivity(
        name: 'Sinau Budaya',
        day: 'Minggu',
        time: '09.00–11.00',
        description: 'Belajar tradisi, sejarah, dan cerita budaya langsung '
            'bersama warga setempat.',
        imageAsset: 'assets/images/gamelan.png',
      ),
    ];
  }
}