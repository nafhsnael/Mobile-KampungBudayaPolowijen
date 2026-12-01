import 'package:flutter/foundation.dart';

import '../../data/home_repository.dart';
import '../../domain/entities/explore_category.dart';

class ExploreController extends ChangeNotifier {
  ExploreController({HomeRepository? repository}) {
    categories = (repository ?? HomeRepository()).getExploreCategories();
  }

  bool _disposed = false;

  late final List<ExploreCategory> categories;
  ExploreCategory? selectedCategory;

  void select(ExploreCategory category) {
    selectedCategory = category;
    _notify();
  }

  void clearSelection() {
    selectedCategory = null;
    _notify();
  }

  /// Cari kategori dari kata kunci dan langsung membukanya.
  /// Return false kalau tidak ada yang cocok.
  bool searchCategory(String query) {
    final normalized = query.toLowerCase().trim();
    for (final category in categories) {
      if (category.title.toLowerCase().contains(normalized) ||
          category.detailTitle.toLowerCase().contains(normalized)) {
        select(category);
        return true;
      }
    }
    return false;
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