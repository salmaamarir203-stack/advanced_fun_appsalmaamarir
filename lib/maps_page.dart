import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class MapsPage extends StatefulWidget {
  const MapsPage({super.key});

  @override
  State<MapsPage> createState() => _MapsPageState();
}

class _MapsPageState extends State<MapsPage> {
  final MapController controller = MapController();
  LatLng? me;
  String? error;

  Future<void> locate() async {
    try {
      var p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) {
        p = await Geolocator.requestPermission();
      }
      if (p == LocationPermission.denied ||
          p == LocationPermission.deniedForever) {
        setState(() => error = 'Permission refusée.');
        return;
      }
      final pos = await Geolocator.getCurrentPosition();
      final point = LatLng(pos.latitude, pos.longitude);
      setState(() {
        me = point;
        error = null;
      });
      controller.move(point, 15);
    } catch (e) {
      setState(() => error = 'Erreur : $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Maps')),
      body: Column(
        children: [
          if (error != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(error!, style: const TextStyle(color: Colors.red)),
            ),
          Expanded(
            child: FlutterMap(
              mapController: controller,
              options: const MapOptions(
                initialCenter: LatLng(33.5731, -7.5898), // Casablanca
                initialZoom: 12,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.salma.advanced_fun_app',
                ),
                if (me != null)
                  MarkerLayer(markers: [
                    Marker(
                      point: me!,
                      width: 48,
                      height: 48,
                      child: const Icon(Icons.location_pin,
                          color: Colors.red, size: 48),
                    ),
                  ]),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: locate,
        icon: const Icon(Icons.my_location),
        label: const Text('Ma position'),
      ),
    );
  }
}