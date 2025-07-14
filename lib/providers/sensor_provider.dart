import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/bump_database.dart';
import '../utils/calibration_helper.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';

class SensorProvider with ChangeNotifier {
  bool isDetecting = false;
  StreamSubscription? _accelerometerSub;

  Future<void> toggleDetection(BuildContext context) async {
    if (isDetecting) {
      _stopDetection();
    } else {
      bool calibrated = await CalibrationHelper.calibratePhone();
      if (!calibrated) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                "Please place your phone flat and steady, then try again.",
              ),
            ),
          );
        }
        return;
      }
      _startDetection();
    }
  }

  void _startDetection() {
    isDetecting = true;
    _accelerometerSub = accelerometerEvents.listen((event) async {
      double z = event.z;

      if (z > 18) {
        final position = await Geolocator.getCurrentPosition();
        final bump = {
          'latitude': position.latitude,
          'longitude': position.longitude,
          'speed': position.speed * 3.6, // m/s to km/h
          'magnitude': z,
        };
        _sendEvent(bump); // Speed = 0 for now
      }
    });
    notifyListeners();
  }

  void _stopDetection() {
    _accelerometerSub?.cancel();
    isDetecting = false;
    notifyListeners();
  }

  Future<void> _sendEvent(Map<String, dynamic> bump) async {
    const String apiUrl =
        'https://rl255kdm-5000.uks1.devtunnels.ms/api/events'; // For Android emulator (use LAN IP on real device)
    try {
      await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({...bump, 'device_id': 'device_001'}),
      );
    } catch (e) {
      debugPrint('Failed to send event: $e');
      // Save offline
      await BumpDatabase.instance.insertBump(bump);
      debugPrint('Saved locally event');
    }
  }
}
