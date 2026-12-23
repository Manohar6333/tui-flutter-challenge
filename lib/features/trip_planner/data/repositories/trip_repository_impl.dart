import 'dart:async';

import '../../../../core/network/api_client.dart';
import '../../domain/entities/trip_data.dart';
import '../../domain/repositories/trip_repository.dart';
import '../data_sources/trip_remote_data_source.dart';

final class TripRepositoryImpl implements TripRepository {
  const TripRepositoryImpl(this._remote);
  final TripRemoteDataSource _remote;

  @override
  Future<TripData> load() async {
    try {
      final (connections, cities) = await (
        _remote.connections(),
        _remote.cities(),
      ).wait;
      return TripData(
        connections: connections.map((dto) => dto.toEntity()),
        cities: cities.map((dto) => dto.toEntity(_remote.baseUrl)),
      );
    } on ParallelWaitError catch (error) {
      final (connectionError, cityError) =
          error.errors as (AsyncError?, AsyncError?);
      final cause = connectionError?.error ?? cityError?.error;
      if (cause is ApiException) throw cause;
      throw const ApiException('The server returned invalid trip data.');
    } on FormatException {
      throw const ApiException('The server returned invalid trip data.');
    } on ArgumentError {
      throw const ApiException(
        'The server returned invalid prices or coordinates.',
      );
    }
  }
}
