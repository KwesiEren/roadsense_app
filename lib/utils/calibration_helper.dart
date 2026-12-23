import 'dart:async';
import 'dart:math';

import 'package:sensors_plus/sensors_plus.dart';

class CalibrationHelper {
  static Future<bool> calibratePhone({
    Duration duration = const Duration(seconds: 3),
  }) async {
    final xStats = _RunningStats();
    final yStats = _RunningStats();
    final zStats = _RunningStats();

    final subscription = accelerometerEventStream().listen((event) {
      xStats.add(event.x);
      yStats.add(event.y);
      zStats.add(event.z);
    });

    try {
      await Future<void>.delayed(duration);
    } finally {
      await subscription.cancel();
    }

    if (xStats.count == 0) return false;

    // Only check that the phone is still. The detector estimates gravity and
    // supports different phone orientations, so calibration need not require
    // the device to be laid flat.
    return xStats.standardDeviation < 0.5 &&
        yStats.standardDeviation < 0.5 &&
        zStats.standardDeviation < 0.5;
  }
}

class _RunningStats {
  int count = 0;
  double _mean = 0;
  double _sumSquaredDifferences = 0;

  double get standardDeviation =>
      count == 0 ? double.infinity : sqrt(_sumSquaredDifferences / count);

  void add(double value) {
    count++;
    final difference = value - _mean;
    _mean += difference / count;
    final differenceAfterMeanUpdate = value - _mean;
    _sumSquaredDifferences += difference * differenceAfterMeanUpdate;
  }
}
