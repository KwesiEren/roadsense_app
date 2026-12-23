import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../services/bump_database.dart';
import '../utils/bump_detector.dart';
import '../utils/calibration_helper.dart';

class SensorProvider with ChangeNotifier {
  bool isDetecting = false;
  StreamSubscription<AccelerometerEvent>? _accelerometerSub;
  BumpDetector _bumpDetector = BumpDetector();

  Future<void> toggleDetection(BuildContext context) async {
    if (isDetecting) {
      _stopDetection();
    } else {
      bool calibrated = await CalibrationHelper.calibratePhone();
      if (!calibrated) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Please keep your phone still, then try again."),
            ),
          );
        }
        return;
      }
      _startDetection();
    }
  }

  void _startDetection() {
    _bumpDetector = BumpDetector();
    isDetecting = true;
    _accelerometerSub = accelerometerEventStream().listen(
      (event) {
        final peak = _bumpDetector.addSample(
          x: event.x,
          y: event.y,
          z: event.z,
          timestamp: DateTime.now(),
        );
        if (peak != null) {
          // Keep GPS and network work out of the high-frequency sensor callback.
          unawaited(_captureAndSend(peak));
        }
      },
      onError: (Object error) {
        debugPrint('Accelerometer stream failed: $error');
      },
    );
    notifyListeners();
  }

  Future<void> _captureAndSend(double peak) async {
    try {
      // GPS is requested only after the detector confirms an event.
      final position = await Geolocator.getCurrentPosition();
      final bump = {
        'latitude': position.latitude,
        'longitude': position.longitude,
        'speed': position.speed * 3.6, // m/s to km/h
        'magnitude': peak,
      };
      await _logEvent(bump, peak);
      await _sendEvent(bump);
    } catch (error) {
      debugPrint('Could not capture location for detected bump: $error');
    }
  }

  /// Records a confirmed bump locally (CSV) in addition to sending it to the
  /// API. This gives field data for tuning the detector thresholds.
  Future<void> _logEvent(Map<String, dynamic> bump, double peak) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/bump_log.csv');
      final line =
          '${DateTime.now().toIso8601String()},'
          '${bump['latitude']},'
          '${bump['longitude']},'
          '${bump['speed']},'
          '$peak\n';
      await file.writeAsString(line, mode: FileMode.append);
    } catch (error) {
      debugPrint('Failed to write bump log: $error');
    }
  }

  void _stopDetection() {
    final subscription = _accelerometerSub;
    _accelerometerSub = null;
    if (subscription != null) unawaited(subscription.cancel());
    isDetecting = false;
    notifyListeners();
  }

  @override
  void dispose() {
    final subscription = _accelerometerSub;
    _accelerometerSub = null;
    if (subscription != null) unawaited(subscription.cancel());
    super.dispose();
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
