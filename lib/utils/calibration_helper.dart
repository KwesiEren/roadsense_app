import 'dart:math';
import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';

class CalibrationHelper {
  static Future<bool> calibratePhone({Duration duration = const Duration(seconds: 3)}) async {
    List<double> xList = [];
    List<double> yList = [];
    List<double> zList = [];

    final subscription = accelerometerEvents.listen((event) {
      xList.add(event.x);
      yList.add(event.y);
      zList.add(event.z);
    });

    await Future.delayed(duration);
    await subscription.cancel();

    if (xList.isEmpty || yList.isEmpty || zList.isEmpty) return false;

    double avgX = xList.reduce((a, b) => a + b) / xList.length;
    double avgY = yList.reduce((a, b) => a + b) / yList.length;
    double avgZ = zList.reduce((a, b) => a + b) / zList.length;

    double stdX = _standardDeviation(xList, avgX);
    double stdY = _standardDeviation(yList, avgY);
    double stdZ = _standardDeviation(zList, avgZ);

    // Consider steady if std deviation is low (not shaking)
    bool isSteady = stdX < 0.5 && stdY < 0.5 && stdZ < 0.5;

    // Consider flat if Z ~ 9.8, and X/Y near 0
    bool isFlat = avgZ > 9 && avgZ < 10.5 && avgX.abs() < 2 && avgY.abs() < 2;

    return isSteady && isFlat;
  }

  static double _standardDeviation(List<double> values, double mean) {
    double sum = values.fold(0.0, (p, v) => p + pow(v - mean, 2));
    return sqrt(sum / values.length);
  }
}
