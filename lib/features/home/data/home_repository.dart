import '../../event/domain/entities/cultural_event.dart';
import '../domain/entities/article_content.dart';
import '../domain/entities/explore_category.dart';
import '../domain/entities/home_banner.dart';
import '../domain/entities/visitor_review.dart';

/// Satu-satunya pintu data fitur Home (banner, ulasan, jelajah, artikel).
/// Sekarang hardcode / disimpan di memori; nanti ganti jadi panggilan API
/// backend tanpa mengubah controller maupun tampilan.
class HomeRepository {
  // Ulasan masih di memori: hilang saat aplikasi ditutup.
  // Nanti simpan ke database lewat API (POST ulasan).
  final List<VisitorReview> _reviews = [
    VisitorReview(
      name: 'nailaism',
      comment: 'saya suka melakukan aktivitas disini sangat seru',
      rating: 5,
      submittedAt: DateTime(2026, 10, 8),
    ),
    VisitorReview(
      name: 'zee',
      comment: 'benar benar pengalaman berharga bagi saya',
      rating: 5,
      submittedAt: DateTime(2026, 10, 8),
    ),
  ];

  List<HomeBanner> getBanners() {
    return const [
      HomeBanner(
        image: 'assets/images/gamelan.png',
        label: 'Jelajahi Sekarang',
      ),
      HomeBanner(
        image: 'assets/images/taritopeng.png',
        label: 'Kenali Tari Topeng',
      ),
    ];
  }

  List<VisitorReview> getReviews() => List.of(_reviews);

  Future<void> addReview(VisitorReview review) async {
    _reviews.insert(0, review);
  }

  ArticleContent getArticle() {
    return const ArticleContent(
      heroImage: 'assets/images/festivalkampung.jpeg',
      title: 'Kampung Budaya Polowijen',
      subtitle: 'Ruang Hidup Budaya Malang',
      introduction: 'Kampung Budaya Polowijen berdiri pada 2017 dan menjadi pusat '
          'pelestarian budaya serta kesenian di kawasannya. Gagasan '
          'pendiriannya datang dari Isa Wahyudi, atau Ki Demang, yang '
          'ingin menjaga sejarah budaya lokal Polowijen lewat sebuah '
          'desa wisata. Kampung ini diresmikan Wali Kota Malang pada '
          '2 April 2017. Pengelolaannya dilakukan secara swadaya.',
      historyTitle: 'Jejak sejarah di tengah permukiman',
      history: 'Kampung ini terletak di RW 02 Kelurahan Polowijen, Kecamatan '
          'Blimbing, dan mengusung tema budaya serta tradisi asli Kota '
          'Malang. Di kawasan ini ada Sumur Windu, yang dipercaya sebagai '
          'tempat pemandian Ken Dedes, serta makam Mbah Reni, empu Topeng '
          'Malangan. Peran Mbah Reni dalam seni topeng inilah yang membuat '
          'Polowijen dikenal dengan tradisi wayang topeng.',
      activitiesTitle: 'Yang bisa dilakukan pengunjung',
      activities: 'Kampung ini memiliki beragam kesenian, dari tari, musik, '
          'karawitan, dan dalang, sampai kerajinan topeng dan batik. '
          'Pengunjung tidak hanya menonton. Kamu bisa belajar membuat '
          'topeng Malangan dengan dipandu seniman lokal, lalu lanjut '
          'berlatih tari topeng. Ada pula batik yang dikembangkan di sini, '
          'dari batik tulis sampai ecoprint. Kegiatan lainnya mencakup '
          'pertunjukan wayang topeng, latihan tari mocopat, dan kerajinan '
          'tangan seperti anyaman bambu.',
    );
  }

