import 'package:trip_planner/core/config/api_config.dart';
import 'package:trip_planner/core/error/exceptions.dart';
import 'package:trip_planner/data/datasources/trip_remote_data_source.dart';
import 'package:trip_planner/data/mappers/trip_mappers.dart';
import 'package:trip_planner/data/models/city_dto.dart';
import 'package:trip_planner/data/models/connection_dto.dart';
import 'package:trip_planner/domain/entities/trip_catalog.dart';
import 'package:trip_planner/domain/repositories/trip_catalog_repository.dart';

class TripCatalogRepositoryImpl implements TripCatalogRepository {
  TripCatalogRepositoryImpl({
    required TripRemoteDataSource remote,
    required ApiConfig config,
  })  : _remote = remote,
        _mappers = TripMappers(config);

  final TripRemoteDataSource _remote;
  final TripMappers _mappers;

  @override
  Future<TripCatalog> loadCatalog() async {
    late final List<ConnectionDto> connections;
    late final List<CityDto> cities;
    await Future.wait([
      _remote.fetchConnections().then((value) => connections = value),
      _remote.fetchCities().then((value) => cities = value),
    ]);
    if (connections.isEmpty && cities.isEmpty) {
      throw const EmptyCatalogException();
    }
    return _mappers.toCatalog(
      cities: cities,
      connections: connections,
    );
  }
}
