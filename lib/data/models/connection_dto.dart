import 'package:trip_planner/core/error/exceptions.dart';
import 'package:trip_planner/data/models/geo_point_dto.dart';
import 'package:trip_planner/data/models/json_readers.dart';
import 'package:trip_planner/domain/entities/connection.dart';

class ConnectionDto {
  const ConnectionDto({
    required this.from,
    required this.to,
    required this.price,
    required this.fromCoordinates,
    required this.toCoordinates,
  });

  final String from;
  final String to;
  final double price;
  final GeoPointDto fromCoordinates;
  final GeoPointDto toCoordinates;

  factory ConnectionDto.fromJson(Map<String, dynamic> json) {
    return ConnectionDto(
      from: readString(
        json['from'] ?? json['departure'] ?? json['origin'],
        field: 'from',
      ),
      to: readString(
        json['to'] ?? json['destination'],
        field: 'to',
      ),
      price: readDouble(json['price']),
      fromCoordinates: _readPoint(
        json,
        nestedKeys: const [
          'fromCoordinates',
          'departureCoordinates',
          'from_coords',
        ],
        latKeys: const ['fromLat', 'departureLat'],
        lngKeys: const ['fromLng', 'fromLon', 'departureLng'],
      ),
      toCoordinates: _readPoint(
        json,
        nestedKeys: const [
          'toCoordinates',
          'destinationCoordinates',
          'to_coords',
        ],
        latKeys: const ['toLat', 'destinationLat'],
        lngKeys: const ['toLng', 'toLon', 'destinationLng'],
      ),
    );
  }

  Connection toDomain() {
    return Connection(
      from: from,
      to: to,
      price: price,
      fromPoint: fromCoordinates.toDomain(),
      toPoint: toCoordinates.toDomain(),
    );
  }

  static GeoPointDto _readPoint(
    Map<String, dynamic> json, {
    required List<String> nestedKeys,
    required List<String> latKeys,
    required List<String> lngKeys,
  }) {
    for (final key in nestedKeys) {
      final nested = json[key];
      if (nested is Map) {
        return GeoPointDto.fromJson(
          nested.map((k, dynamic v) => MapEntry(k.toString(), v)),
        );
      }
    }
    Object? lat;
    Object? lng;
    for (final key in latKeys) {
      lat ??= json[key];
    }
    for (final key in lngKeys) {
      lng ??= json[key];
    }
    if (lat != null && lng != null) {
      return GeoPointDto(
        latitude: readDouble(lat),
        longitude: readDouble(lng),
      );
    }
    throw const ParseException('Missing coordinates for a connection.');
  }
}