  List<ExploreCategory> getExploreCategories() {
    return const [
      ExploreCategory(
        title: 'Seni & Topeng',
        detailTitle: 'Tentang Topeng Malangan',
        subtitle: 'Warisan budaya yang penuh makna',
        image: 'assets/images/topeng.jpg',
        iconKey: 'theater',
        description:
            'Topeng Malangan adalah salah satu kesenian khas dari Kampung Budaya Polowijen yang memiliki nilai sejarah, simbolik, dan estetika tinggi. Setiap topeng memiliki karakter dan makna yang berbeda, mulai dari kesatria, raja, hingga tokoh pewayangan. Kesenian ini tidak hanya menjadi bagian dari pertunjukan, tetapi juga mencerminkan nilai-nilai kehidupan masyarakat Malang.',
        facts: [
          ExploreFact('Jenis Topeng', 'Brahmana, ksatria, raksasa, putri, dll.'),
          ExploreFact('Bahan', 'Kayu, cat, tradisional, ornamen khas Malang.'),
          ExploreFact(
            'Makna',
            'Simbol karakter, status sosial, dan nilai kehidupan.',
          ),
        ],
        gallery: [
          'assets/images/topeng.jpg',
          'assets/images/taritopeng.png',
          'assets/images/gamelan.png',
        ],
        activity: CulturalEvent.tariTopengName,
        activityEventName: CulturalEvent.tariTopengName,
        activityImage: 'assets/images/taritopeng.png',
        activitySchedule: '12 Okt 2026 · 15.00 WIB',
      ),
      ExploreCategory(
        title: 'Tari Tradisional',
        detailTitle: 'Tentang Tari Tradisional',
        subtitle: 'Gerak indah warisan budaya',
        image: 'assets/images/taritopeng.png',
        iconKey: 'dance',
        description:
            'Tari tradisional merupakan warisan budaya Indonesia yang diwariskan dari generasi ke generasi. Setiap gerakan, kostum, musik, dan properti memiliki makna tersendiri yang mencerminkan nilai, adat, serta identitas masyarakat daerah. Dari gerak yang lembut hingga dinamis, setiap tarian menyimpan cerita dan filosofi yang berharga.',
        facts: [
          ExploreFact('Jenis Tari', 'Klasik, rakyat, dan tari kreasi.'),
          ExploreFact('Unsur', 'Gerak, musik, kostum, properti.'),
          ExploreFact('Makna', 'Cerita, adat, dan nilai budaya.'),
        ],
        gallery: [
          'assets/images/taritopeng.png',
          'assets/images/topeng.jpg',
          'assets/images/gamelan.png',
        ],
        activity: CulturalEvent.tariTopengName,
        activityEventName: CulturalEvent.tariTopengName,
        activityImage: 'assets/images/taritopeng.png',
        activitySchedule: '12 Okt 2026 · 15.00 WIB',
      ),
      ExploreCategory(
        title: 'Batik & Kerajinan',
        detailTitle: 'Batik & Kerajinan Polowijen',
        subtitle: 'Karya tangan dengan cerita lokal',
        image: 'assets/images/mbatik.png',
        iconKey: 'craft',
        description:
            'Batik dan kerajinan di Polowijen tumbuh dari keterampilan warga yang diwariskan dan dikembangkan bersama. Motif, bahan, serta proses pembuatannya menghadirkan cerita tentang lingkungan dan kehidupan masyarakat setempat.',
        facts: [
          ExploreFact('Kegiatan', 'Batik tulis dan ecoprint.'),
          ExploreFact('Bahan', 'Kain, malam, dan pewarna.'),
          ExploreFact('Karya', 'Motif yang terinspirasi budaya lokal.'),
        ],
        gallery: [
          'assets/images/mbatik.png',
          'assets/images/festivalkampung.jpeg',
          'assets/images/gamelan.png',
        ],
        activity: CulturalEvent.festivalBatikName,
        activityEventName: CulturalEvent.festivalBatikName,
        activityImage: 'assets/images/mbatik.png',
        activitySchedule: '12 Okt 2026 · 15.00 WIB',
      ),
      ExploreCategory(
        title: 'Pengalaman Budaya',
        detailTitle: 'Pengalaman Budaya Polowijen',
        subtitle: 'Belajar langsung bersama warga',
        image: 'assets/images/festivalkampung.jpeg',
        iconKey: 'community',
        description:
            'Kunjungan ke Kampung Budaya Polowijen mengajak pengunjung mengenal keseharian warga, tradisi, dan kesenian secara langsung. Berbincang dengan pelaku budaya membuat setiap pengalaman terasa lebih dekat dan bermakna.',
        facts: [
          ExploreFact('Aktivitas', 'Jelajah kampung dan kesenian.'),
          ExploreFact('Pendamping', 'Pelaku budaya dan warga lokal.'),
          ExploreFact('Suasana', 'Belajar, berinteraksi, dan berkarya.'),
        ],
        gallery: [
          'assets/images/festivalkampung.jpeg',
          'assets/images/gamelan.png',
          'assets/images/mbatik.png',
        ],
        activity: CulturalEvent.megenganNyadranName,
        activityEventName: CulturalEvent.megenganNyadranName,
        activityImage: 'assets/images/nyadran.png',
        activitySchedule: '12 Okt 2026 · 15.00 WIB',
      ),
    ];
  }
}