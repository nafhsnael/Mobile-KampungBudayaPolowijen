import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:polowijen_mobile/core/services/mobile_api_client.dart';
import 'package:polowijen_mobile/core/utils/session_storage.dart';
import 'package:polowijen_mobile/features/auth/data/auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('login sends credentials and persists the API session token', () async {
    final apiClient = MobileApiClient(
      client: MockClient((request) async {
        expect(request.url.path, endsWith('/auth/login'));
        expect(jsonDecode(request.body), {
          'email': 'visitor@example.test',
          'password': 'secret123',
        });
        return http.Response(
          jsonEncode({
            'data': {
              'user': {
                'name': 'Visitor',
                'email': 'visitor@example.test',
              },
              'access_token': 'signed-token',
            },
          }),
          200,
        );
      }),
    );

    final session = await AuthRepository(apiClient: apiClient).login(
      email: 'visitor@example.test',
      password: 'secret123',
    );

    expect(session?.name, 'Visitor');
    expect(session?.token, 'signed-token');
    expect(await SessionStorage.getAccessToken(), 'signed-token');
    expect(await SessionStorage.getEmail(), 'visitor@example.test');
  });

  test('registration creates the database account then obtains a login token',
      () async {
    var requestCount = 0;
    final apiClient = MobileApiClient(
      client: MockClient((request) async {
        requestCount++;
        if (request.url.path.endsWith('/auth/register')) {
          expect(jsonDecode(request.body), {
            'name': 'Visitor',
            'email': 'visitor@example.test',
            'password': 'secret123',
            'passwordConfirmation': 'secret123',
          });
          return http.Response(
            jsonEncode({'data': {'user': {'id': 'user-id'}}}),
            201,
          );
        }
        expect(request.url.path, endsWith('/auth/login'));
        return http.Response(
          jsonEncode({
            'data': {
              'user': {'name': 'Visitor', 'email': 'visitor@example.test'},
              'access_token': 'signed-token',
            },
          }),
          200,
        );
      }),
    );

    final session = await AuthRepository(apiClient: apiClient).register(
      name: 'Visitor',
      email: 'visitor@example.test',
      password: 'secret123',
    );

    expect(requestCount, 2);
    expect(session?.token, 'signed-token');
    expect(await SessionStorage.getAccessToken(), 'signed-token');
  });
}
