# TUI Mobility Hub — Trip Planner

Flutter app for **Android and iOS**. It loads flight connections from a **local HTTP API**, lets the user pick any two cities in the catalog, and computes the **cheapest route** (direct or multi-leg) **in Dart**. The API does not solve routing.

Screenshots below are from the iOS Simulator against `api/simple_server.py`.

## Screens

| Loading | Error | Empty catalog |
| :---: | :---: | :---: |
| <img src="docs/screenshots/01-loading.jpg" width="220" alt="Loading destinations"> | <img src="docs/screenshots/02-error.jpg" width="220" alt="Could not load connections"> | <img src="docs/screenshots/03-empty.jpg" width="220" alt="No destinations yet"> |

| Ready | Cheapest route | Map |
| :---: | :---: | :---: |
| <img src="docs/screenshots/04-idle.jpg" width="220" alt="Catalog loaded"> | <img src="docs/screenshots/05-route-found.jpg" width="220" alt="Multi-leg cheapest route"> | <img src="docs/screenshots/08-route-map.jpg" width="220" alt="Route polyline on the map"> |

| No route | Same city |
| :---: | :---: |
| <img src="docs/screenshots/06-no-route.jpg" width="220" alt="No route between London and Reykjavik"> | <img src="docs/screenshots/07-same-city.jpg" width="220" alt="Same city selected"> |

- Horizontal **carousel** (SVG from `GET /cities`) — tap sets **destination**.
- **Autocomplete** city fields (catalog names only, not hard-coded).
- **Search cheapest route** runs Dijkstra in the domain layer.
- **`flutter_map`** draws the ordered legs with a polyline.

## Architecture

Clean Architecture, dependencies point inward. No Flutter or Dio in domain.

```
lib/
  core/          ApiConfig, DioClient, failures
  domain/        entities, LoadTripCatalog, FindCheapestRoute
  data/          DTOs, mappers, TripCatalogRepositoryImpl
  presentation/  TripPlannerBloc + one screen
```

| Layer | Role |
| --- | --- |
| **Presentation** | `TripPlannerBloc`, `TripPlannerPage`, carousel, selectors, results, map |
| **Domain** | Graph model + Dijkstra. No Flutter, no Dio |
| **Data** | Dio, JSON DTOs, mappers, `TripCatalogRepositoryImpl` |

State management: **flutter_bloc**. HTTP: **Dio** via `createDio` / `DioClient` (`getConnections`, `getCities`, `getHealth`). Constructor injection in `AppDependencies` (`lib/injection.dart`). Base URL from `--dart-define=API_BASE_URL` (`ApiConfig`).

Cities, prices, and routes are **never hard-coded**. If the dataset changes, the same UI and algorithm still apply.

## Cheapest route

Connections are a **directed, weighted graph** (city → city, price as weight).

`FindCheapestRoute` runs Dijkstra with a binary heap: **O((V + E) log V)**.

Tie-breakers when prices are equal:

1. Fewer legs
2. Lexicographic city sequence

Same origin and destination returns `RouteSameCity` (no fake €0 trip). Negative prices abort routing. Disconnected cities (for example London → Reykjavik in the sample API) return `RouteNotFound`.

On the bundled sample data, **London → Rome** is not the €250 direct flight and not London → Paris → Rome (€189). The cheapest path is:

**London → Berlin (€10) → Munich (€80) → Rome (€95) = €185**

## Run the API first

The server lives in this repo (`api/simple_server.py`). Start it before the app.

```bash
cd api
python3 simple_server.py
```

Listens on `http://127.0.0.1:8000`.

| Method | Path | Role |
| --- | --- | --- |
| `GET` | `/connections` | Graph: from, to, price, coordinates |
| `GET` | `/cities` | Sorted names + carousel SVG URLs |
| `GET` | `/assets/cities/<city>.svg` | Carousel illustrations |
| `GET` | `/health` | Liveness |

## Run the app

From `trip_planner/`:

```bash
# iOS simulator / desktop / web
flutter run --dart-define=API_BASE_URL=http://localhost:8000

# Android emulator
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

Default `API_BASE_URL` is `http://localhost:8000`. On a physical device use `http://<LAN-IP>:8000` on the same Wi-Fi.

Android debug allows cleartext HTTP (`usesCleartextTraffic`). iOS allows local networking via App Transport Security exceptions in `Info.plist`.

## Quality

```bash
flutter analyze
flutter test
```

| Area | Tests |
| --- | --- |
| Domain | Dijkstra: direct vs cheaper multi-leg, disconnected cities, same city, duplicate edges, invalid prices |
| Data | Connection DTO parsing |
| Presentation | BLoC states, widget copy for error / carousel / route / no-route |

## Trade-offs

- One screen and one BLoC — matches the brief (architecture and correctness over extra features).
- OpenStreetMap via `flutter_map` — no Google Maps API key.
- Explicit Search instead of searching on every keystroke — routing stays a deliberate, testable action.
- Sample API is included for local runs; it is not the product under test.
