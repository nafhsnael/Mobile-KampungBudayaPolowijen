import '../entities/tour_activity.dart';
import '../repositories/gemini_client.dart';
import '../repositories/tour_activity_repository.dart';
import '../services/tour_guide_planner.dart';
import '../services/tour_guide_prompt_builder.dart';
import '../services/tour_guide_response_parser.dart';

class CreateTourItinerary {
  CreateTourItinerary({
    required TourActivityRepository activityRepository,
    required GeminiClient geminiClient,
    TourGuidePromptBuilder promptBuilder = const TourGuidePromptBuilder(),
    TourGuideResponseParser responseParser = const TourGuideResponseParser(),
  })  : _activityRepository = activityRepository,
        _geminiClient = geminiClient,
        _promptBuilder = promptBuilder,
        _responseParser = responseParser;

  final TourActivityRepository _activityRepository;
  final GeminiClient _geminiClient;
  final TourGuidePromptBuilder _promptBuilder;
  final TourGuideResponseParser _responseParser;

  Future<TourItinerary> call({
    required int availableMinutes,
    required int visitorCount,
    required Set<TourInterest> interests,
  }) async {
    final List<TourActivity> activities;
    try {
      activities = await _activityRepository.loadActivities();
    } on TourActivityDataException {
      return _fallback(
        activities: const [],
        availableMinutes: availableMinutes,
        visitorCount: visitorCount,
        interests: interests,
      );
    }

    final fallback = _fallback(
      activities: activities,
      availableMinutes: availableMinutes,
      visitorCount: visitorCount,
      interests: interests,
    );
    if (fallback.steps.isEmpty) return fallback;

    final contextActivities =
        fallback.steps.map((step) => step.activity).toList(growable: false);
    String? correction;
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final response = await _geminiClient.generateContent(
          _promptBuilder.build(
            availableMinutes: availableMinutes,
            visitorCount: visitorCount,
            interests: interests,
            activities: contextActivities,
            correction: correction,
          ),
        );
        return _responseParser.parse(
          response: response,
          retrievedActivities: contextActivities,
          availableMinutes: availableMinutes,
          visitorCount: visitorCount,
        );
      } on FormatException catch (error) {
        correction = error.message;
      } on GeminiClientException {
        return fallback;
      }
    }

    return fallback;
  }

  TourItinerary _fallback({
    required List<TourActivity> activities,
    required int availableMinutes,
    required int visitorCount,
    required Set<TourInterest> interests,
  }) {
    return TourGuidePlanner.createFromActivities(
      activities: activities,
      availableMinutes: availableMinutes,
      visitorCount: visitorCount,
      interests: interests,
    );
  }
}
