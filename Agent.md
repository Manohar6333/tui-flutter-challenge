# TUI Mobility Hub — Development Agent Instructions

## 1. Purpose and source of truth

Build the Trip Planner Flutter coding challenge for TUI Mobility Hub. The assessment document, `TUI-Mobility-Hub-Flutter-Code-Challenge.docx`, and the supplied API/data are the source of truth for functional requirements and data contracts. Inspect the actual API before defining DTOs, currency precision or endpoint response shapes.

These instructions distinguish **challenge requirements** from **project conventions** selected to implement them. If they conflict, follow the challenge requirements and document the decision. Prioritize quality, correctness, simplicity, maintainability and testability over feature count or excessive UI polish.

## 2. Mandatory challenge requirements

- Fetch and parse flight connection data from `GET /connections`.
- Allow selection of any departure and destination city available in the connection dataset, including pairs with no direct connection.
- Calculate the cheapest route in Flutter, considering direct and multi-leg connections. The API must remain a data source only.
- Display ordered flight legs, individual leg details and the total price on the same screen.
- Plot every leg of the selected route on a map using the supplied geographic coordinates.
- Clearly communicate when no route exists.
- Fetch city names and image URLs from `GET /cities`. Show them in a horizontally swipeable destination carousel. Selecting a card must prefill the destination.
- Handle loading, empty, error and no-route states explicitly.
- Make the API base URL configurable. Never hardcode cities, routes, coordinates or prices; the solution must work with unseen datasets.
- Use stable Flutter and Dart, reusable components, SOLID principles and clear data/domain/presentation separation.
- Follow test-driven development and write meaningful tests, especially for route finding and data parsing.
- Deliver the complete Flutter project, a short technical explanation, and verified `flutter analyze` and `flutter test` results.

Bonus requirements: city autocomplete, refresh/retry, light travel-themed polish and transitions. Widget tests for key UI flows are encouraged. Complete the core requirements before adding optional features.

## 3. Architecture rules

### 3.1 Clean Architecture + MVVM (project convention)

Use feature-first Clean Architecture combined with MVVM in the presentation layer. This is the selected architecture for satisfying the assessment's requirement for separation of concerns; the assessment does not mandate MVVM or a particular state-management library.

Suggested structure (adapt only when there is a clear reason):

```text
lib/
  main.dart
  app/
    app.dart
    dependencies.dart
  core/
    config/
    network/
    errors/
  features/
    trip_planner/
      domain/
        entities/
        repositories/
        use_cases/
        algorithms/
      data/
        data_sources/
        models/
        repositories/
      presentation/
        views/
        view_models/
        widgets/
test/
  features/
    trip_planner/
      domain/
      data/
      presentation/
```

### 3.2 Dependency rule

- Presentation depends on domain abstractions and use cases.
- Data implements domain repository contracts and maps external DTOs to domain entities.
- Domain is pure Dart. It must not import Flutter widgets, Provider, HTTP clients, mapping packages or data-layer implementations.
- The composition root wires concrete dependencies together using constructor injection. Do not instantiate repositories or clients inside views or use cases.
- No circular dependencies, global mutable state, or unnecessary singleton/service-locator patterns.
- Keep framework details at the boundaries. Do not expose transport responses, JSON maps, DTOs or map SDK types in the domain or presentation-facing domain contracts.

### 3.3 Domain layer

- Define immutable entities for cities, geographic coordinates, flight connections and route results, as needed by the actual API.
- Define abstract repository contracts in the domain layer.
- Define focused use cases for loading trip data and finding the cheapest route; split them only when it improves clarity or testability.
- Keep business decisions, validation that expresses domain invariants, route calculation and path reconstruction in domain components, not widgets or ViewModels.
- Make domain components independently testable without Flutter bindings, a network connection or a running API server.

### 3.4 Data layer

- Centralize HTTP requests, configurable base URL, timeouts and error handling.
- Parse API JSON into DTOs and map DTOs to immutable domain entities.
- Validate required fields and invalid values. Define a consistent strategy for malformed responses; do not silently invent prices, cities or coordinates.
- Implement repository interfaces defined in the domain layer.
- Resolve image URLs against the configured API base URL when appropriate; verify whether the server returns relative or absolute URLs and whether they are SVGs.
- Do not perform route optimization in the API, remote data source or repository implementation.
- Preserve useful error information while presenting clear, user-friendly messages.

### 3.5 Presentation layer (MVVM)

- Use Provider with ChangeNotifier as the initial project convention, unless an alternative is justified.
- Each screen has one coordinating ViewModel. Reusable child widgets (carousel, city selector, route legs, map) should receive state and callbacks rather than each having an unnecessary ViewModel.
- Views are declarative and responsible for rendering state and forwarding user actions.
- ViewModels coordinate use cases and manage selections, loading, success, empty, error, no-route and refresh states using a predictable, immutable state model where practical.
- ViewModels must not directly perform HTTP calls, parse JSON, implement Dijkstra's algorithm or retain BuildContext.
- Avoid stale results when selections change or requests finish out of order. Dispose resources and guard asynchronous updates after disposal.
- Use targeted rebuilds where useful. Do not add isolates, complex animation frameworks or advanced state-management machinery without an actual demonstrated need.

### 3.6 SOLID and code quality

- Single Responsibility: one clear responsibility per component.
- Open/Closed: keep interchangeable implementations behind meaningful contracts where needed.
- Liskov Substitution: repository and algorithm implementations must honor their contracts.
- Interface Segregation: keep contracts small and focused.
- Dependency Inversion: depend on abstractions and inject implementations at the composition root.
- Prefer readable, idiomatic Dart, null safety, meaningful names, immutable data and small testable functions.
- Avoid speculative abstractions, duplicate logic, excessive boilerplate and unnecessary dependencies. Justify each external package in the README.

