import 'package:flutter_test/flutter_test.dart';
import 'package:roadsense_app/utils/bump_detector.dart';

void main() {
  group('BumpDetector', () {
    test('detects a confirmed vertical peak when the phone is upright', () {
      final detector = BumpDetector();
      final start = DateTime(2026, 1, 1);

      expect(detector.addSample(x: 0, y: 0, z: 9.81, timestamp: start), isNull);
      expect(
        detector.addSample(
          x: 0,
          y: 0,
          z: 15,
          timestamp: start.add(const Duration(milliseconds: 20)),
        ),
        isNull,
      );

      final peak = detector.addSample(
        x: 0,
        y: 0,
        z: 15,
        timestamp: start.add(const Duration(milliseconds: 40)),
      );

      expect(peak, isNotNull);
      expect(peak!, greaterThanOrEqualTo(detector.threshold));
    });

    test('detects along the gravity direction when the phone is sideways', () {
      final detector = BumpDetector();
      final start = DateTime(2026, 1, 1);

      detector.addSample(x: 9.81, y: 0, z: 0, timestamp: start);
      detector.addSample(
        x: 15,
        y: 0,
        z: 0,
        timestamp: start.add(const Duration(milliseconds: 20)),
      );

      final peak = detector.addSample(
        x: 15,
        y: 0,
        z: 0,
        timestamp: start.add(const Duration(milliseconds: 40)),
      );

      expect(peak, isNotNull);
      expect(peak!, greaterThanOrEqualTo(detector.threshold));
    });

    test('emits once until the signal settles and the cooldown passes', () {
      final detector = BumpDetector();
      final start = DateTime(2026, 1, 1);

      detector.addSample(x: 0, y: 0, z: 9.81, timestamp: start);
      detector.addSample(
        x: 0,
        y: 0,
        z: 15,
        timestamp: start.add(const Duration(milliseconds: 20)),
      );
      expect(
        detector.addSample(
          x: 0,
          y: 0,
          z: 15,
          timestamp: start.add(const Duration(milliseconds: 40)),
        ),
        isNotNull,
      );

      expect(
        detector.addSample(
          x: 0,
          y: 0,
          z: 15,
          timestamp: start.add(const Duration(milliseconds: 60)),
        ),
        isNull,
      );

      detector.addSample(
        x: 0,
        y: 0,
        z: 9.81,
        timestamp: start.add(const Duration(milliseconds: 80)),
      );
      for (var index = 5; index <= 44; index++) {
        detector.addSample(
          x: 0,
          y: 0,
          z: 9.81,
          timestamp: start.add(Duration(milliseconds: index * 20)),
        );
      }
      detector.addSample(
        x: 0,
        y: 0,
        z: 15,
        timestamp: start.add(const Duration(milliseconds: 900)),
      );
      expect(
        detector.addSample(
          x: 0,
          y: 0,
          z: 15,
          timestamp: start.add(const Duration(milliseconds: 920)),
        ),
        isNotNull,
      );
    });

    test('does not trigger on steady gravity', () {
      final detector = BumpDetector();
      final start = DateTime(2026, 1, 1);

      for (var index = 0; index < 100; index++) {
        final result = detector.addSample(
          x: 0,
          y: 0,
          z: 9.81,
          timestamp: start.add(Duration(milliseconds: index * 20)),
        );
        expect(result, isNull);
      }
    });
  });
}
