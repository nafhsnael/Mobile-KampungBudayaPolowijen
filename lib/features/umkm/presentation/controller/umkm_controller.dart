import 'package:flutter/foundation.dart';

import '../../data/umkm_repository.dart';
import '../../domain/entities/umkm_product.dart';

class UmkmController extends ChangeNotifier {
  UmkmController({UmkmRepository? repository})
      : _repository = repository ?? UmkmRepository() {
    refresh();
  }

  final UmkmRepository _repository;
  bool _disposed = false;

  List<UmkmProduct> products = [];
  final Set<String> favorites = {};
  bool isLoading = true;
  String? errorMessage;

  String query = '';
  String? selectedCategory;
  bool showAllProducts = false;
  bool showWishlist = false;

  Future<void> refresh() async {
    isLoading = true;
    errorMessage = null;
    _notify();
    try {
      products = await _repository.getProducts();
      final savedNames = await _repository.loadFavoriteNames();
      favorites
        ..clear()
        ..addAll(
            savedNames.where((name) => products.any((p) => p.name == name)));
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Bad state: ', '');
    } finally {
      isLoading = false;
      _notify();
    }
  }

  // ---- data turunan ----

  List<UmkmProduct> get filteredProducts {
    return products.where((product) {
      final matchesCategory =
          selectedCategory == null || product.category == selectedCategory;
      return matchesCategory && matchesQuery(product, query);
    }).toList();
  }

  List<UmkmProduct> get favoriteProducts =>
      products.where((p) => favorites.contains(p.name)).toList();

  List<UmkmProduct> get featuredProducts => products.take(2).toList();

  bool isFavorite(UmkmProduct product) => favorites.contains(product.name);

  /// Dipakai juga oleh pencarian di halaman wishlist.
  static bool matchesQuery(UmkmProduct product, String query) {
    final q = query.trim().toLowerCase();
    return q.isEmpty ||
        product.name.toLowerCase().contains(q) ||
        product.description.toLowerCase().contains(q) ||
        product.category.toLowerCase().contains(q);
  }

  String buyMessage(UmkmProduct product) =>
      'Halo, saya tertarik ingin membeli produk ${product.name}.';

  // ---- aksi tampilan ----

  void setQuery(String value) {
    query = value;
    if (value.isNotEmpty) showAllProducts = true;
    _notify();
  }

  void clearQuery() {
    query = '';
    selectedCategory = null;
    _notify();
  }

  void toggleCategory(String name) {
    selectedCategory = selectedCategory == name ? null : name;
    if (selectedCategory != null) showAllProducts = true;
    _notify();
  }

  void showAll() {
    showAllProducts = true;
    _notify();
  }

  void backToFeatured() {
    showAllProducts = false;
    selectedCategory = null;
    query = '';
    _notify();
  }

  void openWishlist() {
    showWishlist = true;
    _notify();
  }

  void closeWishlist() {
    showWishlist = false;
    _notify();
  }

  // ---- wishlist ----

  Future<void> loadFavorites() async {
    if (products.isNotEmpty) {
      final savedNames = await _repository.loadFavoriteNames();
      favorites.addAll(
        savedNames.where((name) => products.any((p) => p.name == name)),
      );
      _notify();
    }
  }

  /// Return false kalau gagal disimpan (perubahan otomatis dibatalkan).
  Future<bool> toggleFavorite(UmkmProduct product) async {
    final wasFavorite = favorites.contains(product.name);
    if (wasFavorite) {
      favorites.remove(product.name);
    } else {
      favorites.add(product.name);
    }
    _notify();

    final saved = await _repository.saveFavoriteNames(favorites.toList());
    if (!saved) {
      if (wasFavorite) {
        favorites.add(product.name);
      } else {
        favorites.remove(product.name);
      }
      _notify();
    }
    return saved;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
