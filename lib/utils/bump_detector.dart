import 'dart:math' as math;

/// Detects short vertical acceleration peaks from accelerometer samples.
///
/// Gravity is tracked with a slow low-pass filter, then removed from each
/// sample. The remaining acceleration is projected onto the estimated gravity
/// direction so the phone does not need to be held in one particular
/// orientation.
class BumpDetector {
  BumpDetector({
    this.threshold = 3.0,
    this.rearmThreshold = 1.5,
    this.cooldown = const Duration(milliseconds: 700),
    this.confirmationSamples = 2,
    this.gravityTimeConstant = const Duration(milliseconds: 500),
  }) : assert(threshold > rearmThreshold),
       assert(rearmThreshold >= 0),
       assert(confirmationSamples > 0);

  /// Minimum vertical dynamic acceleration, in m/s², to consider a bump.
  /// Tune this using labeled trips; it is a starting point, not a validated
  /// threshold for every phone, mount, or vehicle.
  final double threshold;
  final double rearmThreshold;
  final Duration cooldown;
  final int confirmationSamples;
  final Duration gravityTimeConstant;

  bool _hasGravityEstimate = false;
  double _gravityX = 0;
  double _gravityY = 0;
  double _gravityZ = 0;
  DateTime? _lastSampleAt;
  DateTime? _lastEventAt;
  int _samplesAboveThreshold = 0;
  double _candidatePeak = 0;
  bool _armed = true;

  /// Processes one accelerometer sample and returns the event peak magnitude
  /// when a bump is confirmed, otherwise `null`.
  double? addSample({
    required double x,
    required double y,
    required double z,
    required DateTime timestamp,
  }) {
    if (!_hasGravityEstimate) {
      _gravityX = x;
      _gravityY = y;
      _gravityZ = z;
      _hasGravityEstimate = true;
      _lastSampleAt = timestamp;
      return null;
    }

    final previousSampleAt = _lastSampleAt;
    _lastSampleAt = timestamp;
    final elapsed =
        previousSampleAt == null
            ? 0.02
            : timestamp.difference(previousSampleAt).inMicroseconds / 1000000;
    final safeElapsed = elapsed.clamp(0.0, 1.0);
    final timeConstantSeconds = gravityTimeConstant.inMicroseconds / 1000000;
    final gravityWeight =
        timeConstantSeconds <= 0
            ? 0.0
            : math.exp(-safeElapsed / timeConstantSeconds);

    _gravityX = gravityWeight * _gravityX + (1 - gravityWeight) * x;
    _gravityY = gravityWeight * _gravityY + (1 - gravityWeight) * y;
    _gravityZ = gravityWeight * _gravityZ + (1 - gravityWeight) * z;

    final gravityMagnitude = math.sqrt(
      _gravityX * _gravityX + _gravityY * _gravityY + _gravityZ * _gravityZ,
    );
    if (gravityMagnitude == 0) return null;

    final dynamicX = x - _gravityX;
    final dynamicY = y - _gravityY;
    final dynamicZ = z - _gravityZ;
    final verticalAcceleration =
        (dynamicX * _gravityX + dynamicY * _gravityY + dynamicZ * _gravityZ) /
        gravityMagnitude;
    final peak = verticalAcceleration.abs();

    if (peak <= rearmThreshold) {
      _armed = true;
      _samplesAboveThreshold = 0;
      _candidatePeak = 0;
      return null;
    }

    if (!_armed) return null;

    if (peak >= threshold) {
      _samplesAboveThreshold++;
      _candidatePeak = math.max(_candidatePeak, peak).toDouble();
    }

    if (_samplesAboveThreshold < confirmationSamples) return null;

    final lastEventAt = _lastEventAt;
    if (lastEventAt != null && timestamp.difference(lastEventAt) < cooldown) {
      return null;
    }

    _armed = false;
    _lastEventAt = timestamp;
    final confirmedPeak = _candidatePeak;
    _candidatePeak = 0;
    _samplesAboveThreshold = 0;
    return confirmedPeak;
  }
}
