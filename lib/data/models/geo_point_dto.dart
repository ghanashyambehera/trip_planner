import 'package:trip_planner/data/models/json_readers.dart';
import 'package:trip_planner/domain/entities/geo_point.dart';

class GeoPointDto {
  const GeoPointDto({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  factory GeoPointDto.fromJson(Map<String, dynamic> json) {
    return GeoPointDto(
      latitude: readDouble(json['lat'] ?? json['latitude']),
      longitude: readDouble(
        json['lng'] ?? json['lon'] ?? json['longitude'],
      ),
    );
  }

  GeoPoint toDomain() => GeoPoint(latitude: latitude, longitude: longitude);
}
