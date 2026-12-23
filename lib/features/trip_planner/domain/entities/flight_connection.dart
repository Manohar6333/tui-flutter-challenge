import 'price.dart';

final class GeoPoint {
  GeoPoint(this.latitude, this.longitude) {
    if (!latitude.isFinite ||
        latitude.abs() > 90 ||
        !longitude.isFinite ||
        longitude.abs() > 180) {
      throw ArgumentError('Invalid geographic coordinates');
    }
  }
  final double latitude;
  final double longitude;
}

final class FlightConnection {
  FlightConnection({
    required this.from,
    required this.to,
    required this.price,
    required this.departure,
    required this.arrival,
  }) {
    if (from.trim().isEmpty || to.trim().isEmpty) {
      throw ArgumentError('City names must not be empty');
    }
  }
  final String from;
  final String to;
  final Price price;
  final GeoPoint departure;
  final GeoPoint arrival;
}
