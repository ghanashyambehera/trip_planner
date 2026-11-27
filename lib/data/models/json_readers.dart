import 'package:trip_planner/core/error/exceptions.dart';

double readDouble(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  if (value is String) {
    return double.parse(value);
  }
  throw const ParseException('Expected a number.');
}

String readString(Object? value, {required String field}) {
  if (value is String && value.trim().isNotEmpty) {
    return value.trim();
  }
  throw ParseException('Missing required field "$field".');
}

Map<String, dynamic> asJsonMap(Object? value, {required String context}) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return value.map((key, dynamic item) => MapEntry(key.toString(), item));
  }
  throw ParseException('$context must be a JSON object.');
}

List<dynamic> extractList(Object? payload, List<String> keys) {
  if (payload is List) {
    return payload;
  }
  if (payload is Map) {
    for (final key in keys) {
      final nested = payload[key];
      if (nested is List) {
        return nested;
      }
    }
  }
  throw const ParseException('Expected a JSON list or a wrapped list.');
}
