import 'package:flutter/foundation.dart';

import '../../data/home_repository.dart';
import '../../domain/entities/home_banner.dart';
import '../../domain/entities/visitor_review.dart';

class HomeController extends ChangeNotifier {
  HomeController({HomeRepository? repository})
      : _repository = repository ?? HomeRepository() {
    banners = _repository.getBanners();
    reviews = _repository.getReviews();
  }

  // Indeks tab di bottom navigation (sama dengan di dashboard).
  static const umkmTab = 1;
  static const packageTab = 2;
  static const eventTab = 3;

  final HomeRepository _repository;
  bool _disposed = false;

  late final List<HomeBanner> banners;
  late List<VisitorReview> reviews;
  int bannerIndex = 0;

  // ---- banner ----

  void setBannerIndex(int index) {
    bannerIndex = index;
    _notify();
  }

  // ---- ulasan ----

  int get reviewCount => reviews.length;

  double get averageRating {
    if (reviews.isEmpty) return 0;
    final total = reviews.fold<double>(0, (sum, r) => sum + r.rating);
    return total / reviews.length;
  }

  /// Return pesan error, atau null kalau ulasan valid.
  String? validateReview({required int rating, required String comment}) {
    if (rating == 0) return 'Pilih rating bintang terlebih dahulu.';
    if (comment.trim().isEmpty) return 'Ulasan tidak boleh kosong.';
    return null;
  }

  VisitorReview createReview({
    required String name,
    required String comment,
    required int rating,
  }) {
    final trimmedName = name.trim();
    return VisitorReview(
      name: trimmedName.isEmpty ? 'Pengunjung' : trimmedName,
      comment: comment.trim(),
      rating: rating,
      submittedAt: DateTime.now(),
    );
  }

  Future<void> addReview(VisitorReview review) async {
    await _repository.addReview(review);
    reviews = _repository.getReviews();
    _notify();
  }

  // ---- pencarian ----

  /// Cari tab tujuan dari kata kunci. Return indeks tab, atau null kalau
  /// tidak ada yang cocok.
  int? searchDestinationTab(String query) {
    final value = query.toLowerCase();
    if (value.contains('umkm') || value.contains('produk')) return umkmTab;
    if (value.contains('paket') || value.contains('kunjungan')) {
      return packageTab;
    }
    if (value.contains('event') ||
        value.contains('tari') ||
        value.contains('budaya')) {
      return eventTab;
    }
    return null;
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