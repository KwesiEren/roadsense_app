import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import '../services/bump_database.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';


class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  List<LatLng> bumpMarkers = [];
  LatLng userPosition = LatLng(5.5600, -0.2050); // Default (Accra)
  final MapController mapController = MapController();

  @override
  void initState() {
    super.initState();
    fetchBumpEvents();
    _initLocationTracking(); // 👈 Auto-start live tracking
  }

  Future<void> _initLocationTracking() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location services are disabled')),
      );
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permission denied')),
        );
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location permission permanently denied')),
      );
      return;
    }

    Geolocator.getPositionStream(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    ).listen((Position pos) {
      setState(() {
        userPosition = LatLng(pos.latitude, pos.longitude);
      });
      mapController.move(userPosition, mapController.camera.zoom);
    });
  }

  Future<void> fetchBumpEvents() async {
    const String apiUrl =
        'https://rl255kdm-5000.uks1.devtunnels.ms/api/events'; // Use your local or live API
 try {
    final response = await http.get(Uri.parse(apiUrl));
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      setState(() {
        bumpMarkers = data.map((e) => LatLng(e['latitude'], e['longitude'])).toList();
      });
    } else {
      throw Exception("Server error");
    }
  } catch (e) {
    debugPrint('No internet or failed to fetch API. Loading offline bumps...');
    final localData = await BumpDatabase.instance.getAllBumps();
    setState(() {
      bumpMarkers = localData.map((e) => LatLng(e['latitude'], e['longitude'])).toList();
    });
    ScaffoldMessenger.of(context).showSnackBar(
  const SnackBar(content: Text('Offline bump records displayed')),
);
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Road Map')),
      body: FlutterMap(
        mapController: mapController,
        options: MapOptions(initialCenter: userPosition, initialZoom: 13.0),
        children: [
          TileLayer(
            urlTemplate:
                "https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}",
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: userPosition,
                width: 40,
                height: 40,
                child: const Icon(
                  Icons.person_pin_circle,
                  color: Colors.blue,
                  size: 40,
                ),
              ),
            ],
          ),
          MarkerLayer(
            markers:
                bumpMarkers.map((latLng) {
                  return Marker(
                    width: 40,
                    height: 40,
                    point: latLng,
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.red,
                      size: 32,
                    ),
                  );
                }).toList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        mini: true,
        backgroundColor: Colors.white,
        onPressed: () {
          mapController.move(userPosition, 17); // Zoom in on current location
        },
        child: const Icon(Icons.my_location, size: 23, color: Colors.blue),
      ),
    );
  }
}
