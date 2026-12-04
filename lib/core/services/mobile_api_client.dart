import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

enum ApiErrorType {
  connection,
  timeout,
  corsOrNetwork,
  unauthorized,
  forbidden,
  notFound,
  server,
  invalidResponse,
  http,
  unsupported,
}

class ApiException implements Exception {
  const ApiException(
    this.message, {
    required this.type,
    this.statusCode,
  });

  final String message;
  final ApiErrorType type;
  final int? statusCode;

  @override
  String toString() => message;
}

class MobileApiClient {
  MobileApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  // ==========================================
  // API METHODS
  // ==========================================

  Future<Map<String, dynamic>> getData(
    String path, {
    String? accessToken,
  }) {
    return _requestData(
      'GET',
      path,
      accessToken: accessToken,
    );
  }

  Future<Map<String, dynamic>> postData(
    String path, {
    Map<String, dynamic>? body,
    String? accessToken,
  }) {
    return _requestData(
      'POST',
      path,
      body: body,
      accessToken: accessToken,
    );
  }

  Future<Map<String, dynamic>> patchData(
    String path, {
    Map<String, dynamic>? body,
    String? accessToken,
  }) {
    return _requestData(
      'PATCH',
      path,
      body: body,
      accessToken: accessToken,
    );
  }

  Future<Map<String, dynamic>> putData(
    String path, {
    Map<String, dynamic>? body,
    String? accessToken,
  }) {
    return _requestData(
      'PUT',
      path,
      body: body,
      accessToken: accessToken,
    );
  }

  Future<Object?> postResult(
    String path, {
    Map<String, dynamic>? body,
    String? accessToken,
  }) {
    return _requestResult(
      'POST',
      path,
      body: body,
      accessToken: accessToken,
    );
  }

  Future<Object?> putResult(
    String path, {
    Map<String, dynamic>? body,
    String? accessToken,
  }) {
    return _requestResult(
      'PUT',
      path,
      body: body,
      accessToken: accessToken,
    );
  }

