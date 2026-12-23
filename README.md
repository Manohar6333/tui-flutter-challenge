# TUI Mobility Hub — Trip Planner

Flutter coding challenge for Android and iOS. The app discovers available cities, finds the cheapest directed flight journey (including indirect connections), and displays ordered legs, total price and the route on an interactive map.

## Prerequisites

- Flutter stable and Dart (development SDK: Flutter 3.50.4 / Dart 3.14.4).
- Android emulator/device or iOS simulator/device (iOS builds require macOS and Xcode).
- Python 3 and the supplied challenge `api` directory. The API is intentionally not modified or bundled into the app.

## Run the app

Start the supplied server from its `api` directory:

```sh
python simple_server.py
```

Alternatively, use the provided FastAPI implementation following its README. The default port is 8000. Verify `/health`, `/connections` and `/cities` before starting the app.

From the Flutter project root:

```sh
flutter pub get
flutter run
```

The default API address is `http://10.0.2.2:8000` on Android (emulator) and `http://localhost:8000` on iOS (simulator). Override it for other targets:

```sh
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
flutter run --dart-define=API_BASE_URL=http://localhost:8000
flutter run --dart-define=API_BASE_URL=http://YOUR_COMPUTER_LAN_IP:8000
```

A physical device must be able to reach the API computer on its network. Android cleartext HTTP is enabled in the debug manifest only; iOS permits local networking and may request local-network permission. The public OpenStreetMap base tiles require internet access. If tiles fail, route geometry and textual results remain available. The application does not require a map API key.

On Windows, Kotlin incremental compilation can fail to close its caches when the project and Pub cache reside on different drives. The Android Gradle configuration disables Kotlin incremental compilation as a build workaround; this can increase Kotlin rebuild time. If encountered after an earlier build, stop any active build, run `flutter clean`, then `flutter pub get` and retry. The workaround does not change Dart route logic or runtime behavior. Android build success must be verified after applying it.

## Architecture

Feature-first Clean Architecture with MVVM and constructor dependency injection:

```text
lib/
  main.dart
  app/                         composition root and theme
  core/                        API configuration and HTTP client
  features/trip_planner/
    domain/                    entities, contracts, use cases, algorithm
    data/                      remote data source, DTOs, repository
    presentation/              screen, ViewModel, reusable widgets
```

Presentation calls domain use cases. The data repository implements the domain contract and maps validated DTOs into entities. Domain has no Flutter, HTTP or map dependencies. Provider manages the lifetime of the ViewModel and HTTP client. The ViewModel owns selection and loading/empty/error/ready/no-route state, discards outdated refreshes, and invalidates previous results on selection changes. Refresh clears both city selections and the previous route, then fetches the current dataset; neither city lists nor graph edges are hardcoded.

The carousel uses names and resolved image URLs from `/cities`; the selectable city list comes from both endpoints of `/connections`. A searchable city picker displays filtered suggestions. The response is treated atomically: malformed records cause an explicit error rather than quietly dropping flights and returning a potentially incorrect cheapest route.

## Algorithm and correctness

Dijkstra uses an adjacency list, a minimum heap (`HeapPriorityQueue`), a distance map and predecessor **flight connections**. Edges are directed; reverse flights are never inferred. Non-negative price validation is enforced at the domain boundary. A better accumulated price updates the predecessor and queues a new entry. Outdated queue entries are discarded. When the destination is removed at its finalized minimum cost, the path is reconstructed backwards and reversed.

Known identical departure/destination cities produce zero cost and no legs. Unknown or unreachable pairs return no route. Equal costs use deterministic city, price and coordinate ordering; the algorithm does not optimize number of stops as a secondary objective. The price entity uses scaled `BigInt` decimal arithmetic, so addition does not introduce binary floating-point rounding; the precision available is limited by Dart's original JSON numeric decoding. No currency is assumed because the API does not specify one.

With V cities and E connections, adjacency lists and sorting take O(V + E log(E + 1)) time. Lazy heap operations and edge traversal take O(V + E log(E + 1)) time overall (assuming bounded-size price comparisons). Extra space is O(V + E), including outdated heap entries. `BigInt` arithmetic has a separate cost dependent on the number of price digits. Sorting ensures reproducible tie results across shuffled datasets. The graph is rebuilt when searching, keeping the solution simple and avoiding stale dataset caches.

The map uses the actual endpoints of every selected leg. Dateline-crossing lines are split to avoid taking the long way across the map; the Web Mercator basemap clamps polar latitudes to its supported range for rendering only. Lines are illustrative straight flight legs, not navigational flight paths.

## Dependency choices

| Package | Purpose |
| --- | --- |
| `material_ui` | Material widgets generated by the installed Flutter SDK template |
| `provider` | ChangeNotifier state management and lifetime management |
| `http` | Injectable HTTP client, with mockable request boundaries |
| `collection` | Tested binary heap priority queue |
| `flutter_map`, `latlong2` | Geographic map, markers and route polylines |
| `flutter_svg` | Render supplied SVG city artwork |
| `url_launcher` | Open the map data attribution link |

## Tests and verification

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

Tests cover weighted directed routes, multiple legs, cycles, zero and decimal prices, parallel connections, empty/disconnected graphs, deterministic ties, large graphs, randomized graph comparison against Floyd-Warshall, DTO/repository behavior, stale refresh responses, and widget selection/route output. Mock HTTP clients and disabled external visual loading keep tests independent of the live API.

Verification status: `dart format --output=none --set-exit-if-changed lib test` completed with no changes required on the initial implementation. The developer's `flutter analyze` reported **No issues found**, and `flutter test` reported **20 tests passed**, including the map-geometry tests. The subsequent refresh-reset improvement adds one regression test; rerun the 21-test suite to confirm it. An independent Dart smoke check passed 14,918 randomized route comparisons, exact decimal addition and the supplied dataset's DTO/route examples. The Dart repository successfully loaded the live API and calculated a valid route. Android and iOS device/build checks are not yet confirmed.

## Trade-offs and future improvements

This is a focused coding challenge, not a booking system. No authentication, storage or backend is added. The current API lacks currency metadata; a production contract should explicitly provide currency and its precision, and consider malformed-record diagnostics and consistent snapshot/versioning across endpoints. A production map should use a suitable contracted tile provider and include offline tile strategy, and larger datasets may justify preprocessing or isolate-backed search after profiling. iOS build and real-device integration validation should be completed on macOS.

See `Agent.md` for development constraints and architecture rules.
