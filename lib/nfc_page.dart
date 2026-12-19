import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:nfc_manager/nfc_manager.dart';

class NfcPage extends StatefulWidget {
  const NfcPage({super.key});

  @override
  State<NfcPage> createState() => _NfcPageState();
}

class _NfcPageState extends State<NfcPage> {
  bool available = false;
  bool reading = false;
  String result = '';

  @override
  void initState() {
    super.initState();
    check();
  }

  Future<void> check() async {
    if (kIsWeb) return; // NFC n'existe pas sur le web
    try {
      available = await NfcManager.instance.isAvailable();
    } catch (_) {
      available = false;
    }
    if (mounted) setState(() {});
  }

  Future<void> startReading() async {
    setState(() {
      reading = true;
      result = 'Approche un tag NFC du téléphone...';
    });
    await NfcManager.instance.startSession(onDiscovered: (tag) async {
      setState(() {
        result = 'Tag détecté :\n${tag.data}';
        reading = false;
      });
      await NfcManager.instance.stopSession();
    });
  }

  @override
  void dispose() {
    if (!kIsWeb) NfcManager.instance.stopSession();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('NFC')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.nfc, size: 80),
              const SizedBox(height: 16),
              if (!available)
                const Text(
                  'NFC non disponible ici (le NFC marche seulement sur un vrai téléphone Android ou iPhone).',
                  textAlign: TextAlign.center,
                ),
              if (result.isNotEmpty) Text(result, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: available && !reading ? startReading : null,
                icon: const Icon(Icons.nfc),
                label: const Text('Lire un tag'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}