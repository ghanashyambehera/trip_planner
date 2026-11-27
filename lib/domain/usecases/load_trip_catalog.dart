import 'package:trip_planner/core/error/exceptions.dart';
import 'package:trip_planner/core/error/failures.dart';
import 'package:trip_planner/core/error/result.dart';
import 'package:trip_planner/domain/entities/trip_catalog.dart';
import 'package:trip_planner/domain/repositories/trip_catalog_repository.dart';

class LoadTripCatalog {
  const LoadTripCatalog(this._repository);

  final TripCatalogRepository _repository;

  Future<Result<TripCatalog>> call() async {
    try {
      final catalog = await _repository.loadCatalog();
      if (catalog.isEmpty) {
        return const Err(EmptyCatalogFailure());
      }
      return Success(catalog);
    } on EmptyCatalogException {
      return const Err(EmptyCatalogFailure());
    } on NetworkException catch (error) {
      return Err(NetworkFailure(error.message));
    } on ServerException catch (error) {
      return Err(ServerFailure(error.message));
    } on ParseException catch (error) {
      return Err(ParseFailure(error.message));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}
