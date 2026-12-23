import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/algorithms/dijkstra.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/trip_data.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/repositories/trip_repository.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/use_cases/find_cheapest_route.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/use_cases/load_trip_data.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/view_models/trip_planner_view_model.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/views/trip_planner_view.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/route_map.dart';

import 'features/trip_planner/domain/dijkstra_test.dart' show edge;

class FakeRepository implements TripRepository {
  @override
  Future<TripData> load() async => TripData(
    connections: [edge('Alpha', 'Beta', 7), edge('Beta', 'Gamma', 3)],
    cities: [
      City(name: 'Gamma', imageUrl: Uri.parse('http://example.test/gamma.svg')),
    ],
  );
}

void main() {
  testWidgets('carousel prefill, route search and no-route state', (
    tester,
  ) async {
    final vm = TripPlannerViewModel(
      LoadTripData(FakeRepository()),
      const FindCheapestRoute(Dijkstra()),
    );
    addTearDown(vm.dispose);
    await vm.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: vm,
        child: const MaterialApp(
          home: TripPlannerView(loadImages: false, loadTiles: false),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('destination-Gamma')));
    await tester.pumpAndSettle();
    expect(vm.destination, 'Gamma');
    await tester.tap(find.byKey(const ValueKey('departure-selector')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Alp');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alpha').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Find cheapest route'));
    await tester.tap(find.text('Find cheapest route'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('total-price')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Total price: 10'), findsOneWidget);
    expect(vm.result!.legs.length, 2);
    await tester.scrollUntilVisible(
      find.byType(RouteMap),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byType(RouteMap), findsOneWidget);
    vm.selectDeparture('Gamma');
    vm.selectDestination('Alpha');
    vm.search();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('No route found'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('No route found'), findsOneWidget);
  });
}
