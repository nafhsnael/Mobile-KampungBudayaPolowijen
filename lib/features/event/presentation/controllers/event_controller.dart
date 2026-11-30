import 'package:flutter/foundation.dart';

import '../../data/event_repository.dart';
import '../../domain/entities/cultural_event.dart';

class EventController extends ChangeNotifier {
  EventController({EventRepository? repository})
      : _repository = repository ?? EventRepository() {
    events = _repository.getEvents();
  }

  final EventRepository _repository;

  late final List<CulturalEvent> events;
  CulturalEvent? selectedEvent;

  CulturalEvent get featuredEvent => events.first;
  List<CulturalEvent> get otherEvents => events.skip(1).toList();

  void open(CulturalEvent event) {
    selectedEvent = event;
    notifyListeners();
  }

  void close() {
    selectedEvent = null;
    notifyListeners();
  }

  /// Dipanggil dari initState/didUpdateWidget, jadi sengaja tanpa
  /// notifyListeners (widget sudah rebuild sendiri).
  void selectByName(String? name) {
    if (name == null) return;
    for (final event in events) {
      if (event.name == name) {
        selectedEvent = event;
        return;
      }
    }
  }
}