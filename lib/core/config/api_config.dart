class ApiConfig {
  const ApiConfig({required this.baseUrl});

  final String baseUrl;

  static const String environmentKey = 'API_BASE_URL';

  static const String defaultBaseUrl = 'http://localhost:8000';

  factory ApiConfig.fromEnvironment() {
    return const ApiConfig(
      baseUrl: String.fromEnvironment(
        environmentKey,
        defaultValue: defaultBaseUrl,
      ),
    );
  }

  String resolveUrl(String pathOrUrl) {
    final value = pathOrUrl.trim();
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final path = value.startsWith('/') ? value : '/$value';
    return '$base$path';
  }
}
