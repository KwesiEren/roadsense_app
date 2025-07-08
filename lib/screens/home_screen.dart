import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/sensor_provider.dart';
import 'map_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sensorProvider = Provider.of<SensorProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('RoadSense GH')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              sensorProvider.isDetecting
                  ? 'Detecting bumps...'
                  : 'Not detecting',
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                sensorProvider.toggleDetection();
              },
              child: Text(sensorProvider.isDetecting ? 'Stop' : 'Start'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MapScreen()),
                );
              },
              child: const Text('View Map'),
            ),
          ],
        ),
      ),
    );
  }
}
