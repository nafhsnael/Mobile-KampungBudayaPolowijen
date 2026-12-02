import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../../data/package_repository.dart';
import '../../domain/entities/package_entities.dart';

class PackageController extends ChangeNotifier {
  PackageController({PackageRepository? repository})
      : _repository = repository ?? PackageRepository() {
    refresh();
  }

  // Ganti dengan nomor WhatsApp pengelola yang sudah terverifikasi.
  static const whatsappNumber = '6281234567890';

  final PackageRepository _repository;

  List<VisitPackage> packages = [];
  List<RoutineActivity> activities = [];
  bool isLoading = true;
  String? errorMessage;

  Future<void> refresh() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final result = await Future.wait<Object>([
        _repository.getPackages(),
        _repository.getActivities(),
      ]);
      packages = result[0] as List<VisitPackage>;
      activities = result[1] as List<RoutineActivity>;
      selectedPackage = _updatedSelection(
        selectedPackage,
        packages,
        (item) => item.id,
        (item) => item.name,
      );
      selectedActivity = _updatedSelection(
        selectedActivity,
        activities,
        (item) => item.id,
        (item) => item.name,
      );
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Bad state: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  T? _updatedSelection<T>(
    T? selected,
    List<T> latest,
    String? Function(T) idOf,
    String Function(T) nameOf,
  ) {
    if (selected == null) return null;
    final selectedId = idOf(selected);
    for (final item in latest) {
      if (selectedId != null
          ? idOf(item) == selectedId
          : nameOf(item) == nameOf(selected)) {
        return item;
      }
    }
    return null;
  }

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
