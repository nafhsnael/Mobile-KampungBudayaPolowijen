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
                'fullName': 'Visitor',
                'email': 'visitor@example.test',
              },
              'accessToken': 'signed-token',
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

  test('registration reports that the production API does not provide it',
      () async {
    var requestCount = 0;
    final apiClient = MobileApiClient(
      client: MockClient((request) async {
        requestCount++;
        fail('Registration must not call an endpoint absent from production.');
      }),
    );

    await expectLater(
      AuthRepository(apiClient: apiClient).register(
        name: 'Visitor',
        email: 'visitor@example.test',
        password: 'secret123',
      ),
      throwsA(isA<ApiException>()),
    );

    expect(requestCount, 0);
  });
}
