import 'package:trip_planner/domain/entities/trip_catalog.dart';

abstract class TripCatalogRepository {
  Future<TripCatalog> loadCatalog();
}
