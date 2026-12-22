import 'package:flutter/material.dart';
import '../services/bump_database.dart';

class SavedEventsScreen extends StatefulWidget {
  const SavedEventsScreen({super.key});

  @override
  State<SavedEventsScreen> createState() => _SavedEventsScreenState();
}

class _SavedEventsScreenState extends State<SavedEventsScreen> {
  List<Map<String, dynamic>> bumps = [];

  @override
  void initState() {
    super.initState();
    loadBumps();
  }

  Future<void> loadBumps() async {
    final data = await BumpDatabase.instance.getAllBumps();
    setState(() {
      bumps = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Saved Bump Events")),
      body: ListView.builder(
        itemCount: bumps.length,
        itemBuilder: (context, index) {
          final bump = bumps[index];
          return ListTile(
            leading: const Icon(Icons.warning, color: Colors.orange),
            title: Text("Lat: ${bump['latitude']}, Lon: ${bump['longitude']}"),
            subtitle: Text(
              "Magnitude: ${bump['magnitude']}  •  ${bump['timestamp']}",
            ),
          );
        },
      ),
    );
  }
}
