import '../entities/trip_data.dart';
import '../repositories/trip_repository.dart';

final class LoadTripData {
  const LoadTripData(this._repository);
  final TripRepository _repository;
  Future<TripData> call() => _repository.load();
}
