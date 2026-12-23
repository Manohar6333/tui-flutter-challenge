import '../entities/trip_data.dart';

abstract interface class TripRepository {
  Future<TripData> load();
}
