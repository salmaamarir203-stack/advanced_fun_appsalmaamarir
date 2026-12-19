import 'package:flutter/material.dart';

import 'bluetooth_page.dart';
import 'camera_page.dart';
import 'gps_page.dart';
import 'maps_page.dart';
import 'micro_page.dart';
import 'nfc_page.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Advanced Fun App Salma Amarir',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const MainShell(),
    );
  }
}

class Feature {
  final String title;
  final IconData icon;
  const Feature(this.title, this.icon);
}

const micro = Feature('Micro', Icons.mic);
const camera = Feature('Caméra', Icons.camera_alt);
const gps = Feature('GPS', Icons.my_location);
const maps = Feature('Maps', Icons.map);
const bluetooth = Feature('Bluetooth', Icons.bluetooth);
const nfc = Feature('NFC', Icons.nfc);
const allFeatures = [micro, camera, gps, maps, bluetooth, nfc];

void openFeature(BuildContext context, Feature f) {
  Widget page;
  switch (f.title) {
    case 'Caméra':
      page = const CameraPage();
      break;
    case 'Micro':
      page = const MicroPage();
      break;
    case 'GPS':
      page = const GpsPage();
      break;
    case 'Maps':
      page = const MapsPage();
      break;
    case 'Bluetooth':
      page = const BluetoothPage();
      break;
    case 'NFC':
      page = const NfcPage();
      break;
    default:
      page = FeaturePage(f);
  }
  Navigator.push(context, MaterialPageRoute(builder: (_) => page));
}

class FeaturePage extends StatelessWidget {
  final Feature feature;
  const FeaturePage(this.feature, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(feature.title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(feature.icon, size: 80),
            const SizedBox(height: 12),
            Text(feature.title, style: const TextStyle(fontSize: 22)),
          ],
        ),
      ),
    );
  }
}

class FeatureGrid extends StatelessWidget {
  final List<Feature> items;
  const FeatureGrid(this.items, {super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      padding: const EdgeInsets.all(16),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      children: items
          .map((f) => Card(
                child: InkWell(
                  onTap: () => openFeature(context, f),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(f.icon, size: 40),
                      const SizedBox(height: 8),
                      Text(f.title),
                    ],
                  ),
                ),
              ))
          .toList(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;

  final titles = const ['Accueil', 'Médias', 'Position', 'Sans fil'];

  @override
  Widget build(BuildContext context) {
    final pages = [
      const FeatureGrid(allFeatures),
      const FeatureGrid([micro, camera]),
      const FeatureGrid([gps, maps]),
      const FeatureGrid([bluetooth, nfc]),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(titles[index])),
      drawer: Drawer(
        child: ListView(
          children: [
            const UserAccountsDrawerHeader(
              accountName: Text('Étudiant'),
              accountEmail: Text('Voir le profil'),
              currentAccountPicture: CircleAvatar(child: Text('É')),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profil'),
              onTap: () {
                Navigator.pop(context);
                openFeature(context, const Feature('Profil', Icons.person));
              },
            ),
            const Divider(),
            ...allFeatures.map((f) => ListTile(
                  leading: Icon(f.icon),
                  title: Text(f.title),
                  onTap: () {
                    Navigator.pop(context);
                    openFeature(context, f);
                  },
                )),
          ],
        ),
      ),
      body: pages[index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Accueil'),
          NavigationDestination(icon: Icon(Icons.perm_media), label: 'Médias'),
          NavigationDestination(icon: Icon(Icons.place), label: 'Position'),
          NavigationDestination(icon: Icon(Icons.wifi), label: 'Sans fil'),
        ],
      ),
    );
  }
}