import 'package:equatable/equatable.dart';
import 'package:trip_planner/domain/entities/city.dart';
import 'package:trip_planner/domain/entities/connection.dart';

class TripCatalog extends Equatable {
  const TripCatalog({
    required this.cities,
    required this.connections,
  });

  final List<City> cities;
  final List<Connection> connections;

  bool get isEmpty => cities.isEmpty && connections.isEmpty;

  City? cityNamed(String name) {
    for (final city in cities) {
      if (city.name == name) {
        return city;
      }
    }
    return null;
  }

  List<City> suggestionsFor(String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) {
      return cities;
    }
    return cities
        .where((city) => city.name.toLowerCase().contains(needle))
        .toList();
  }

  @override
  List<Object?> get props => [cities, connections];
}
