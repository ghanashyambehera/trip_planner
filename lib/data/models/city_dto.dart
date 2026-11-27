import 'package:trip_planner/data/models/json_readers.dart';
import 'package:trip_planner/domain/entities/city.dart';

class CityDto {
  const CityDto({required this.name, this.imageUrl});

  final String name;
  final String? imageUrl;

  factory CityDto.fromJson(Map<String, dynamic> json) {
    return CityDto(
      name: readString(json['name'] ?? json['city'], field: 'name'),
      imageUrl: (json['imageUrl'] ?? json['image'] ?? json['image_url'])
          as String?,
    );
  }

  City toDomain({String Function(String path)? resolveUrl}) {
    final raw = imageUrl;
    final resolved = raw == null || raw.isEmpty
        ? null
        : (resolveUrl == null ? raw : resolveUrl(raw));
    return City(name: name, imageUrl: resolved);
  }
}
