import 'dart:convert';

import '../entities/tour_activity.dart';
import 'tour_guide_planner.dart';

class TourGuideResponseParser {
  const TourGuideResponseParser();

  // Validate the exact output shape and all generated names/times against retrieval.
  TourItinerary parse({
    required String response,
    required List<TourActivity> retrievedActivities,
    required int availableMinutes,
    required int visitorCount,
  }) {
    final Object? decoded;
    try {
      decoded = jsonDecode(response);
    } on FormatException {
      rethrow;
    }

    if (decoded is! Map<String, dynamic> ||
        !_hasExactKeys(decoded, {'stops', 'totalMinutes', 'narration'}) ||
        decoded['stops'] is! List ||
        decoded['totalMinutes'] is! int ||
        decoded['narration'] is! String) {
      throw const FormatException('Skema JSON itinerary tidak valid.');
    }

    final activitiesByName = {
      for (final activity in retrievedActivities) activity.title: activity,
    };
    final rawStops = decoded['stops'] as List;
    final steps = <TourItineraryStep>[];
    final seenNames = <String>{};
    var elapsedMinutes = 0;

    for (final rawStop in rawStops) {
      if (rawStop is! Map<String, dynamic> ||
          !_hasExactKeys(
            rawStop,
            {'name', 'estimatedMinutes', 'reason', 'tips'},
          ) ||
          rawStop['name'] is! String ||
          rawStop['estimatedMinutes'] is! int ||
          rawStop['reason'] is! String ||
          rawStop['tips'] is! String) {
        throw const FormatException('Format stop itinerary tidak valid.');
      }

      final name = rawStop['name'] as String;
      final minutes = rawStop['estimatedMinutes'] as int;
      final reason = (rawStop['reason'] as String).trim();
      final tips = (rawStop['tips'] as String).trim();
      final activity = activitiesByName[name];
      if (activity == null ||
          !seenNames.add(name) ||
          minutes <= 0 ||
          minutes > activity.durationMinutes ||
          reason.isEmpty ||
          tips.isEmpty) {
        throw const FormatException(
          'Stop tidak sesuai dengan data KBP yang di-retrieve.',
        );
      }

      final travelMinutes =
          steps.isEmpty ? 0 : TourGuidePlanner.transferMinutes;
      final startMinute = elapsedMinutes + travelMinutes;
      final endMinute = startMinute + minutes;
      steps.add(
        TourItineraryStep(
          activity: activity,
          startMinute: startMinute,
          endMinute: endMinute,
          travelBeforeMinutes: travelMinutes,
          reason: reason,
          tips: tips,
        ),
      );
      elapsedMinutes = endMinute;
    }

    final totalMinutes = decoded['totalMinutes'] as int;
    final narration = (decoded['narration'] as String).trim();
    if (steps.isEmpty ||
        totalMinutes != elapsedMinutes ||
        totalMinutes > availableMinutes ||
        narration.isEmpty) {
      throw const FormatException(
        'Total durasi atau narasi itinerary tidak valid.',
      );
    }

    return TourItinerary(
      visitorCount: visitorCount,
      availableMinutes: availableMinutes,
      steps: List.unmodifiable(steps),
      totalMinutes: totalMinutes,
      narration: narration,
    );
  }

  bool _hasExactKeys(Map<String, dynamic> value, Set<String> expected) {
    return value.length == expected.length && expected.every(value.containsKey);
  }
}
