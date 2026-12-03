import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:polowijen_mobile/features/ai/domain/entities/tour_activity.dart';
import 'package:polowijen_mobile/features/ai/domain/repositories/gemini_client.dart';
import 'package:polowijen_mobile/features/ai/domain/repositories/tour_activity_repository.dart';
import 'package:polowijen_mobile/features/ai/domain/services/tour_guide_response_parser.dart';
import 'package:polowijen_mobile/features/ai/domain/usecases/create_tour_itinerary.dart';

void main() {
  const parser = TourGuideResponseParser();

  test('parses a valid itinerary JSON response', () {
    final itinerary = parser.parse(
      response: _validResponse,
      retrievedActivities: _activities,
      availableMinutes: 120,
      visitorCount: 3,
    );

    expect(itinerary.steps.map((step) => step.activity.title),
        ['Tur Topeng', 'Lokakarya Batik']);
    expect(itinerary.totalMinutes, 70);
    expect(itinerary.isFallback, isFalse);
    expect(itinerary.narration, 'Mulai dari seni, lalu mencoba membatik.');
  });

  test('rejects a name that is not in the retrieved KBP data', () {
    expect(
      () => parser.parse(
        response: _response(
          stops: [
            {
              'name': 'Museum Rekaan',
              'estimatedMinutes': 30,
              'reason': 'Sesuai minat.',
              'tips': 'Datang bersama rombongan.',
            },
          ],
          totalMinutes: 30,
        ),
        retrievedActivities: _activities,
        availableMinutes: 120,
        visitorCount: 3,
      ),
      throwsFormatException,
    );
  });

  test('rejects an itinerary whose total time exceeds the requested limit', () {
    expect(
      () => parser.parse(
        response: _response(
          stops: [
            _stop('Tur Topeng', 30),
            _stop('Lokakarya Batik', 30),
          ],
          totalMinutes: 70,
        ),
        retrievedActivities: _activities,
        availableMinutes: 60,
        visitorCount: 3,
      ),
      throwsFormatException,
    );
  });

  test('uses the rule-based itinerary when Gemini client fails', () async {
    final useCase = CreateTourItinerary(
      activityRepository: _FakeActivityRepository(_activities),
      geminiClient: _FailingGeminiClient(),
    );

    final itinerary = await useCase(
      availableMinutes: 120,
      visitorCount: 3,
      interests: {TourInterest.arts},
    );

    expect(itinerary.isFallback, isTrue);
    expect(itinerary.steps, hasLength(2));
    expect(itinerary.fallbackMessage, contains('offline/fallback'));
  });

  test('retries once when Gemini returns invalid JSON', () async {
    final geminiClient = _RetryingGeminiClient();
    final useCase = CreateTourItinerary(
      activityRepository: _FakeActivityRepository(_activities),
      geminiClient: geminiClient,
    );

    final itinerary = await useCase(
      availableMinutes: 120,
      visitorCount: 3,
      interests: {TourInterest.arts},
    );

    expect(geminiClient.calls, 2);
    expect(itinerary.isFallback, isFalse);
  });
}

const _activities = [
  TourActivity(
    title: 'Tur Topeng',
    description: 'Pengenalan seni tari topeng.',
    durationMinutes: 40,
    interests: {TourInterest.culture, TourInterest.arts},
    icon: TourActivityIcon.mask,
  ),
  TourActivity(
    title: 'Lokakarya Batik',
    description: 'Mengenal kerajinan batik.',
    durationMinutes: 40,
    interests: {TourInterest.crafts, TourInterest.arts},
    icon: TourActivityIcon.craft,
  ),
];

const _validResponse = '''
{
  "stops": [
    {
      "name": "Tur Topeng",
      "estimatedMinutes": 30,
      "reason": "Mengenalkan seni budaya setempat.",
      "tips": "Ikuti arahan pemandu untuk rombongan."
    },
    {
      "name": "Lokakarya Batik",
      "estimatedMinutes": 30,
      "reason": "Memberi pengalaman kerajinan.",
      "tips": "Pastikan alat tersedia untuk semua peserta."
    }
  ],
  "totalMinutes": 70,
  "narration": "Mulai dari seni, lalu mencoba membatik."
}
''';

String _response({
  required List<Map<String, Object>> stops,
  required int totalMinutes,
}) {
  return jsonEncode({
    'stops': stops,
    'totalMinutes': totalMinutes,
    'narration': 'Rencana kunjungan budaya.',
  });
}

Map<String, Object> _stop(String name, int minutes) {
  return {
    'name': name,
    'estimatedMinutes': minutes,
    'reason': 'Sesuai dengan minat.',
    'tips': 'Ikuti arahan pengelola.',
  };
}

class _FakeActivityRepository implements TourActivityRepository {
  _FakeActivityRepository(this.activities);

  final List<TourActivity> activities;

  @override
  Future<List<TourActivity>> loadActivities() async => activities;
}

class _FailingGeminiClient implements GeminiClient {
  @override
  Future<String> generateContent(String prompt) {
    throw const GeminiClientException('test failure');
  }
}

class _RetryingGeminiClient implements GeminiClient {
  int calls = 0;

  @override
  Future<String> generateContent(String prompt) async {
    calls++;
    return calls == 1 ? '{}' : _validResponse;
  }
}
