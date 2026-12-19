import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class GpsPage extends StatefulWidget {
  const GpsPage({super.key});

  @override
  State<GpsPage> createState() => _GpsPageState();
}

class _GpsPageState extends State<GpsPage> {
  Position? position;
  String? error;
  bool loading = false;

  Future<void> getPosition() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      // 1. Le GPS est-il activé ?
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        setState(() {
          error = 'Le GPS est désactivé.';
          loading = false;
        });
        return;
      }

      // 2. Demander la permission
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          error = 'Permission refusée.';
          loading = false;
        });
        return;
      }

      // 3. Lire la position
      final pos = await Geolocator.getCurrentPosition();
      setState(() {
        position = pos;
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = 'Erreur GPS : $e';
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('GPS')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.my_location, size: 80),
            const SizedBox(height: 24),
            if (loading) const CircularProgressIndicator(),
            if (error != null)
              Text(error!, style: const TextStyle(color: Colors.red)),
            if (position != null) ...[
              Text('Latitude : ${position!.latitude.toStringAsFixed(5)}',
                  style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 8),
              Text('Longitude : ${position!.longitude.toStringAsFixed(5)}',
                  style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 8),
              Text('Précision : ${position!.accuracy.toStringAsFixed(0)} m'),
            ],
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: loading ? null : getPosition,
              icon: const Icon(Icons.gps_fixed),
              label: const Text('Ma position'),
            ),
          ],
        ),
      ),
    );
  }
}