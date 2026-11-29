class ApiBaseUrl {
  ApiBaseUrl(String value) : uri = Uri.parse(value) {
    if (uri.scheme != 'https' || uri.host.isEmpty || uri.userInfo.isNotEmpty ||
        uri.hasQuery || uri.hasFragment || (uri.path.isNotEmpty && uri.path != '/')) {
      throw ArgumentError.value(value, 'value', 'The API base URL must be an HTTPS origin.');
    }
  }

  static const buildValue = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://backend.geeklove.se',
  );

  final Uri uri;

  Uri path(String value) => uri.replace(path: '/api/v1$value');
}
