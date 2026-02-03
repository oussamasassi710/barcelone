# BarcelonaPocket (Flutter)

Offline-first city guide for **Barcelona** built with **Flutter**.  
The app downloads Points of Interest (POIs) from an online service and stores them locally, allowing browsing, map visualization, and favorites even offline.

## Features
- **Explore**: searchable POI list (name + categories/tags)
- **Map**: POIs displayed as markers on an OpenStreetMap-based map
- **POI Detail**: description/info and favorite toggle
- **Favorites**: saved POIs stored locally
- **Downloads**: download and manage the “Barcelona offline pack”
- **Settings**: theme mode (system/light/dark)

## User Experience / Main Flows
1. Open the app → go to **Downloads** → tap **Download Barcelona Pack**
2. After download completes:
   - Browse POIs in **Explore**
   - View POIs on **Map**
   - Tap a POI → **Detail page** → toggle **Favorite**
3. Open **Favorites** to see saved places
4. Use **Settings** to change theme

> Note: When navigating to a POI from list/map, the POI id is URL-encoded (some POI ids contain `/`).

## Technology & Architecture
- **Flutter** UI (Material 3)
- **Navigation**: `go_router` (ShellRoute + bottom navigation)
- **State management**: `flutter_riverpod`
- **Remote communication**: `dio` (HTTP requests)
- **Local persistence**: `drift`
  - **Android/iOS/Desktop**: SQLite (native)
  - **Web**: Drift WebDatabase using **sql.js** (wasm)
- **Map**: `flutter_map` + OpenStreetMap tiles
- **Images**: `cached_network_image` (when image URLs are available)
- **Settings persistence**: `shared_preferences`

## Data Storage
Stored locally in the Drift database:
- POIs (id, name, coordinates, tags/categories, description, image URL, etc.)
- Favorites (POI id + timestamp)
- Download status/progress for the offline pack

## Remote Data Source
Depending on configuration, the app can use:
- **OpenStreetMap Overpass API** (no API key) for POI list
- Optional enrichment from **Wikipedia REST API** (summary/thumbnail) when available

## Responsive UI
The app is designed primarily for mobile-sized layouts (bottom navigation).  
It also runs on larger screens (web/desktop) with scalable layouts.

## How to Run

### Prerequisites
- Flutter SDK installed
- `flutter pub get` executed
- For Web (Drift + sql.js), `web/sql-wasm.js` and `web/sql-wasm.wasm` must exist (see below)

### Install dependencies
```bash
flutter pub get