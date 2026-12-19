import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

class MicroPage extends StatefulWidget {
  const MicroPage({super.key});

  @override
  State<MicroPage> createState() => _MicroPageState();
}

class _MicroPageState extends State<MicroPage> {
  final SpeechToText speech = SpeechToText();
  bool available = false;
  bool listening = false;
  String text = '';
  String? error;

  @override
  void initState() {
    super.initState();
    initSpeech();
  }

  Future<void> initSpeech() async {
    try {
      available = await speech.initialize(
        onError: (e) => setState(() {
          error = e.errorMsg;
          listening = false;
        }),
        onStatus: (s) {
          if (s == 'done' || s == 'notListening') {
            setState(() => listening = false);
          }
        },
      );
    } catch (e) {
      error = '$e';
    }
    setState(() {});
  }

  Future<void> start() async {
    setState(() {
      text = '';
      error = null;
      listening = true;
    });
    await speech.listen(
      localeId: 'fr_FR',
      onResult: (r) => setState(() => text = r.recognizedWords),
    );
  }

  Future<void> stop() async {
    await speech.stop();
    setState(() => listening = false);
  }

  @override
  void dispose() {
    speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Micro')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!available)
              const Text(
                  'Reconnaissance vocale non disponible. Vérifie la permission du micro.'),
            if (error != null)
              Text('Erreur : $error', style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 120),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                text.isEmpty
                    ? (listening ? 'Je t\'écoute...' : 'Appuie sur le micro et parle.')
                    : text,
                style: const TextStyle(fontSize: 18),
              ),
            ),
            const SizedBox(height: 32),
            FloatingActionButton.large(
              onPressed: !available ? null : (listening ? stop : start),
              backgroundColor: listening ? Colors.red : null,
              child: Icon(listening ? Icons.stop : Icons.mic),
            ),
          ],
        ),
      ),
    );
  }
}