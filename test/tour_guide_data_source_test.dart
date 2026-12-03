import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:polowijen_mobile/core/services/mobile_api_client.dart';
import 'package:polowijen_mobile/features/ai/data/datasources/tour_guide_data_source.dart';
import 'package:polowijen_mobile/features/ai/domain/entities/tour_activity.dart';
import 'package:polowijen_mobile/features/ai/domain/services/tour_guide_planner.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('maps KBP package and routine API records for rule-based retrieval',
      () async {
    final client = MockClient((request) async {
      if (request.url.path.endsWith('/content/packages')) {
        return http.Response(
          jsonEncode({
            'data': [
              {
                'name': 'Paket Budaya',
                'description': 'Pengenalan tari topeng Polowijen.',
                'duration': '2 jam',
                'capacity': '10 Orang',
                'isActive': true,
              },
              {
                'name': 'Paket Nonaktif',
                'description': 'Paket budaya',
                'duration': '1 jam',
                'isActive': false,
              },
            ],
          }),
          200,
        );
      }
      return http.Response(
        jsonEncode({
          'data': [
            {
              'name': 'Lokakarya Batik',
              'description': 'Kerajinan batik Polowijen.',
              'day': 'Jumat',
              'startTime': '19:00',
              'endTime': '20:00',
              'capacity': '2 Orang',
            },
          ],
        }),
        200,
      );
    });
    final source =
        TourGuideDataSource(apiClient: MobileApiClient(client: client));

    final activities = await source.loadActivities();
    final itinerary = TourGuidePlanner.createFromActivities(
      activities: activities,
      availableMinutes: 120,
      visitorCount: 3,
      interests: {TourInterest.culture, TourInterest.crafts},
    );

    expect(activities, hasLength(2));
    expect(activities.first.durationMinutes, 120);
    expect(activities.first.maxVisitors, 10);
    expect(activities.last.durationMinutes, 60);
    expect(activities.last.schedule, 'Jumat · 19:00–20:00');
    expect(
        itinerary.steps.map((step) => step.activity.title), ['Paket Budaya']);
  });

  test('uses the last cached KBP records when content API is offline',
      () async {
    final onlineSource = TourGuideDataSource(
      apiClient: MobileApiClient(
        client: MockClient((request) async {
          if (request.url.path.endsWith('/content/packages')) {
            return http.Response(
              jsonEncode({
                'data': [
                  {
                    'name': 'Paket Budaya',
                    'description': 'Pengenalan budaya Polowijen.',
                    'duration': '2 jam',
                    'capacity': '10 Orang',
                    'isActive': true,
                  },
                ],
              }),
              200,
            );
          }
          return http.Response(jsonEncode({'data': []}), 200);
        }),
      ),
    );
    final savedActivities = await onlineSource.loadActivities();

    final offlineSource = TourGuideDataSource(
      apiClient: MobileApiClient(
        client: MockClient(
          (_) async => throw http.ClientException('offline'),
        ),
      ),
    );
    final cachedActivities = await offlineSource.loadActivities();

    expect(cachedActivities, hasLength(1));
    expect(cachedActivities.single.title, savedActivities.single.title);
    expect(cachedActivities.single.maxVisitors, 10);
  });
}
