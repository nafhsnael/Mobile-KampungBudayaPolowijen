import 'package:shared_preferences/shared_preferences.dart';

import '../domain/entities/umkm_product.dart';

/// Satu-satunya pintu ambil/simpan data UMKM.
/// Produk masih hardcode; nanti ganti getProducts() jadi panggilan API backend.
class UmkmRepository {
  static const _wishlistKey = 'umkmWishlist';

  // Replace this sample contact with the artisans' verified WhatsApp number.
  static const _artisanWhatsAppNumber = '6281234567890';

  List<UmkmProduct> getProducts() {
    return const <UmkmProduct>[
      UmkmProduct(
        name: 'Topeng Malang Panji Asmoro Bangun',
        description: 'Topeng kayu buatan tangan dengan karakter Panji.',
        price: 350000,
        category: 'Kerajinan',
        whatsappNumber: _artisanWhatsAppNumber,
        imageUrl: 'assets/images/images.png',
      ),
      UmkmProduct(
        name: 'Topeng Malang Dewi Sekartaji',
        description: 'Topeng kayu ukir dengan detail khas Dewi Sekartaji.',
        price: 375000,
        category: 'Kerajinan',
        whatsappNumber: _artisanWhatsAppNumber,
        imageUrl: 'assets/images/topeng.jpg',
      ),
      UmkmProduct(
        name: 'Topeng Bapang Malang',
        description: 'Topeng karakter Bapang hasil kerajinan perajin lokal.',
        price: 325000,
        category: 'Kerajinan',
        whatsappNumber: _artisanWhatsAppNumber,
        imageUrl: 'assets/images/taritopeng.png',
      ),
      UmkmProduct(
        name: 'Kain Batik Tulis Motif Topeng Polowijen',
        description: 'Kain batik tulis bermotif seni topeng Polowijen.',
        price: 450000,
        category: 'Batik',
        whatsappNumber: _artisanWhatsAppNumber,
        imageUrl: 'assets/images/mbatik.png',
      ),
      UmkmProduct(
        name: 'Kaos Souvenir Kampung Topeng Polowijen',
        description: 'Kaos nyaman dengan ilustrasi Kampung Topeng.',
        price: 95000,
        category: 'Souvenir',
        whatsappNumber: _artisanWhatsAppNumber,
        imageUrl: 'assets/images/festivalkampung.jpeg',
      ),
      UmkmProduct(
        name: 'Gantungan Kunci Miniatur Topeng Malang',
        description: 'Gantungan kunci mini untuk buah tangan khas Malang.',
        price: 25000,
        category: 'Souvenir',
        whatsappNumber: _artisanWhatsAppNumber,
        imageUrl: 'assets/images/images.png',
      ),
      UmkmProduct(
        name: 'Miniatur Patung Penari Topeng',
        description: 'Miniatur penari topeng sebagai hiasan rumah.',
        price: 185000,
        category: 'Kerajinan',
        whatsappNumber: _artisanWhatsAppNumber,
        imageUrl: 'assets/images/taritopeng.png',
      ),
      UmkmProduct(
        name: 'Selendang Batik Khas Polowijen',
        description: 'Selendang batik lembut dengan motif tradisional.',
        price: 175000,
        category: 'Batik',
        whatsappNumber: _artisanWhatsAppNumber,
        imageUrl: 'assets/images/mbatik.png',
      ),
      UmkmProduct(
        name: 'Tas Anyam',
        description: 'Tas anyaman tangan untuk menemani aktivitas harian.',
        price: 145000,
        category: 'Kerajinan',
        whatsappNumber: _artisanWhatsAppNumber,
        imageUrl: 'assets/images/masak.webp',
      ),
      UmkmProduct(
        name: 'Kipas Lukis Motif Topeng',
        description: 'Kipas dekoratif yang dilukis dengan motif topeng.',
        price: 65000,
        category: 'Souvenir',
        whatsappNumber: _artisanWhatsAppNumber,
        imageUrl: 'assets/images/images.png',
      ),
    ];
  }

  Future<List<String>> loadFavoriteNames() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getStringList(_wishlistKey) ?? const [];
  }

  /// Return true kalau berhasil disimpan.
  Future<bool> saveFavoriteNames(List<String> names) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.setStringList(_wishlistKey, names);
  }
}