## 4. Cheapest-route algorithm rules

- Implement Dijkstra's algorithm in pure Dart in the domain layer, using a weighted directed graph and a min-priority queue.
- Treat cities as vertices, available departure-to-destination connections as directed edges, and prices as edge weights. Never assume reverse flights exist unless provided in the data.
- Build the graph dynamically from the dataset; include cities appearing at either endpoint, including destination-only cities.
- Dijkstra requires non-negative weights. Explicitly validate prices and reject invalid/negative values according to the chosen data-validation contract.
- Inspect the API's price representation. Preserve monetary precision; use integer minor units if supported by the actual data contract, and do not assume a currency that the API does not specify.
- Evaluate both direct and indirect routes. Track minimum accumulated prices, relax edges, skip obsolete priority-queue entries and terminate when the destination is dequeued at its finalized minimum cost.
- Store predecessor flight connections, not only previous city names, so that the exact legs, prices and geographic coordinates can be reconstructed even with parallel edges.
- Return ordered legs and total price, with an explicit representation for an unreachable destination. Document the behavior for same-city selections, equal-cost paths and unknown cities.
- Document time and space complexity for the actual implementation, including the lazy-heap strategy if used. Do not claim an asymptotic complexity that the implementation does not achieve.

## 5. API and platform configuration

| Endpoint | Purpose |
| --- | --- |
| `GET /connections` | Flight connections, prices and endpoint coordinates |
| `GET /cities` | Sorted city names and carousel image URLs |
| `GET /assets/cities/<file>.svg` | City image assets |
| `GET /health` | Server liveness check |

- Use `--dart-define=API_BASE_URL=...` (or an equivalent explicit environment configuration).
- iOS Simulator, desktop and web: `http://localhost:8000`.
- Android Emulator: `http://10.0.2.2:8000`.
- Physical devices: `http://<computer-LAN-IP>:8000`, with device and API host reachable on the same network.
- Allow local HTTP only as needed for development/assessment; prefer narrowly scoped debug configuration rather than disabling transport security for production globally.
- Keep the supplied API unchanged. Do not add a backend route calculation or include unnecessary API files in the Flutter application submission.
- Verify installed Flutter/Dart versions and compatible package versions before building. Suggested packages are `provider`, `http`, `collection`, `flutter_map`, `latlong2` and `flutter_svg`; use only those genuinely needed.

## 6. UI rules

- Use a clear, responsive Trip Planner screen with destination carousel, city selection, route results and a map.
- Use standard Flutter controls (`PageView`, `Autocomplete`, etc.) when appropriate instead of writing duplicate framework functionality.
- Obtain carousel images from the provided API, not hardcoded demo images. Handle image-loading failures without breaking city selection.
- City selection must be derived from the live connection dataset; carousel selection must update the destination and invalidate outdated route results.
- Display each leg in journey order and format prices consistently with the actual currency contract.
- Show markers and polylines for every leg using the supplied coordinates. Fit the map to the selected route where appropriate, and comply with the map tile provider's attribution and usage requirements.
- Keep route details available if map tiles or images fail to load; provide clear empty/error/no-route messaging and retry where appropriate.
- Handle small screens, accessibility labels, readable contrast and appropriate loading feedback. Avoid unrelated screens and excessive UI work.

## 7. Test-driven development rules

Write meaningful failing tests before implementing core behavior (Red -> Green -> Refactor). Use deterministic test fixtures, mocks, stubs or fakes at boundary interfaces. Tests must not require a running API, external map tiles or internet access unless explicitly designed and documented as integration tests.

### Required unit-test coverage

- Direct cheapest route and indirect cheaper than direct.
- Multi-leg route reconstruction and exact total price.
- Disconnected cities/no route and directed/one-way connections.
- Cycles, duplicate or parallel connections, zero-cost edges and deterministic handling of equal prices.
- Empty datasets, unknown city and same-city input behavior.
- Invalid or negative prices and monetary precision as defined by the data contract.
- Valid JSON, malformed JSON, missing/invalid required fields and correct DTO-to-entity mapping.
- Repository/API failures and timeouts, where applicable.
- ViewModel loading, successful data, empty data, error, retry, route selection and stale-result behavior.

### Recommended widget tests

- Carousel selection prefills the destination.
- Autocomplete/city selection and route search.
- Ordered route legs and total price are rendered correctly.
- Loading, empty, error, no-route and retry states.
- Map widget receives the route's correct coordinates without requiring live tiles in tests.

## 8. Required verification and submission

Before submission, run and address failures from:

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

Run the app against the supplied API and validate the required user flows on available target platforms. Record actual platform validation and any limitations, including if iOS cannot be built or run in the available Windows environment. Never claim a test, build or runtime check passed unless it has actually been performed successfully.

Update `README.md` with setup and execution steps, API startup instructions, platform-specific base URLs, architecture, package rationale, algorithm, complexity, key trade-offs, testing instructions/results and potential improvements. Ensure every mandatory requirement is accounted for before delivery.

## 9. Agent scope and change control

- Inspect existing files, supplied API data and project instructions before creating or modifying code.
- Work only within this challenge repository and changes needed to fulfill the assessment. Preserve existing user and collaborator work.
- Do not modify the supplied API, add unrelated features, hardcode sample data into application logic or include credentials, secrets or machine-specific absolute paths.
- Do not commit or push, change repository visibility, add collaborators or overwrite remote history unless the user explicitly authorizes that operation.
- Report assumptions, incomplete requirements, failed verification and implementation limitations honestly. Ask for clarification when the actual data contract or requirements are materially ambiguous.
