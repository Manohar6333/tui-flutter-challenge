import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../view_models/trip_planner_view_model.dart';
import '../widgets/city_selector.dart';
import '../widgets/destination_carousel.dart';
import '../widgets/route_legs.dart';
import '../widgets/route_map.dart';

class TripPlannerView extends StatelessWidget {
  const TripPlannerView({
    super.key,
    this.loadImages = true,
    this.loadTiles = true,
  });
  final bool loadImages, loadTiles;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TripPlannerViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Trip Planner',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh destinations',
            onPressed: vm.status == TripStatus.loading ? null : vm.load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: switch (vm.status) {
          TripStatus.initial || TripStatus.loading => const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Loading destinations…'),
              ],
            ),
          ),
          TripStatus.error => _Message(
            icon: Icons.cloud_off,
            title: 'Unable to load destinations',
            description: vm.error!,
            action: vm.load,
          ),
          TripStatus.empty => _Message(
            icon: Icons.flight_takeoff,
            title: 'No flight connections',
            description:
                'The dataset is empty. Refresh to check for new flights.',
            action: vm.load,
          ),
          TripStatus.ready => RefreshIndicator(
            onRefresh: vm.load,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final horizontal = constraints.maxWidth > 720
                    ? (constraints.maxWidth - 680) / 2
                    : 16.0;
                final citySet = vm.cities.toSet();
                return ListView(
                  padding: EdgeInsets.fromLTRB(horizontal, 8, horizontal, 24),
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    Text(
                      'Explore destinations',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    DestinationCarousel(
                      cities: vm.destinations
                          .where((c) => citySet.contains(c.name))
                          .toList(),
                      selected: vm.destination,
                      onSelect: vm.selectDestination,
                      loadImages: loadImages,
                    ),
                    const SizedBox(height: 18),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Plan your trip',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 16),
                            CitySelector(
                              key: const ValueKey('departure-selector'),
                              label: 'Departure',
                              value: vm.departure,
                              cities: vm.cities,
                              onSelected: vm.selectDeparture,
                              icon: Icons.flight_takeoff,
                            ),
                            const SizedBox(height: 12),
                            CitySelector(
                              key: const ValueKey('destination-selector'),
                              label: 'Destination',
                              value: vm.destination,
                              cities: vm.cities,
                              onSelected: vm.selectDestination,
                              icon: Icons.flight_land,
                            ),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: vm.canSearch ? vm.search : null,
                              icon: const Icon(Icons.search),
                              label: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Text('Find cheapest route'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (vm.noRoute)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Column(
                            children: [
                              Icon(Icons.alt_route, size: 36),
                              SizedBox(height: 8),
                              Text(
                                'No route found',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'Try a different departure or destination.',
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (vm.result case final route?) ...[
                      const SizedBox(height: 8),
                      RouteLegs(route: route),
                      if (route.legs.isNotEmpty)
                        RouteMap(
                          key: ObjectKey(route),
                          route: route,
                          loadTiles: loadTiles,
                        ),
                    ],
                  ],
                );
              },
            ),
          ),
        },
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.description,
    required this.action,
  });
  final IconData icon;
  final String title, description;
  final VoidCallback action;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(description, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: action,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    ),
  );
}
