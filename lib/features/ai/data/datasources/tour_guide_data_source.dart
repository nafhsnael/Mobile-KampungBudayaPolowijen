import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/services/mobile_api_client.dart';
import '../../domain/entities/tour_activity.dart';
import '../../domain/repositories/tour_activity_repository.dart';

class TourGuideDataSource implements TourActivityRepository {
  TourGuideDataSource({
    MobileApiClient? apiClient,
    Future<SharedPreferences> Function()? preferencesLoader,
  })  : _apiClient = apiClient ?? MobileApiClient(),
        _preferencesLoader = preferencesLoader ?? SharedPreferences.getInstance;

  static const _cacheKey = 'ai_tour_guide_activities';
  final MobileApiClient _apiClient;
  final Future<SharedPreferences> Function() _preferencesLoader;

  @override
  Future<List<TourActivity>> loadActivities() async {
    final List<TourActivity> activities;
    try {
      final results = await Future.wait([
        _apiClient.getList('content/packages'),
        _apiClient.getList('content/routine-schedules'),
      ]);
      activities = <TourActivity>[
        ..._packages(results[0]),
        ..._routineSchedules(results[1]),
      ];
    } on StateError catch (error) {
      return _loadCached(error.message);
    } on Exception catch (error) {
      return _loadCached(error.toString());
    }

    final uniqueActivities = _removeDuplicateNames(activities);
    try {
      final preferences = await _preferencesLoader();
      final saved = await preferences.setString(
        _cacheKey,
        jsonEncode(uniqueActivities.map(_toJson).toList()),
      );
      if (!saved) debugPrint('Could not save AI tour-guide activity cache.');
    } on Exception catch (error) {
      debugPrint('Could not save AI tour-guide activity cache: $error');
    }
    return uniqueActivities;
  }

  Future<List<TourActivity>> _loadCached(String sourceError) async {
    try {
      final preferences = await _preferencesLoader();
      final cached = preferences.getString(_cacheKey);
      if (cached == null) {
        throw TourActivityDataException(
          'Data KBP tidak tersedia dan belum ada cache offline. $sourceError',
        );
      }

      final Object? decoded = jsonDecode(cached);
      if (decoded is! List) {
        throw const FormatException('Cache aktivitas KBP tidak valid.');
      }
      return _removeDuplicateNames(
        decoded.map(_fromJson).toList(growable: false),
      );
    } on TourActivityDataException {
      rethrow;
    } on FormatException {
      throw const TourActivityDataException(
        'Cache aktivitas KBP tidak valid.',
      );
    } on Exception {
      throw const TourActivityDataException(
        'Data KBP tidak tersedia dan cache offline tidak dapat dibaca.',
      );
    }
  }

  List<TourActivity> _removeDuplicateNames(List<TourActivity> activities) {
    final seenNames = <String>{};
    return activities
        .where((activity) => seenNames.add(activity.title.toLowerCase().trim()))
        .toList(growable: false);
  }

  Map<String, Object?> _toJson(TourActivity activity) {
    return {
      'title': activity.title,
      'description': activity.description,
      'durationMinutes': activity.durationMinutes,
      'interests': activity.interests.map((interest) => interest.name).toList(),
      'icon': activity.icon.name,
      'schedule': activity.schedule,
      'maxVisitors': activity.maxVisitors,
    };
  }

  TourActivity _fromJson(Object? value) {
    if (value is! Map<String, dynamic> ||
        value['title'] is! String ||
        value['description'] is! String ||
        value['durationMinutes'] is! int ||
        value['interests'] is! List ||
        !(value['interests'] as List).every((item) => item is String) ||
        value['icon'] is! String ||
        (value['schedule'] != null && value['schedule'] is! String) ||
        (value['maxVisitors'] != null && value['maxVisitors'] is! int)) {
      throw const FormatException('Cache aktivitas KBP tidak valid.');
    }

    final interestNames = (value['interests'] as List).cast<String>();
    final interestsByName = {
      for (final interest in TourInterest.values) interest.name: interest,
    };
    final interests = <TourInterest>{};
    for (final name in interestNames) {
      final interest = interestsByName[name];
      if (interest == null) {
        throw const FormatException('Cache aktivitas KBP tidak valid.');
      }
      interests.add(interest);
    }
    TourActivityIcon? icon;
    for (final candidate in TourActivityIcon.values) {
      if (candidate.name == value['icon']) {
        icon = candidate;
        break;
      }
    }
    if (icon == null) {
      throw const FormatException('Cache aktivitas KBP tidak valid.');
    }

    return TourActivity(
      title: value['title'] as String,
      description: value['description'] as String,
      durationMinutes: value['durationMinutes'] as int,
      interests: interests,
      icon: icon,
      schedule: value['schedule'] as String?,
      maxVisitors: value['maxVisitors'] as int?,
    );
  }

