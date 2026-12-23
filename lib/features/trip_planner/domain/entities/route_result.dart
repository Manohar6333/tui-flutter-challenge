import 'flight_connection.dart';
import 'price.dart';

final class RouteResult {
  RouteResult({
    required this.departure,
    required this.destination,
    required Iterable<FlightConnection> legs,
    required this.totalPrice,
  }) : legs = List.unmodifiable(legs);
  final String departure;
  final String destination;
  final List<FlightConnection> legs;
  final Price totalPrice;
}