  // ==========================================
  // REQUEST DATA
  // ==========================================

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
      throw const ApiException(
        'Format data dari API tidak sesuai.',
        type: ApiErrorType.invalidResponse,
      );
    }

    return Map<String, dynamic>.from(data);
  }

  // ==========================================
  // REQUEST RESULT
  // ==========================================

  Future<Object?> _requestResult(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? accessToken,
  }) async {
    final envelope = await _send(
      method,
      path,
      body: body,
      accessToken: accessToken,
    );
    return envelope['data'];
  }

  // ==========================================
  // GET LIST
  // ==========================================

  Future<List<Map<String, dynamic>>> getList(
    String path, {
    String? accessToken,
  }) async {
    final envelope = await _send(
      'GET',
      path,
      accessToken: accessToken,
    );
    final data = envelope['data'];
    if (data is! List) {
      throw const ApiException(
        'Format daftar data dari API tidak sesuai.',
        type: ApiErrorType.invalidResponse,
      );
    }

    return data.map((item) {
      if (item is! Map) {
        throw const ApiException(
          'Format item dari API tidak sesuai.',
          type: ApiErrorType.invalidResponse,
        );
      }

      return Map<String, dynamic>.from(item);
    }).toList();
  }

  // ==========================================
  // GET ALL UMKM WITH PAGINATION
  // ==========================================

  Future<List<Map<String, dynamic>>> getAllUmkm() async {
    final products = <Map<String, dynamic>>[];

    var page = 1;
    var total = 0;

    do {
      final envelope = await _send(
        'GET',
        'umkm',
        queryParameters: {
          'page': '$page',
          'per_page': '50',
        },
      );
      final pageData = envelope['data'];
      if (pageData is! List) {
        throw const ApiException(
          'Format data UMKM dari API tidak sesuai.',
          type: ApiErrorType.invalidResponse,
        );
      }

      final data = pageData.map((item) {
        if (item is! Map) {
          throw const ApiException(
            'Format item UMKM dari API tidak sesuai.',
            type: ApiErrorType.invalidResponse,
          );
        }

        return Map<String, dynamic>.from(item);
      });

      products.addAll(data);

      final meta = envelope['meta'];

      if (meta is Map) {
        total = int.tryParse(
              meta['total']?.toString() ?? '',
            ) ??
            products.length;
      } else {
        total = products.length;
      }

      // Mencegah pagination berjalan tanpa akhir.
      if (data.isEmpty) {
        break;
      }

      page++;
    } while (products.length < total);

    return products;
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? accessToken,
    Map<String, String>? queryParameters,
  }) async {
    final uri = _buildUri(path, queryParameters: queryParameters);
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (accessToken != null) 'Authorization': 'Bearer $accessToken',
    };

    late final http.Response response;
    try {
      response = await (() async {
        final request = http.Request(method, uri)..headers.addAll(headers);
        if (body != null) request.body = jsonEncode(body);
        final streamed = await _client.send(request);
        return http.Response.fromStream(streamed);
      })()
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      _logFailure(method, 'timeout');
      throw const ApiException(
        'Permintaan ke server API melewati batas waktu.',
        type: ApiErrorType.timeout,
      );
    } on SocketException {
      _logFailure(method, 'connection');
      throw const ApiException(
        'Tidak dapat terhubung ke server API. Periksa koneksi internet Anda.',
        type: ApiErrorType.connection,
      );
    } on http.ClientException {
      const type =
          kIsWeb ? ApiErrorType.corsOrNetwork : ApiErrorType.connection;
      _logFailure(method, type.name);
      throw const ApiException(
        kIsWeb
            ? 'Permintaan API gagal di browser. Periksa CORS backend atau koneksi jaringan.'
            : 'Tidak dapat terhubung ke server API. Periksa koneksi internet Anda.',
        type: type,
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        _logFailure(method, 'invalid-json');
        throw ApiException(
          'Respons API bukan JSON yang valid (HTTP ${response.statusCode}).',
          type: ApiErrorType.invalidResponse,
          statusCode: response.statusCode,
        );
      }
      _throwHttpError(null, response.statusCode);
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      _throwHttpError(decoded, response.statusCode);
    }

    if (decoded is! Map<String, dynamic> || !decoded.containsKey('data')) {
      _logFailure(method, 'invalid-envelope');
      throw ApiException(
        'Format respons API tidak sesuai (HTTP ${response.statusCode}).',
        type: ApiErrorType.invalidResponse,
        statusCode: response.statusCode,
      );
    }
    return decoded;
  }

  // ==========================================
  // URI BUILDER
  // ==========================================

  Uri _buildUri(
    String path, {
    Map<String, String>? queryParameters,
  }) {
    final cleanPath = path.replaceFirst(
      RegExp(r'^/+'),
      '',
    );

    final baseUrl = ApiConfig.baseUrl.replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.parse('$baseUrl/$cleanPath');

    if (queryParameters != null) {
      return uri.replace(
        queryParameters: queryParameters,
      );
    }

    return uri;
  }

  // ==========================================
  // ERROR HANDLER
  // ==========================================

  Never _throwHttpError(
    Object? decoded,
    int statusCode,
  ) {
    final type = switch (statusCode) {
      401 => ApiErrorType.unauthorized,
      403 => ApiErrorType.forbidden,
      404 => ApiErrorType.notFound,
      >= 500 => ApiErrorType.server,
      _ => ApiErrorType.http,
    };
    final fallback = switch (type) {
      ApiErrorType.unauthorized => 'Sesi tidak valid atau Anda belum login.',
      ApiErrorType.forbidden => 'Akses ke fitur ini ditolak.',
      ApiErrorType.notFound => 'Endpoint atau data tidak ditemukan.',
      ApiErrorType.server => 'Server API sedang mengalami gangguan.',
      _ => 'Request API gagal.',
    };
    final apiMessage = decoded is Map ? decoded['message']?.toString() : null;
    final message = apiMessage == null || apiMessage.isEmpty
        ? '$fallback (HTTP $statusCode).'
        : '$apiMessage (HTTP $statusCode).';
    _logFailure('HTTP', '$statusCode');
    throw ApiException(message, type: type, statusCode: statusCode);
  }

  void _logFailure(String method, String reason) {
    if (kDebugMode) {
      debugPrint('Mobile API request failed: method=$method reason=$reason');
    }
  }

  // ==========================================
  // DISPOSE
  // ==========================================

  void dispose() {
    _client.close();
  }
}
