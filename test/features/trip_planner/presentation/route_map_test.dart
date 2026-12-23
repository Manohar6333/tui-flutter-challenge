import 'package:flutter_test/flutter_test.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/algorithms/dijkstra.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/flight_connection.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/price.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/route_map.dart';

FlightConnection flight(String from, String to, GeoPoint start, GeoPoint end) =>
    FlightConnection(
      from: from,
      to: to,
      departure: start,
      arrival: end,
      price: Price.fromNum(1),
    );

void main() {
  test(
    'every ordered leg uses its actual departure and arrival coordinates',
    () {
      final legs = [
        flight('A', 'B', GeoPoint(1, 2), GeoPoint(3, 4)),
        flight('B', 'C', GeoPoint(3, 4), GeoPoint(9, 10)),
      ];
      final route = const Dijkstra().find(legs, 'A', 'C')!;
      final segments = routeSegments(route);
      expect(segments.length, 2);
      expect(segments[0].first.latitude, 1);
      expect(segments[0].last.longitude, 4);
      expect(segments[1].last.latitude, 9);
      expect(segments[1].last.longitude, 10);
    },
  );
  test(
    'dateline crossing is split, including points exactly on the dateline',
    () {
      final route = const Dijkstra().find(
        [flight('East', 'West', GeoPoint(25, 170), GeoPoint(35, -170))],
        'East',
        'West',
      )!;
      final segments = routeSegments(route);
      expect(segments.length, 2);
      expect(segments.first.last.longitude, 180);
      expect(segments.last.first.longitude, -180);
      expect(segments.first.last.latitude, 30);
      final boundary = const Dijkstra().find(
        [flight('North', 'South', GeoPoint(10, 180), GeoPoint(0, -180))],
        'North',
        'South',
      )!;
      expect(routeSegments(boundary).single.last.latitude, 0);
      expect(routeSegments(boundary).single.last.longitude, 180);
    },
  );
}
