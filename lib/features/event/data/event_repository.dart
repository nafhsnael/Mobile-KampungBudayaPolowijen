import '../domain/entities/cultural_event.dart';
import '../../../core/services/mobile_api_client.dart';

class EventRepository {
  EventRepository({MobileApiClient? apiClient})
      : _apiClient = apiClient ?? MobileApiClient();

  final MobileApiClient _apiClient;

  Future<List<CulturalEvent>> getEvents() async {
    final rows = await _apiClient.getList('events');
    return rows.map((row) {
      final name = row['name']?.toString() ?? '';
      final description = row['description']?.toString() ?? '';
      final capacity = row['capacity']?.toString() ?? '';
      final price = row['price']?.toString() ?? '';
      final date = DateTime.tryParse(row['eventDate']?.toString() ?? '');
      if (row['id'] == null || name.isEmpty || date == null) {
        throw StateError('Format data event dari API tidak sesuai.');
      }
      return CulturalEvent(
        id: row['id']?.toString(),
        iconKey: row['iconKey']?.toString() ?? 'event',
        name: name,
        subtitle: description,
        shortDescription: description,
        description: description,
        imagePath: row['posterUrl']?.toString() ?? '',
        date: date,
        quota: _parseInteger(capacity),
        price: _parseInteger(price),
        capacity: capacity,
        ticketPrice: price,
        status: row['status']?.toString() ?? 'Upcoming',
      );
    }).toList();
  }

  int? _parseInteger(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.isNotEmpty) return int.tryParse(digits);
    return value.trim().isNotEmpty ? 0 : null;
  }
}
