import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:polowijen_mobile/core/services/mobile_api_client.dart';
import 'package:polowijen_mobile/features/event/data/event_repository.dart';
import 'package:polowijen_mobile/features/package/data/package_repository.dart';
import 'package:polowijen_mobile/features/umkm/data/umkm_repository.dart';

void main() {
  test('events are loaded from the production public events API', () async {
    final client = MobileApiClient(
      client: MockClient((request) async {
        expect(request.url.path, endsWith('/api/events'));
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': 'event-1',
                'name': 'Festival Budaya',
                'iconKey': 'dance',
                'description': 'Kegiatan budaya Polowijen.',
                'eventDate': '2026-12-10',
                'capacity': '75 Orang',
                'price': 'Gratis',
                'posterUrl': 'https://example.com/poster.jpg',
                'status': 'Ongoing',
              },
            ],
          }),
          200,
        );
      }),
    );

    final events = await EventRepository(apiClient: client).getEvents();

    expect(events, hasLength(1));
    expect(events.single.name, 'Festival Budaya');
    expect(events.single.iconKey, 'dance');
    expect(events.single.date, DateTime(2026, 12, 10));
    expect(events.single.quota, 75);
    expect(events.single.formattedCapacity, '75 Orang');
    expect(events.single.formattedPrice, 'Gratis');
    expect(events.single.status, 'Ongoing');
    expect(events.single.imagePath, 'https://example.com/poster.jpg');
  });

  test('packages and routine schedules map admin-managed fields', () async {
    final client = MobileApiClient(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/content/packages')) {
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'id': 'package-1',
                  'name': 'Paket Budaya',
                  'description': 'Tur budaya Polowijen.',
                  'duration': '3 jam',
                  'price': 50000,
                  'imageUrl': 'https://example.com/package.jpg',
                  'isActive': true,
                },
                {
                  'id': 'package-2',
                  'name': 'Paket Nonaktif',
                  'description': '',
                  'duration': '',
                  'price': 0,
                  'isActive': false,
                },
              ],
            }),
            200,
          );
        }
        expect(request.url.path, endsWith('/content/routine-schedules'));
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': 'schedule-1',
                'name': 'Sarasehan',
                'day': 'Jumat',
                'startTime': '19:00',
                'endTime': '21:00',
                'description': 'Diskusi budaya.',
                'imageUrl': 'https://example.com/schedule.jpg',
              },
            ],
          }),
          200,
        );
      }),
    );

    final repository = PackageRepository(apiClient: client);
    final packages = await repository.getPackages();
    final schedules = await repository.getActivities();

    expect(packages, hasLength(1));
    expect(packages.single.name, 'Paket Budaya');
    expect(packages.single.description, 'Tur budaya Polowijen.');
    expect(packages.single.pricePerPerson, 50000);
    expect(packages.single.imageAsset, 'https://example.com/package.jpg');
    expect(schedules.single.day, 'Jumat');
    expect(schedules.single.time, '19:00–21:00');
    expect(schedules.single.imageAsset, 'https://example.com/schedule.jpg');
  });

  test('UMKM product list reads all pages and production image fields',
      () async {
    final requestedPages = <String>[];
    final client = MobileApiClient(
      client: MockClient((request) async {
        requestedPages.add(request.url.queryParameters['page']!);
        final page = request.url.queryParameters['page'];
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': 'umkm-$page',
                'name': 'Produk $page',
                'description': 'Produk UMKM.',
                'category': 'Kerajinan',
                'price': page == '1' ? 35000 : 45000,
                'imageUrl': 'https://example.com/$page.jpg',
                'whatsapp_number': '628111111111',
              },
            ],
            'meta': {'page': int.parse(page!), 'per_page': 50, 'total': 2},
          }),
          200,
        );
      }),
    );

    final products = await UmkmRepository(apiClient: client).getProducts();

    expect(requestedPages, ['1', '2']);
    expect(products, hasLength(2));
    expect(products.last.name, 'Produk 2');
    expect(products.last.price, 45000);
    expect(products.last.whatsappNumber, '628111111111');
    expect(products.last.imageUrl, 'https://example.com/2.jpg');
  });
}
