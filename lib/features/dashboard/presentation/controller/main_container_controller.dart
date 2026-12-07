import 'package:flutter/foundation.dart';

import '../../data/dashboard_repository.dart';

/// State dan logika navigasi halaman utama (bottom navigation + halaman
/// pendamping seperti artikel dan jelajah).
class MainContainerController extends ChangeNotifier {
  MainContainerController({
    required int initialIndex,
    String? initialUserName,
    DashboardRepository? repository,
  })  : selectedIndex = initialIndex,
        userName = initialUserName,
        _repository = repository ?? DashboardRepository();

  static const profileTabIndex = 4;
  static const eventTabIndex = 3;

  final DashboardRepository _repository;
  bool _disposed = false;

  int selectedIndex;
  bool showArticle = false;
  bool showExplore = false;
  String? openEventName;
  String? openEventId;
  String? userName;

  /// Ambil nama dari sesi kalau belum dikirim lewat argumen route.
  Future<void> loadUserNameIfNeeded() async {
    if (userName != null) return;
    userName = await _repository.getUserName();
    _notify();
  }

  /// Dipanggil saat tab di bottom navigation diketuk:
  /// menutup halaman pendamping dan melepas event yang terbuka.
  void selectTab(int index) {
    selectedIndex = index;
    showArticle = false;
    showExplore = false;
    openEventName = null;
    openEventId = null;
    _notify();
  }

  /// Pindah tab dari dalam halaman (misalnya tombol di Home).
  void goToTab(int index) {
    selectedIndex = index;
    _notify();
  }

  void openProfile() => goToTab(profileTabIndex);

  void openArticle() {
    showArticle = true;
    _notify();
  }

  void closeArticle() {
    showArticle = false;
    _notify();
  }

  void openExplore() {
    showExplore = true;
    _notify();
  }

  void closeExplore() {
    showExplore = false;
    _notify();
  }

  /// Buka tab Event langsung di detail event tertentu.
  void openEvent(String eventName) {
    selectedIndex = eventTabIndex;
    showArticle = false;
    showExplore = false;
    openEventName = eventName;
    openEventId = null;
    _notify();
  }

  void openEventById(String eventId) {
    selectedIndex = eventTabIndex;
    showArticle = false;
    showExplore = false;
    openEventName = null;
    openEventId = eventId;
    _notify();
  }

  void updateUserName(String name) {
    userName = name;
    _notify();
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
