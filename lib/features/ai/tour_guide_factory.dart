import 'data/datasources/gemini_rest_client.dart';
import 'data/datasources/tour_guide_data_source.dart';
import 'domain/usecases/create_tour_itinerary.dart';

class TourGuideFactory {
  const TourGuideFactory._();

  static CreateTourItinerary createUseCase() {
    return CreateTourItinerary(
      activityRepository: TourGuideDataSource(),
      geminiClient: GeminiRestClient(),
    );
  }
}
