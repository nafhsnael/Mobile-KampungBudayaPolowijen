import '../domain/entities/article_content.dart';
import '../domain/entities/explore_category.dart';
import '../domain/entities/home_banner.dart';

class HomeRepository {
  List<HomeBanner> getBanners() => const [];

  ArticleContent? getArticle() => const ArticleContent(
        heroImage: 'assets/images/festivalkampung.jpeg',
        title: 'Kampung Budaya Polowijen',
        subtitle: 'Ruang Hidup Budaya Malang',
        introduction:
            'Kampung Budaya Polowijen berdiri pada 2017 dan menjadi pusat '
            'pelestarian budaya serta kesenian di kawasannya. Gagasan '
            'pendiriannya datang dari Isa Wahyudi, atau Ki Demang, yang ingin '
            'menjaga sejarah budaya lokal Polowijen lewat sebuah desa wisata. '
            'Kampung ini diresmikan Wali Kota Malang pada 2 April 2017. '
            'Pengelolaannya dilakukan secara swadaya.',
        historyTitle: 'Jejak sejarah di tengah permukiman',
        history: 'Kampung ini terletak di RW 02 Kelurahan Polowijen, Kecamatan '
            'Blimbing, dan mengusung tema budaya serta tradisi asli Kota '
            'Malang. Di kawasannya ada Sumur Windu, yang dipercaya sebagai '
            'tempat pemandian Ken Dedes, serta makam Mbah Reni, empu Topeng '
            'Malangan. Peran Mbah Reni dalam seni topeng inilah yang membuat '
            'Polowijen dikenal dengan tradisi wayang topeng.',
        activitiesTitle: 'Yang bisa dilakukan pengunjung',
        activities: 'Kampung ini memiliki beragam kesenian, dari tari, musik, '
            'karawitan, dan dalang, sampai kerajinan topeng dan batik. '
            'Pengunjung tidak hanya menonton. Kamu bisa belajar membuat topeng '
            'Malangan dengan dipandu seniman lokal, lalu lanjut berlatih tari '
            'topeng. Ada pula batik yang dikembangkan di sini, dari batik '
            'tulis sampai ecoprint. Kegiatan lainnya mencakup pertunjukan '
            'wayang topeng, latihan tari mocopat, dan kerajinan tangan seperti '
            'anyaman bambu.',
      );

  List<ExploreCategory> getExploreCategories() => const [];
}
