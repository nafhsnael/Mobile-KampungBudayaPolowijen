import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class MobileApiClient {
  MobileApiClient({http.Client? client}) : _client = client ?? http.Client();

  static const _configuredBaseUrl = String.fromEnvironment(
    'MOBILE_API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5001/api/v1',
  );

  final http.Client _client;

  static String get _baseUrl {
    if (kIsWeb) return 'http://localhost:5001/api/v1';
    return _configuredBaseUrl;
  }

  Future<Map<String, dynamic>> getData(
    String path, {
    String? accessToken,
  }) =>
      _requestData('GET', path, accessToken: accessToken);

  Future<Map<String, dynamic>> postData(
    String path, {
    Map<String, dynamic>? body,
    String? accessToken,
  }) =>
      _requestData('POST', path, body: body, accessToken: accessToken);

  Future<Map<String, dynamic>> patchData(
    String path, {
    Map<String, dynamic>? body,
    String? accessToken,
  }) =>
      _requestData('PATCH', path, body: body, accessToken: accessToken);

  Future<Map<String, dynamic>> putData(
    String path, {
    Map<String, dynamic>? body,
    String? accessToken,
  }) =>
      _requestData('PUT', path, body: body, accessToken: accessToken);

  Future<Object?> postResult(
    String path, {
    Map<String, dynamic>? body,
    String? accessToken,
  }) =>
      _requestResult('POST', path, body: body, accessToken: accessToken);

  Future<Object?> putResult(
    String path, {
    Map<String, dynamic>? body,
    String? accessToken,
  }) =>
      _requestResult('PUT', path, body: body, accessToken: accessToken);

  Future<Map<String, dynamic>> _requestData(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? accessToken,
  }) async {
    final data = await _requestResult(
      method,
      path,
      body: body,
      accessToken: accessToken,
    );
    if (data is! Map) {
      throw StateError('Format data dari API tidak sesuai.');
    }
    return Map<String, dynamic>.from(data);
  }

  Future<Object?> _requestResult(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? accessToken,
  }) async {
    final baseUrl = _baseUrl.replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.parse('$baseUrl/$path');
    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) headers['Content-Type'] = 'application/json';
    if (accessToken != null) {
      headers['Authorization'] = 'Bearer $accessToken';
    }

    final http.Response response;
    try {
      final request = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) request.body = jsonEncode(body);
      final streamed =
          await _client.send(request).timeout(const Duration(seconds: 15));
      response = await http.Response.fromStream(streamed);
    } on http.ClientException {
      throw StateError('Tidak dapat terhubung ke server API.');
    } on SocketException {
      throw StateError('Tidak dapat terhubung ke server API.');
    } on TimeoutException {
      throw StateError('Permintaan ke server API melewati batas waktu.');
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw StateError('Respons API tidak valid (${response.statusCode}).');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map<String, dynamic>
          ? decoded['message']?.toString()
          : null;
      throw StateError(message ?? 'API gagal (${response.statusCode}).');
    }
    if (decoded is! Map<String, dynamic> || !decoded.containsKey('data')) {
      throw StateError('Format data dari API tidak sesuai.');
    }
    return decoded['data'];
  }

  Future<List<Map<String, dynamic>>> getList(String path) async {
    final baseUrl = _baseUrl.replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.parse('$baseUrl/$path');
    final response = await _client.get(uri, headers: const {
      'Accept': 'application/json'
    }).timeout(const Duration(seconds: 15));

    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw StateError('Respons API tidak valid (${response.statusCode}).');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map<String, dynamic>
          ? decoded['message']?.toString()
          : null;
      throw StateError(message ?? 'API gagal (${response.statusCode}).');
    }
    if (decoded is! Map<String, dynamic> || decoded['data'] is! List) {
      throw StateError('Format data dari API tidak sesuai.');
    }

    return (decoded['data'] as List).map((item) {
      if (item is! Map) {
        throw StateError('Format item dari API tidak sesuai.');
      }
      return Map<String, dynamic>.from(item);
    }).toList();
  }

  Future<List<Map<String, dynamic>>> getAllUmkm() async {
    final products = <Map<String, dynamic>>[];
    var page = 1;
    int? total;

    do {
      final baseUrl = _baseUrl.replaceFirst(RegExp(r'/+$'), '');
      final uri = Uri.parse('$baseUrl/umkm').replace(
        queryParameters: {'page': '$page', 'per_page': '50'},
      );
      final response = await _client.get(uri, headers: const {
        'Accept': 'application/json'
      }).timeout(const Duration(seconds: 15));
      final Object? decoded;
      try {
        decoded = jsonDecode(response.body);
      } on FormatException {
        throw StateError('Respons API tidak valid (${response.statusCode}).');
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final message = decoded is Map<String, dynamic>
            ? decoded['message']?.toString()
            : null;
        throw StateError(message ?? 'API gagal (${response.statusCode}).');
      }
      if (decoded is! Map<String, dynamic> || decoded['data'] is! List) {
        throw StateError('Format data dari API tidak sesuai.');
      }

      final data = (decoded['data'] as List).map((item) {
        if (item is! Map) {
          throw StateError('Format item dari API tidak sesuai.');
        }
        return Map<String, dynamic>.from(item);
      });
      products.addAll(data);

      final meta = decoded['meta'];
      if (meta is Map<String, dynamic>) {
        total = int.tryParse(meta['total'].toString()) ?? products.length;
      } else {
        total = products.length;
      }
      page++;
    } while (products.length < total);

    return products;
  }
}
