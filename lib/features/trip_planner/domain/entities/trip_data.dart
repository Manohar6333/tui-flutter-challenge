import 'city.dart';
import 'flight_connection.dart';

final class TripData {
  TripData({
    required Iterable<FlightConnection> connections,
    required Iterable<City> cities,
  }) : connections = List.unmodifiable(connections),
       cities = List.unmodifiable(cities);
  final List<FlightConnection> connections;
  final List<City> cities;

  List<String> get selectableCities => ({
    for (final leg in connections) ...[leg.from, leg.to],
  }.toList()..sort());
}
