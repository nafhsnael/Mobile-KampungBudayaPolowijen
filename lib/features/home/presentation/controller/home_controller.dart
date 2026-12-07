import 'package:flutter/foundation.dart';

import '../../../event/data/event_repository.dart';
import '../../../event/domain/entities/cultural_event.dart';

class HomeController extends ChangeNotifier {
  HomeController({EventRepository? eventRepository})
      : _eventRepository = eventRepository ?? EventRepository() {
    loadEvents();
  }

  // Indeks tab di bottom navigation (sama dengan di dashboard).
  static const umkmTab = 1;
  static const packageTab = 2;
  static const eventTab = 3;

  final EventRepository _eventRepository;
  bool _disposed = false;

  CulturalEvent? nearestEvent;
  bool isEventLoading = true;
  String? eventError;

  Future<void> loadEvents() async {
    isEventLoading = true;
    eventError = null;
    nearestEvent = null;
    _notify();
    try {
      final events = await _eventRepository.getEvents();
      final today = DateTime.now();
      final upcoming = events
          .where((event) => !event.date
              .isBefore(DateTime(today.year, today.month, today.day)))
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
