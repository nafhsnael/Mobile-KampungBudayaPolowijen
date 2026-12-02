import 'package:flutter_test/flutter_test.dart';
import 'package:polowijen_mobile/features/tour_guide/domain/entities/tour_activity.dart';
import 'package:polowijen_mobile/features/tour_guide/domain/services/tour_guide_planner.dart';

void main() {
  test('itinerary stays empty until activities are configured from real data', () {
    final itinerary = TourGuidePlanner.create(
      availableMinutes: 120,
      visitorCount: 3,
      interests: {TourInterest.culture, TourInterest.arts},
    );

    expect(itinerary.visitorCount, 3);
    expect(itinerary.availableMinutes, 120);
    expect(itinerary.steps, isEmpty);
    expect(itinerary.totalMinutes, 0);
  });

  test('empty source data does not produce a made-up activity', () {
    final itinerary = TourGuidePlanner.create(
      availableMinutes: 60,
      visitorCount: 2,
      interests: {TourInterest.culinary},
    );

    expect(itinerary.steps, isEmpty);
  });
}
