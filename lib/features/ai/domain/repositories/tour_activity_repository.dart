import '../entities/tour_activity.dart';

abstract interface class TourActivityRepository {
  Future<List<TourActivity>> loadActivities();
}

class TourActivityDataException implements Exception {
  const TourActivityDataException(this.message);

  final String message;
}
