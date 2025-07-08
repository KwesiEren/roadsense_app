import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  List<LatLng> bumpMarkers = [];

  @override
  void initState() {
    super.initState();
    fetchBumpEvents();
  }

  Future<void> fetchBumpEvents() async {
    const String apiUrl =
        'https://rl255kdm-5000.uks1.devtunnels.ms/api/events'; // Emulator IP

    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        setState(() {
          bumpMarkers = data
              .map((e) => LatLng(e['latitude'], e['longitude']))
              .toList();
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
          initialCenter: LatLng(5.5600, -0.2050), // Accra center
          initialZoom: 13.0,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
            subdomains: const ['a', 'b', 'c'],
          ),
          MarkerLayer(
            markers: bumpMarkers.map((latLng) {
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
