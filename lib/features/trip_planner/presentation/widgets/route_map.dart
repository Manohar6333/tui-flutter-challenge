import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/entities/flight_connection.dart';
import '../../domain/entities/route_result.dart';

/// Keep route geometry independent of the base tile service.
List<List<LatLng>> routeSegments(RouteResult route) {
  final segments = <List<LatLng>>[];
  for (final leg in route.legs) {
    final a = _point(leg.departure), b = _point(leg.arrival);
    final delta = b.longitude - a.longitude;
    if (delta.abs() <= 180) {
      segments.add([a, b]);
    } else {
      // Split at the antimeridian rather than drawing a long line around Earth.
      final adjusted = b.longitude + (delta > 0 ? -360 : 360);
      if (adjusted == a.longitude) {
        segments.add([a, LatLng(b.latitude, a.longitude)]);
        continue;
      }
      final boundary = delta > 0 ? -180.0 : 180.0;
      final fraction = (boundary - a.longitude) / (adjusted - a.longitude);
      final latitude = a.latitude + (b.latitude - a.latitude) * fraction;
      segments.add([a, LatLng(latitude, boundary)]);
      segments.add([LatLng(latitude, -boundary), b]);
    }
  }
  return segments;
}

LatLng _point(GeoPoint point) => LatLng(
  point.latitude.clamp(-85.05112878, 85.05112878).toDouble(),
  point.longitude,
);

class RouteMap extends StatefulWidget {
  const RouteMap({super.key, required this.route, this.loadTiles = true});
  final RouteResult route;
  final bool loadTiles;
  @override
  State<RouteMap> createState() => _RouteMapState();
}

class _RouteMapState extends State<RouteMap> {
  bool _tileError = false;

  @override
  Widget build(BuildContext context) {
    final route = widget.route;
    if (route.legs.isEmpty) return const SizedBox.shrink();
    final endpoints = <({String name, LatLng point})>{
      for (final leg in route.legs) ...[
        (name: leg.from, point: _point(leg.departure)),
        (name: leg.to, point: _point(leg.arrival)),
      ],
    }.toList();
    final points = endpoints.map((endpoint) => endpoint.point).toList();
    final uniquePoints = points.toSet();
    final primary = Theme.of(context).colorScheme.primary;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Route map',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          SizedBox(
            height: 300,
            child: Stack(
              children: [
                FlutterMap(
                  options: MapOptions(
                    initialCenter: points.first,
                    initialZoom: 5,
                    initialCameraFit: uniquePoints.length > 1
                        ? CameraFit.coordinates(
                            coordinates: points,
                            padding: const EdgeInsets.all(44),
                            maxZoom: 10,
                          )
                        : null,
                    minZoom: 0,
                    maxZoom: 15,
                    backgroundColor: const Color(0xFFE1EDF1),
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                    ),
                  ),
                  children: [
                    if (widget.loadTiles)
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName:
                            'com.manoharkola.tui_trip_planner',
                        maxNativeZoom: 19,
                        errorTileCallback: (_, _, _) {
                          if (_tileError) return;
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted && !_tileError) {
                              setState(() => _tileError = true);
                            }
                          });
                        },
                      ),
                    PolylineLayer(
                      polylines: [
                        for (final segment in routeSegments(route))
                          Polyline(
                            points: segment,
                            color: primary,
                            strokeWidth: 4,
                          ),
                      ],
                    ),
                    MarkerLayer(
                      markers: [
                        for (final endpoint in endpoints)
                          Marker(
                            point: endpoint.point,
                            width: 100,
                            height: 58,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.location_on,
                                  color: primary,
                                  size: 30,
                                ),
                                Flexible(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: .95,
                                      ),
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      child: Text(
                                        endpoint.name,
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                if (widget.loadTiles)
                  Positioned(
                    bottom: 4,
                    right: 4,
                    child: Material(
                      color: Colors.white.withValues(alpha: .9),
                      child: InkWell(
                        onTap: () async {
                          await launchUrl(
                            Uri.parse(
                              'https://www.openstreetmap.org/copyright',
                            ),
                            mode: LaunchMode.externalApplication,
                          );
                        },
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: Text(
                            '© OpenStreetMap contributors',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (_tileError)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Map imagery is unavailable. Route lines and city markers remain visible.',
              ),
            ),
        ],
      ),
    );
  }
}
