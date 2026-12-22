# RoadSense GH

RoadSense GH is a Flutter mobile application for detecting road bumps and pothole-like events using device motion sensors. When a significant vertical acceleration is detected, the app records the phone's location and vehicle speed, submits the event to a RoadSense API, and keeps a local copy if the network is unavailable.

## Features

- **Bump detection** - Monitors accelerometer data and triggers an event when vertical acceleration exceeds a configured threshold.
- **Phone calibration** - Requires the device to be flat and steady before bump detection starts.
- **Live location tracking** - Uses the device GPS stream to follow the user's position on the map.
- **Road event map** - Displays detected bumps as warning markers on an ArcGIS imagery map.
- **Speed and magnitude capture** - Records vehicle speed and accelerometer magnitude with each event.
- **API synchronization** - Sends events to the configured RoadSense API and loads saved events remotely.
- **Offline support** - Stores events locally in SQLite and displays offline records on the map and in a saved-events screen.

## Project Structure

- `lib/main.dart` - Application entry point and provider setup.
- `lib/providers/sensor_provider.dart` - Detection lifecycle, accelerometer processing, location capture, and API submission.
- `lib/screens/home_screen.dart` - Main controls for starting and stopping detection.
- `lib/screens/map_screen.dart` - Live location and bump-event map.
- `lib/screens/saved_events_screen.dart` - Locally saved bump-event list.
- `lib/services/bump_database.dart` - SQLite persistence for offline bump records.
- `lib/utils/calibration_helper.dart` - Flat-and-steady phone calibration checks.

## Dependencies

- Flutter and Provider for the UI and state management.
- `sensors_plus` for accelerometer events.
- `geolocator` for location permissions and live GPS data.
- `flutter_map` and `latlong2` for map rendering and coordinates.
- `http` for RoadSense API requests.
- `sqflite` for local offline storage.

## Getting Started

### Prerequisites

- Flutter SDK 3.7.2 or later
- An Android or iOS development environment
- Location permissions enabled on the target device
- Motion-sensor support on the target device

### Run the application

```bash
flutter pub get
flutter run
```

## API

The app currently connects to a development tunnel endpoint:

```text
https://rl255kdm-5000.uks1.devtunnels.ms/api/events
```

It performs:

- `POST` requests to submit detected bump events.
- `GET` requests to retrieve bump events for the map.

For production or local development, replace the endpoint in `lib/providers/sensor_provider.dart` and `lib/screens/map_screen.dart` with the deployed API URL.

## Permissions

Android and iOS location permission settings must allow the app to access the device position. Without location permission or an enabled location service, the map and bump-location capture cannot function.
