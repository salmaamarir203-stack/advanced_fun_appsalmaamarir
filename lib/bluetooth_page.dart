import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BluetoothPage extends StatefulWidget {
  const BluetoothPage({super.key});

  @override
  State<BluetoothPage> createState() => _BluetoothPageState();
}

class _BluetoothPageState extends State<BluetoothPage> {
  List<ScanResult> results = [];
  bool scanning = false;
  String? error;

  Future<void> scan() async {
    setState(() {
      results = [];
      error = null;
      scanning = true;
    });
    try {
      if (!await FlutterBluePlus.isSupported) {
        setState(() {
          error = 'Bluetooth non supporté sur cet appareil.';
          scanning = false;
        });
        return;
      }
      FlutterBluePlus.scanResults.listen((r) {
        if (mounted) setState(() => results = r);
      });
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 8));
    } catch (e) {
      error = 'Erreur Bluetooth : $e';
    }
    if (mounted) setState(() => scanning = false);
  }

  @override
  void dispose() {
    FlutterBluePlus.stopScan();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bluetooth')),
      body: Column(
        children: [
          if (error != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(error!, style: const TextStyle(color: Colors.red)),
            ),
          if (scanning) const LinearProgressIndicator(),
          Expanded(
            child: results.isEmpty
                ? const Center(child: Text('Aucun appareil. Lance un scan.'))
                : ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (_, i) {
                      final r = results[i];
                      final name = r.device.platformName.isEmpty
                          ? 'Appareil sans nom'
                          : r.device.platformName;
                      return ListTile(
                        leading: const Icon(Icons.bluetooth),
                        title: Text(name),
                        subtitle: Text(r.device.remoteId.str),
                        trailing: Text('${r.rssi} dBm'),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: scanning ? null : scan,
        icon: const Icon(Icons.search),
        label: const Text('Scanner'),
      ),
    );
  }
}