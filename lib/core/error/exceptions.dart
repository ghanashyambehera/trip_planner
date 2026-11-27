class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'Network request failed.']);
}

class ServerException extends AppException {
  const ServerException([super.message = 'Server returned an error.']);
}

class ParseException extends AppException {
  const ParseException([super.message = 'Failed to parse response.']);
}

class EmptyCatalogException extends AppException {
  const EmptyCatalogException([
    super.message = 'Catalog is empty.',
  ]);
}
