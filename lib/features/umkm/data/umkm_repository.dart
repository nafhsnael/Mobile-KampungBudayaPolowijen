import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/services/mobile_api_client.dart';
import '../domain/entities/umkm_product.dart';

class UmkmRepository {
  UmkmRepository({MobileApiClient? apiClient})
      : _apiClient = apiClient ?? MobileApiClient();

  static const _wishlistKey = 'umkmWishlist';
  final MobileApiClient _apiClient;

  static const _artisanWhatsAppNumber = '6281234567890';

  Future<List<UmkmProduct>> getProducts() async {
    final rows = await _apiClient.getAllUmkm();
    return rows.map((row) {
      return UmkmProduct(
        id: row['id']?.toString(),
        name: row['name']?.toString() ?? '',
        description: row['description']?.toString() ?? '',
        price: (num.tryParse(row['price']?.toString() ?? '') ?? 0).round(),
        category: row['category']?.toString() ?? '',
        whatsappNumber:
            row['whatsapp_number']?.toString() ?? _artisanWhatsAppNumber,
        imageUrl: (row['imageUrl'] ?? row['image_url'] ?? row['cover_url'])
            ?.toString(),
      );
    }).toList();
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
