import '../domain/entities/package_entities.dart';
import '../../../core/services/mobile_api_client.dart';

class PackageRepository {
  PackageRepository({MobileApiClient? apiClient})
      : _apiClient = apiClient ?? MobileApiClient();

  final MobileApiClient _apiClient;

  Future<List<VisitPackage>> getPackages() async {
    final rows = await _apiClient.getList('content/packages');
    return rows
        .map((row) {
          final description = row['description']?.toString() ?? '';
          return VisitPackage(
            id: row['id']?.toString(),
            name: row['name']?.toString() ?? '',
            description: description,
            pricePerPerson:
                (num.tryParse(row['price']?.toString() ?? '') ?? 0).round(),
            duration: row['duration']?.toString() ?? '',
            facilities: const [],
            imageAsset: row['imageUrl']?.toString(),
            isActive: row['isActive'] == true || row['isActive'] == 1,
          );
        })
        .where((package) => package.isActive)
        .toList();
  }

  Future<List<RoutineActivity>> getActivities() async {
    final rows = await _apiClient.getList('content/routine-schedules');
    return rows.map((row) {
      final start = row['startTime']?.toString() ?? '';
      final end = row['endTime']?.toString() ?? '';
      return RoutineActivity(
        id: row['id']?.toString(),
        name: row['name']?.toString() ?? '',
        day: row['day']?.toString() ?? '',
        time: [start, end].where((time) => time.isNotEmpty).join('–'),
        description: row['description']?.toString() ?? '',
        imageAsset: row['imageUrl']?.toString(),
      );
    }).toList();
  }
}
