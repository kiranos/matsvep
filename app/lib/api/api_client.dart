import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:matsvep/api/api_base_url.dart';

class ApiFailure implements Exception {
  const ApiFailure(this.code, this.statusCode, this.params);

  final String code;
  final int statusCode;
  final Map<String, Object?> params;

  @override
  String toString() => 'ApiFailure($code)';
}

class Health {
  const Health(this.status);

  final String status;
}

class ApiClient {
  ApiClient({required this.baseUrl, required http.Client transport})
      : _transport = transport;

  final ApiBaseUrl baseUrl;
  final http.Client _transport;

  Future<Health> getHealth() async {
    final response = await _transport.get(baseUrl.path('/health'));
    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const ApiFailure('invalid_response', 0, {});
    }
    if (decoded is! Map<String, dynamic>) {
      throw const ApiFailure('invalid_response', 0, {});
    }
    if (response.statusCode != 200) {
      final code = decoded['code'];
      final params = decoded['params'];
      throw ApiFailure(
        code is String ? code : 'internal_error',
        response.statusCode,
        params is Map<String, dynamic> ? params : {},
      );
    }
    if (decoded['status'] != 'ok') {
      throw const ApiFailure('invalid_response', 0, {});
    }
    return const Health('ok');
  }
}