  List<TourActivity> _packages(List<Map<String, dynamic>> rows) {
    final activities = <TourActivity>[];
    for (final row in rows) {
      if (row['isActive'] != true && row['isActive'] != 1) continue;
      final activity = _activity(
        name: row['name'],
        description: row['description'],
        durationMinutes: _durationMinutes(row['duration']),
        maxVisitors: _capacity(row['capacity']),
      );
      if (activity != null) activities.add(activity);
    }
    return activities;
  }

  List<TourActivity> _routineSchedules(List<Map<String, dynamic>> rows) {
    final activities = <TourActivity>[];
    for (final row in rows) {
      final start = row['startTime']?.toString() ?? '';
      final end = row['endTime']?.toString() ?? '';
      final startMinute = _timeMinutes(start);
      final endMinute = _timeMinutes(end);
      if (startMinute < 0 || endMinute < 0) continue;
      final duration = endMinute > startMinute
          ? endMinute - startMinute
          : endMinute + 24 * 60 - startMinute;
      if (duration <= 0) continue;
      final day = row['day']?.toString() ?? '';
      final activity = _activity(
        name: row['name'],
        description: row['description'],
        durationMinutes: duration,
        schedule:
            [day, '$start–$end'].where((part) => part.isNotEmpty).join(' · '),
        maxVisitors: _capacity(row['capacity']),
      );
      if (activity != null) activities.add(activity);
    }
    return activities;
  }

  TourActivity? _activity({
    required Object? name,
    required Object? description,
    required int? durationMinutes,
    required int? maxVisitors,
    String? schedule,
  }) {
    final title = name?.toString().trim() ?? '';
    final summary = description?.toString().trim() ?? '';
    if (title.isEmpty || durationMinutes == null || durationMinutes <= 0) {
      return null;
    }

    final interests = _classifyInterests('$title $summary');
    if (interests.isEmpty) return null;
    return TourActivity(
      title: title,
      description: summary,
      durationMinutes: durationMinutes,
      interests: interests,
      icon: _iconFor('$title $summary'),
      schedule: schedule,
      maxVisitors: maxVisitors,
    );
  }

  int? _durationMinutes(Object? value) {
    if (value is! String) return null;
    final match = RegExp(
      r'^\s*(\d+(?:[.,]\d+)?)\s*(jam|hours?|hour|hr|menit|minutes?|mins?)\s*$',
      caseSensitive: false,
    ).firstMatch(value);
    if (match == null) return null;
    final amount = double.tryParse(match.group(1)!.replaceAll(',', '.'));
    if (amount == null) return null;
    final unit = match.group(2)!.toLowerCase();
    return (unit == 'jam' || unit.startsWith('h') ? amount * 60 : amount)
        .round();
  }

  int _timeMinutes(String value) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(value.trim());
    if (match == null) return -1;
    final hour = int.tryParse(match.group(1)!);
    final minute = int.tryParse(match.group(2)!);
    if (hour == null || minute == null || hour > 23 || minute > 59) return -1;
    return hour * 60 + minute;
  }

  int? _capacity(Object? value) {
    if (value is! String) return null;
    final match = RegExp(
      r'^\s*(?:maks(?:imal)?\s*)?(\d+)\s*(?:orang|pengunjung|people)?\s*$',
      caseSensitive: false,
    ).firstMatch(value);
    final capacity = match == null ? null : int.tryParse(match.group(1)!);
    return capacity != null && capacity > 0 ? capacity : null;
  }

  Set<TourInterest> _classifyInterests(String source) {
    final text = source.toLowerCase();
    final interests = <TourInterest>{};
    if (_containsAny(
        text, ['budaya', 'sejarah', 'tradisi', 'topeng', 'kampung'])) {
      interests.add(TourInterest.culture);
    }
    if (_containsAny(
        text, ['seni', 'tari', 'gamelan', 'musik', 'pertunjukan'])) {
      interests.add(TourInterest.arts);
    }
    if (_containsAny(
        text, ['batik', 'kerajinan', 'ukir', 'kriya', 'anyaman', 'topeng'])) {
      interests.add(TourInterest.crafts);
    }
    if (_containsAny(text, ['kuliner', 'masak', 'makanan', 'jajanan'])) {
      interests.add(TourInterest.culinary);
    }
    return interests;
  }

  bool _containsAny(String text, List<String> keywords) {
    return keywords.any(text.contains);
  }

  TourActivityIcon _iconFor(String source) {
    final text = source.toLowerCase();
    if (_containsAny(text, ['tari', 'seni', 'gamelan', 'pertunjukan'])) {
      return TourActivityIcon.dance;
    }
    if (_containsAny(text, ['topeng', 'sejarah', 'budaya'])) {
      return TourActivityIcon.mask;
    }
    if (_containsAny(text, ['batik', 'kerajinan', 'ukir', 'kriya'])) {
      return TourActivityIcon.craft;
    }
    if (_containsAny(text, ['kuliner', 'masak', 'makanan', 'jajanan'])) {
      return TourActivityIcon.food;
    }
    return TourActivityIcon.explore;
  }
}
