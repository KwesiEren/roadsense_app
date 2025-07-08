import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class SensorProvider with ChangeNotifier {
  bool isDetecting = false;
  StreamSubscription? _accelerometerSub;

  void toggleDetection() {
    if (isDetecting) {
      _stopDetection();
    } else {
      _startDetection();
    }
  }

  void _startDetection() {
    isDetecting = true;
    _accelerometerSub = accelerometerEvents.listen((event) async {
      double z = event.z;

      if (z > 20) {
        final position = await Geolocator.getCurrentPosition();
        _sendEvent(
          position.latitude,
          position.longitude,
          z,
          0.0,
        ); // Speed = 0 for now
      }
    });
    notifyListeners();
  }

  void _stopDetection() {
    _accelerometerSub?.cancel();
    isDetecting = false;
    notifyListeners();
  }

  Future<void> _sendEvent(
    double lat,
    double lon,
    double magnitude,
    double speed,
  ) async {
    const String apiUrl =
        'https://rl255kdm-5000.uks1.devtunnels.ms/api/events'; // For Android emulator (use LAN IP on real device)
    try {
      await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'latitude': lat,
          'longitude': lon,
          'magnitude': magnitude,
          'speed': speed,
          'device_id': 'device_001',
        }),
      );
    } catch (e) {
      debugPrint('Failed to send event: $e');
    }
  }
}
