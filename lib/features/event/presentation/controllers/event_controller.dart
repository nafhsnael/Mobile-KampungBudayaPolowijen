import 'package:flutter/foundation.dart';

import '../../data/event_repository.dart';
import '../../domain/entities/cultural_event.dart';

class EventController extends ChangeNotifier {
  EventController({EventRepository? repository})
      : _repository = repository ?? EventRepository() {
    refresh();
  }

  final EventRepository _repository;

  List<CulturalEvent> events = [];
  CulturalEvent? selectedEvent;
  String? _selectedName;
  String? _selectedId;
  bool isLoading = true;
  String? errorMessage;

  List<CulturalEvent> get upcomingEvents {
    final upcoming =
        events.where((event) => event.status != 'Completed').toList();
    upcoming.sort((left, right) => left.date.compareTo(right.date));
    return upcoming;
  }

  List<CulturalEvent> get historyEvents {
    final history =
        events.where((event) => event.status == 'Completed').toList();
    history.sort((left, right) => right.date.compareTo(left.date));
    return history;
  }

  CulturalEvent? get featuredEvent =>
      upcomingEvents.isEmpty ? null : upcomingEvents.first;
  List<CulturalEvent> get otherEvents => upcomingEvents.skip(1).toList();

  Future<void> refresh() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      events = await _repository.getEvents();
      if (selectedEvent != null) {
        final current = selectedEvent!;
        selectedEvent = events.cast<CulturalEvent?>().firstWhere(
              (event) => current.id != null
                  ? event?.id == current.id
                  : event?.name == current.name,
              orElse: () => null,
            );
      } else if (_selectedId != null) {
        selectById(_selectedId);
      } else if (_selectedName != null) {
        selectByName(_selectedName);
      }
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Bad state: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void open(CulturalEvent event) {
    selectedEvent = event;
    notifyListeners();
  }

  void close() {
    selectedEvent = null;
    _selectedName = null;
    _selectedId = null;
    notifyListeners();
  }

  void selectById(String? id) {
    if (id == null) return;
    _selectedId = id;
    _selectedName = null;
    selectedEvent = null;
    for (final event in events) {
      if (event.id == id) {
        selectedEvent = event;
        return;
      }
    }
  }

  /// Dipanggil dari initState/didUpdateWidget, jadi sengaja tanpa
  /// notifyListeners (widget sudah rebuild sendiri).
  void selectByName(String? name) {
    if (name == null) return;
    _selectedName = name;
    _selectedId = null;
    selectedEvent = null;
    for (final event in events) {
      if (event.name == name) {
        selectedEvent = event;
        return;
      }
    }
  }
}
