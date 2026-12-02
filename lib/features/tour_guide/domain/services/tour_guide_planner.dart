import '../entities/tour_activity.dart';

class TourGuidePlanner {
  static const transferMinutes = 10;

  static const activities = <TourActivity>[];

  static TourItinerary create({
    required int availableMinutes,
    required int visitorCount,
    required Set<TourInterest> interests,
  }) {
    if (availableMinutes <= 0) {
      throw ArgumentError.value(availableMinutes, 'availableMinutes');
    }
    if (visitorCount <= 0) {
      throw ArgumentError.value(visitorCount, 'visitorCount');
    }
    if (interests.isEmpty) {
      throw ArgumentError.value(interests, 'interests');
    }

    final rankedActivities = activities
        .where((activity) =>
            activity.interests.any((interest) => interests.contains(interest)))
        .toList()
      ..sort((first, second) {
        final scoreComparison = _score(second, interests).compareTo(
          _score(first, interests),
        );
        if (scoreComparison != 0) return scoreComparison;
        return activities.indexOf(first).compareTo(activities.indexOf(second));
      });

    final steps = <TourItineraryStep>[];
    var elapsedMinutes = 0;
    for (final activity in rankedActivities) {
      final travelMinutes = steps.isEmpty ? 0 : transferMinutes;
      final startMinute = elapsedMinutes + travelMinutes;
      final endMinute = startMinute + activity.durationMinutes;
      if (endMinute > availableMinutes) continue;

      steps.add(
        TourItineraryStep(
          activity: activity,
          startMinute: startMinute,
          endMinute: endMinute,
          travelBeforeMinutes: travelMinutes,
        ),
      );
      elapsedMinutes = endMinute;
    }

    return TourItinerary(
      visitorCount: visitorCount,
      availableMinutes: availableMinutes,
      steps: List.unmodifiable(steps),
      totalMinutes: elapsedMinutes,
    );
  }

  static int _score(TourActivity activity, Set<TourInterest> interests) {
    return activity.interests
        .where((interest) => interests.contains(interest))
        .length;
  }
}
