import 'package:dio/dio.dart';
import 'package:trip_planner/core/config/api_config.dart';
import 'package:trip_planner/core/network/dio_client.dart';
import 'package:trip_planner/data/datasources/trip_remote_data_source.dart';
import 'package:trip_planner/data/repositories/trip_catalog_repository_impl.dart';
import 'package:trip_planner/domain/repositories/trip_catalog_repository.dart';
import 'package:trip_planner/domain/usecases/find_cheapest_route.dart';
import 'package:trip_planner/domain/usecases/load_trip_catalog.dart';
import 'package:trip_planner/presentation/trip_planner/bloc/trip_planner_bloc.dart';

class AppDependencies {
  AppDependencies({
    ApiConfig? config,
    Dio? dio,
    TripCatalogRepository? repository,
  }) : config = config ?? ApiConfig.fromEnvironment() {
    this.dio = dio ?? createDio(this.config);
    dioClient = DioClient(this.dio, config: this.config);
    this.repository = repository ??
        TripCatalogRepositoryImpl(
          remote: TripRemoteDataSourceImpl(dioClient),
          config: this.config,
        );
    loadTripCatalog = LoadTripCatalog(this.repository);
    findCheapestRoute = const FindCheapestRoute();
  }

  final ApiConfig config;
  late final Dio dio;
  late final DioClient dioClient;
  late final TripCatalogRepository repository;
  late final LoadTripCatalog loadTripCatalog;
  late final FindCheapestRoute findCheapestRoute;

  TripPlannerBloc createTripPlannerBloc() {
    return TripPlannerBloc(
      loadTripCatalog: loadTripCatalog,
      findCheapestRoute: findCheapestRoute,
    );
  }
}
