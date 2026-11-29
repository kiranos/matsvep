import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:matsvep/api/api_base_url.dart';
import 'package:matsvep/api/api_client.dart';
import 'package:yaml/yaml.dart';

void main() {
  test('health operation matches the OpenAPI contract', () {
    final spec = loadYaml(File('../api/openapi.yaml').readAsStringSync()) as YamlMap;
    expect((spec['servers'] as YamlList).first['url'], '/api/v1');
    final paths = spec['paths'] as YamlMap;
    final health = (paths['/health'] as YamlMap)['get'] as YamlMap;
    expect(health['operationId'], 'getHealth');
    final schemas = (spec['components'] as YamlMap)['schemas'] as YamlMap;
    final schema = schemas['Health'] as YamlMap;
    expect(schema['required'], contains('status'));
    expect((schema['properties'] as YamlMap)['status']['enum'], contains('ok'));
  });

  test('health uses the configured HTTPS origin and parses the response', () async {
    final client = ApiClient(
      baseUrl: ApiBaseUrl('https://example.test'),
      transport: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.toString(), 'https://example.test/api/v1/health');
        return http.Response('{"status":"ok"}', 200);
      }),
    );
    expect((await client.getHealth()).status, 'ok');
  });

  test('the API origin rejects cleartext and user information', () {
    expect(() => ApiBaseUrl('http://example.test'), throwsArgumentError);
    expect(() => ApiBaseUrl('https://user@example.test'), throwsArgumentError);
    expect(ApiBaseUrl.buildValue, 'https://backend.geeklove.se');
  });

  test('coded errors expose only codes and parameters', () async {
    final client = ApiClient(
      baseUrl: ApiBaseUrl('https://example.test'),
      transport: MockClient((_) async => http.Response(
        '{"code":"rate_limited","params":{"retry_after_s":60}}',
        429,
      )),
    );
    await expectLater(
      client.getHealth(),
      throwsA(isA<ApiFailure>()
          .having((error) => error.code, 'code', 'rate_limited')
          .having((error) => error.params['retry_after_s'], 'retry_after_s', 60)),
    );
  });
}
