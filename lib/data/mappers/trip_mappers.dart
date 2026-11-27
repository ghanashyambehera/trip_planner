import 'package:trip_planner/core/config/api_config.dart';
import 'package:trip_planner/data/models/city_dto.dart';
import 'package:trip_planner/data/models/connection_dto.dart';
import 'package:trip_planner/domain/entities/city.dart';
import 'package:trip_planner/domain/entities/geo_point.dart';
import 'package:trip_planner/domain/entities/trip_catalog.dart';

class TripMappers {
  const TripMappers(this._config);

  final ApiConfig _config;

  TripCatalog toCatalog({
    required List<CityDto> cities,
    required List<ConnectionDto> connections,
  }) {
    final domainConnections = connections.map((dto) => dto.toDomain()).toList();
    final coordinates = <String, GeoPoint>{};
    for (final connection in domainConnections) {
      coordinates.putIfAbsent(connection.from, () => connection.fromPoint);
      coordinates.putIfAbsent(connection.to, () => connection.toPoint);
    }

    final cityByName = <String, City>{};
    for (final dto in cities) {
      final city = dto.toDomain(resolveUrl: _config.resolveUrl);
      cityByName[city.name] = city.copyWith(coordinate: coordinates[city.name]);
    }
    for (final connection in domainConnections) {
      cityByName.putIfAbsent(
        connection.from,
        () => City(name: connection.from, coordinate: connection.fromPoint),
      );
      cityByName.putIfAbsent(
        connection.to,
        () => City(name: connection.to, coordinate: connection.toPoint),
      );
    }

    final sortedCities = cityByName.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    return TripCatalog(
      cities: sortedCities,
      connections: domainConnections,
    );
  }
}
