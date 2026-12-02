import 'package:flutter/foundation.dart';

import '../../data/home_repository.dart';
import '../../domain/entities/home_banner.dart';
import '../../domain/entities/visitor_review.dart';
import '../../../event/data/event_repository.dart';
import '../../../event/domain/entities/cultural_event.dart';

class HomeController extends ChangeNotifier {
  HomeController({HomeRepository? repository, EventRepository? eventRepository})
      : _repository = repository ?? HomeRepository(),
        _eventRepository = eventRepository ?? EventRepository() {
    banners = _repository.getBanners();
    reviews = _repository.getReviews();
    loadNearestEvent();
  }

  // Indeks tab di bottom navigation (sama dengan di dashboard).
  static const umkmTab = 1;
  static const packageTab = 2;
  static const eventTab = 3;

  final HomeRepository _repository;
  final EventRepository _eventRepository;
  bool _disposed = false;

  late final List<HomeBanner> banners;
  late List<VisitorReview> reviews;
  CulturalEvent? nearestEvent;
  bool isEventLoading = true;
  String? eventError;
  int bannerIndex = 0;

  Future<void> loadNearestEvent() async {
    isEventLoading = true;
    eventError = null;
    _notify();
    try {
      final events = await _eventRepository.getEvents();
      final today = DateTime.now();
      final upcoming = events
          .where((event) => !event.date.isBefore(DateTime(today.year, today.month, today.day)))
          .toList()
        ..sort((first, second) => first.date.compareTo(second.date));
      nearestEvent = upcoming.isEmpty ? null : upcoming.first;
    } on StateError catch (error) {
      eventError = error.message.toString();
    } on Exception catch (error) {
      eventError = error.toString();
    } finally {
      isEventLoading = false;
      _notify();
    }
  }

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