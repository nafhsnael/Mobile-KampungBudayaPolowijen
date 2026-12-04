import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:polowijen_mobile/core/config/api_config.dart';
import 'package:polowijen_mobile/core/services/mobile_api_client.dart';

void main() {
  test('uses the single production API base URL on every platform', () {
    expect(
      ApiConfig.baseUrl,
      'https://back-end-kampung-budaya-polowijen-three.vercel.app/api',
    );
  });

  test('PUT sends JSON and the bearer token', () async {
    final client = MobileApiClient(
      client: MockClient((request) async {
        expect(request.method, 'PUT');
        expect(request.url.path, '/api/users/profile');
        expect(request.headers['authorization'], 'Bearer session-token');
        expect(request.headers['content-type'], 'application/json');
        expect(jsonDecode(request.body), {'fullName': 'New Name'});
        return http.Response(
          jsonEncode({'success': true, 'data': null}),
          200,
        );
      }),
    );

    await client.putResult(
      'users/profile',
      body: {'fullName': 'New Name'},
      accessToken: 'session-token',
    );
  });

  test('paged list sends page parameters and parses items and metadata',
      () async {
    final client = MobileApiClient(
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/reviews');
        expect(request.url.queryParameters, {'page': '2', 'per_page': '10'});
        expect(request.headers['authorization'], 'Bearer session-token');
        return http.Response(
          jsonEncode({
            'success': true,
            'data': [
              {'id': 'review-1'},
            ],
            'meta': {'hasMore': true},
          }),
          200,
        );
      }),
    );

    final page = await client.getListPage(
      'reviews',
      page: 2,
      perPage: 10,
      accessToken: 'session-token',
    );

    expect(page.items, [
      {'id': 'review-1'},
    ]);
    expect(page.meta['hasMore'], isTrue);
    client.dispose();
  });

  test('maps unauthorized responses to a typed API error', () async {
    final client = MobileApiClient(
      client: MockClient((_) async {
        return http.Response(
          jsonEncode({'message': 'Token tidak valid'}),
          401,
        );
      }),
    );

    await expectLater(
      client.getData('users/profile'),
      throwsA(
        isA<ApiException>()
            .having((error) => error.type, 'type', ApiErrorType.unauthorized)
            .having((error) => error.statusCode, 'statusCode', 401),
      ),
    );
  });

  test('maps forbidden, missing, and server failures to distinct errors',
      () async {
    for (final (statusCode, errorType) in [
      (403, ApiErrorType.forbidden),
      (404, ApiErrorType.notFound),
      (500, ApiErrorType.server),
    ]) {
      final client = MobileApiClient(
        client: MockClient((_) async {
          return http.Response(
            jsonEncode({'message': 'API error'}),
            statusCode,
          );
        }),
      );

      await expectLater(
        client.getData('events'),
        throwsA(
          isA<ApiException>()
              .having((error) => error.type, 'type', errorType)
              .having((error) => error.statusCode, 'statusCode', statusCode),
        ),
      );
      client.dispose();
    }
  });

  test('rejects a successful response with malformed JSON', () async {
    final client = MobileApiClient(
      client: MockClient((_) async => http.Response('not-json', 200)),
    );

    await expectLater(
      client.getData('events'),
      throwsA(
        isA<ApiException>()
            .having((error) => error.type, 'type', ApiErrorType.invalidResponse)
            .having((error) => error.statusCode, 'statusCode', 200),
      ),
    );
    client.dispose();
  });
}
