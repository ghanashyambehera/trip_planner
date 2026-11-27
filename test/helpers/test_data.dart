import 'package:trip_planner/domain/entities/city.dart';
import 'package:trip_planner/domain/entities/connection.dart';
import 'package:trip_planner/domain/entities/geo_point.dart';
import 'package:trip_planner/domain/entities/route_leg.dart';
import 'package:trip_planner/domain/entities/trip_catalog.dart';

const origin = GeoPoint(latitude: 1, longitude: 1);
const hop = GeoPoint(latitude: 2, longitude: 2);
const dest = GeoPoint(latitude: 3, longitude: 3);

Connection edge(String from, String to, double price) {
  return Connection(
    from: from,
    to: to,
    price: price,
    fromPoint: origin,
    toPoint: dest,
  );
}

RouteLeg leg(String from, String to, double price) {
  return RouteLeg(
    from: from,
    to: to,
    price: price,
    fromPoint: origin,
    toPoint: dest,
  );
}

TripCatalog catalogWith(List<Connection> connections, {List<String>? extraCities}) {
  final names = <String>{
    ...connections.expand((c) => [c.from, c.to]),
    ...?extraCities,
  };
  return TripCatalog(
    cities: names.map((name) => City(name: name)).toList(),
    connections: connections,
  );
}
