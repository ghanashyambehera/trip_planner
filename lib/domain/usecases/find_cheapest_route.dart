import 'package:collection/collection.dart';
import 'package:trip_planner/domain/entities/connection.dart';
import 'package:trip_planner/domain/entities/route_leg.dart';
import 'package:trip_planner/domain/entities/trip_catalog.dart';
import 'package:trip_planner/domain/entities/trip_route.dart';

sealed class CheapestRouteResult {
  const CheapestRouteResult();
}

class RouteFound extends CheapestRouteResult {
  const RouteFound(this.route);

  final TripRoute route;
}

class RouteNotFound extends CheapestRouteResult {
  const RouteNotFound();
}

class RouteSameCity extends CheapestRouteResult {
  const RouteSameCity();
}

class RouteInvalidPrices extends CheapestRouteResult {
  const RouteInvalidPrices();
}

class FindCheapestRoute {
  const FindCheapestRoute();

  CheapestRouteResult call({
    required TripCatalog catalog,
    required String from,
    required String to,
  }) {
    final origin = from.trim();
    final destination = to.trim();
    if (origin.isEmpty || destination.isEmpty) {
      return const RouteNotFound();
    }
    if (origin == destination) {
      return const RouteSameCity();
    }

    for (final connection in catalog.connections) {
      if (connection.price < 0) {
        return const RouteInvalidPrices();
      }
    }

    final graph = _buildGraph(catalog);
    if (!graph.containsKey(origin) || !graph.containsKey(destination)) {
      return const RouteNotFound();
    }

    return _dijkstra(graph, origin, destination);
  }

  Map<String, List<Connection>> _buildGraph(TripCatalog catalog) {
    final graph = <String, List<Connection>>{};
    for (final city in catalog.cities) {
      graph.putIfAbsent(city.name, () => []);
    }
    for (final connection in catalog.connections) {
      graph.putIfAbsent(connection.from, () => []);
      graph.putIfAbsent(connection.to, () => []);
      graph[connection.from]!.add(connection);
    }
    return graph;
  }

  CheapestRouteResult _dijkstra(
    Map<String, List<Connection>> graph,
    String origin,
    String destination,
  ) {
    final distance = <String, double>{
      for (final city in graph.keys) city: double.infinity,
    };
    final hops = <String, int>{
      for (final city in graph.keys) city: 1 << 30,
    };
    final previous = <String, Connection?>{};
    distance[origin] = 0;
    hops[origin] = 0;

    final queue = HeapPriorityQueue<_QueueItem>((a, b) {
      final byPrice = a.distance.compareTo(b.distance);
      if (byPrice != 0) {
        return byPrice;
      }
      return a.hops.compareTo(b.hops);
    });
    queue.add(_QueueItem(origin, 0, 0));

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      if (current.distance > (distance[current.city] ?? double.infinity)) {
        continue;
      }
      if (current.city == destination) {
        break;
      }

      for (final edge in graph[current.city] ?? const <Connection>[]) {
        final candidateDistance = current.distance + edge.price;
        final candidateHops = current.hops + 1;
        final knownDistance = distance[edge.to] ?? double.infinity;
        final knownHops = hops[edge.to] ?? (1 << 30);

        final betterPrice = candidateDistance < knownDistance;
        final betterHops = candidateDistance == knownDistance &&
            candidateHops < knownHops;
        final betterLex = candidateDistance == knownDistance &&
            candidateHops == knownHops &&
            _isLexicographicallyBetter(
              previous: previous,
              origin: origin,
              currentCity: current.city,
              nextCity: edge.to,
            );

        if (betterPrice || betterHops || betterLex) {
          distance[edge.to] = candidateDistance;
          hops[edge.to] = candidateHops;
          previous[edge.to] = edge;
          queue.add(_QueueItem(edge.to, candidateDistance, candidateHops));
        }
      }
    }

    final best = distance[destination];
    if (best == null || best.isInfinite) {
      return const RouteNotFound();
    }

    final legs = <RouteLeg>[];
    var cursor = destination;
    while (cursor != origin) {
      final edge = previous[cursor];
      if (edge == null) {
        return const RouteNotFound();
      }
      legs.add(
        RouteLeg(
          from: edge.from,
          to: edge.to,
          price: edge.price,
          fromPoint: edge.fromPoint,
          toPoint: edge.toPoint,
        ),
      );
      cursor = edge.from;
    }
    final ordered = legs.reversed.toList();
    return RouteFound(
      TripRoute(legs: ordered, totalPrice: best),
    );
  }

  bool _isLexicographicallyBetter({
    required Map<String, Connection?> previous,
    required String origin,
    required String currentCity,
    required String nextCity,
  }) {
    final candidate = _pathNames(previous, origin, currentCity)..add(nextCity);
    final existingEdge = previous[nextCity];
    if (existingEdge == null) {
      return true;
    }
    final existing = _pathNames(previous, origin, nextCity);
    final candidateKey = candidate.join('|');
    final existingKey = existing.join('|');
    return candidateKey.compareTo(existingKey) < 0;
  }

  List<String> _pathNames(
    Map<String, Connection?> previous,
    String origin,
    String city,
  ) {
    final names = <String>[];
    var cursor = city;
    while (cursor != origin) {
      names.add(cursor);
      final edge = previous[cursor];
      if (edge == null) {
        break;
      }
      cursor = edge.from;
    }
    names.add(origin);
    return names.reversed.toList();
  }
}

class _QueueItem {
  const _QueueItem(this.city, this.distance, this.hops);

  final String city;
  final double distance;
  final int hops;
}
