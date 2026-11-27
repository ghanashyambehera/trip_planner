import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Could not reach the connections API.']);
}

class ParseFailure extends Failure {
  const ParseFailure([super.message = 'The API returned data we could not read.']);
}

class EmptyCatalogFailure extends Failure {
  const EmptyCatalogFailure([
    super.message = 'The API returned no cities or connections.',
  ]);
}

class InvalidPriceFailure extends Failure {
  const InvalidPriceFailure([
    super.message = 'Connection prices must be zero or greater.',
  ]);
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'The connections API returned an error.']);
}
