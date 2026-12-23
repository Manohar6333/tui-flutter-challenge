import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/algorithms/dijkstra.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/trip_data.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/repositories/trip_repository.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/use_cases/find_cheapest_route.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/use_cases/load_trip_data.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/view_models/trip_planner_view_model.dart';

import '../domain/dijkstra_test.dart' show edge;

class ControlledRepository implements TripRepository {
  final requests = <Completer<TripData>>[];
  @override
  Future<TripData> load() {
    final completer = Completer<TripData>();
    requests.add(completer);
    return completer.future;
  }
}

void main() {
  late ControlledRepository repo;
  late TripPlannerViewModel vm;
  final data = TripData(
    connections: [edge('A', 'B', 3), edge('B', 'C', 4)],
    cities: [],
  );
  setUp(() {
    repo = ControlledRepository();
    vm = TripPlannerViewModel(
      LoadTripData(repo),
      const FindCheapestRoute(Dijkstra()),
    );
  });
  tearDown(() => vm.dispose());
  test(
    'loading, ready, search, selection invalidates previous result, no route',
    () async {
      final loading = vm.load();
      expect(vm.status, TripStatus.loading);
      repo.requests.single.complete(data);
      await loading;
      expect(vm.status, TripStatus.ready);
      vm.selectDeparture('A');
      vm.selectDestination('C');
      vm.search();
      expect(vm.result!.totalPrice.toString(), '7');
      vm.selectDeparture('C');
      vm.selectDestination('A');
      expect(vm.result, isNull);
      vm.search();
      expect(vm.noRoute, isTrue);
    },
  );
  test('error then retry with empty dataset', () async {
    final loading = vm.load();
    repo.requests.single.completeError(Exception('offline'));
    await loading;
    expect(vm.status, TripStatus.error);
    final retry = vm.load();
    repo.requests.last.complete(TripData(connections: [], cities: []));
    await retry;
    expect(vm.status, TripStatus.empty);
  });
  test(
    'out-of-order refresh completion does not overwrite newer dataset',
    () async {
      final old = vm.load();
      final fresh = vm.load();
      repo.requests.last.complete(data);
      await fresh;
      repo.requests.first.complete(TripData(connections: [], cities: []));
      await old;
      expect(vm.status, TripStatus.ready);
      expect(vm.cities, ['A', 'B', 'C']);
    },
  );
  test(
    'refresh removes selection and results that are no longer valid',
    () async {
      final first = vm.load();
      repo.requests.last.complete(data);
      await first;
      vm.selectDeparture('A');
      vm.selectDestination('C');
      vm.search();
      final refresh = vm.load();
      repo.requests.last.complete(
        TripData(connections: [edge('New', 'Other', 1)], cities: []),
      );
      await refresh;
      expect(vm.departure, isNull);
      expect(vm.destination, isNull);
      expect(vm.result, isNull);
    },
  );
  test(
    'refresh resets both selections even when the dataset is unchanged',
    () async {
      final first = vm.load();
      repo.requests.last.complete(data);
      await first;
      vm.selectDeparture('A');
      vm.selectDestination('C');
      vm.search();
      expect(vm.result, isNotNull);

      final refresh = vm.load();
      expect(vm.departure, isNull);
      expect(vm.destination, isNull);
      expect(vm.result, isNull);
      expect(vm.canSearch, isFalse);
      // Ignore selections arriving from a picker opened before refresh.
      vm.selectDeparture('A');
      vm.selectDestination('C');
      repo.requests.last.complete(data);
      await refresh;
      expect(vm.departure, isNull);
      expect(vm.destination, isNull);
      expect(vm.canSearch, isFalse);

      vm.selectDeparture('C');
      vm.selectDestination('A');
      vm.search();
      expect(vm.noRoute, isTrue);
      final next = vm.load();
      expect(vm.noRoute, isFalse);
      repo.requests.last.complete(data);
      await next;
      expect(vm.noRoute, isFalse);
      expect(vm.departure, isNull);
      expect(vm.destination, isNull);
    },
  );
}
