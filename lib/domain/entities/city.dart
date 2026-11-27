import 'package:equatable/equatable.dart';
import 'package:trip_planner/domain/entities/geo_point.dart';

class City extends Equatable {
  const City({
    required this.name,
    this.imageUrl,
    this.coordinate,
  });

  final String name;
  final String? imageUrl;
  final GeoPoint? coordinate;

  City copyWith({
    String? name,
    String? imageUrl,
    GeoPoint? coordinate,
  }) {
    return City(
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      coordinate: coordinate ?? this.coordinate,
    );
  }

  @override
  List<Object?> get props => [name, imageUrl, coordinate];
}
