import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  List<LatLng> bumpMarkers = [];
  LatLng userPosition = LatLng(5.5600, -0.2050); // default: Accra
  final MapController mapController = MapController();

  @override
  void initState() {
    super.initState();
    fetchBumpEvents();
  }

  Future<void> _initLocationTracking() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) return;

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
        'https://rl255kdm-5000.uks1.devtunnels.ms/api/events'; // Emulator IP

    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        setState(() {
          bumpMarkers =
              data.map((e) => LatLng(e['latitude'], e['longitude'])).toList();
        });
      }
    } catch (e) {
      debugPrint('Error fetching events: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Road Map')),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: userPosition, // Accra center
          initialZoom: 13.0,
        ),
        children: [
          TileLayer(
            urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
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
                    child: Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.red,
                      size: 32,
                    ),
                  );
                }).toList(),
          ),
        ],
      ),
    );
  }
}
