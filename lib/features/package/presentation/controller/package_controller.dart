import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../../data/package_repository.dart';
import '../../domain/entities/package_entities.dart';

class PackageController extends ChangeNotifier {
  PackageController({PackageRepository? repository})
      : _repository = repository ?? PackageRepository() {
    packages = _repository.getPackages();
    activities = _repository.getActivities();
  }

  // Ganti dengan nomor WhatsApp pengelola yang sudah terverifikasi.
  static const whatsappNumber = '6281234567890';

  final PackageRepository _repository;

  late final List<VisitPackage> packages;
  late final List<RoutineActivity> activities;

  /// 0 = Paket Kunjungan, 1 = Jadwal Rutin
  int selectedTab = 0;
  VisitPackage? selectedPackage;
  RoutineActivity? selectedActivity;

  bool get isPackageTab => selectedTab == 0;

  String get heroTitle => isPackageTab
      ? 'Pengenalan Tari\nTopeng Tradisi'
      : 'Jadwal Kegiatan\nKampung Budaya';

  String get heroSubtitle => isPackageTab
      ? 'Warisan leluhur yang penuh makna seni dan sejarah.'
      : 'Temukan kegiatan budaya rutin bersama warga.';

  void selectTab(int index) {
    if (index == selectedTab) return;
    selectedTab = index;
    notifyListeners();
  }

  void openPackage(VisitPackage package) {
    selectedPackage = package;
    notifyListeners();
  }

  void closePackage() {
    selectedPackage = null;
    notifyListeners();
  }

  void openActivity(RoutineActivity activity) {
    selectedActivity = activity;
    notifyListeners();
  }

  void closeActivity() {
    selectedActivity = null;
    notifyListeners();
  }

  String orderMessage(VisitPackage package) =>
      'Halo, saya tertarik memesan ${package.name}.';

  String formatPrice(int price) =>
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
          .format(price);
}