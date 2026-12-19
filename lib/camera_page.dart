import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  CameraController? controller;
  XFile? photo;
  String? error;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    initCamera();
  }

  Future<void> initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() {
          error = 'Aucune caméra trouvée.';
          loading = false;
        });
        return;
      }
      controller = CameraController(cameras.first, ResolutionPreset.medium);
      await controller!.initialize();
      setState(() => loading = false);
    } catch (e) {
      setState(() {
        error = 'Erreur caméra : $e';
        loading = false;
      });
    }
  }

  Future<void> takePhoto() async {
    if (controller == null || !controller!.value.isInitialized) return;
    final file = await controller!.takePicture();
    setState(() => photo = file);
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Caméra')),
      body: Center(child: buildBody()),
    );
  }

  Widget buildBody() {
    if (loading) return const CircularProgressIndicator();
    if (error != null) return Text(error!);

    // Une photo a été prise : on l'affiche
    if (photo != null) {
      return Column(
        children: [
          Expanded(
            child: kIsWeb
                ? Image.network(photo!.path)
                : Image.file(File(photo!.path)),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: () => setState(() => photo = null),
              icon: const Icon(Icons.refresh),
              label: const Text('Reprendre'),
            ),
          ),
        ],
      );
    }

    // Sinon : aperçu de la caméra
    return Column(
      children: [
        Expanded(child: CameraPreview(controller!)),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FloatingActionButton(
            onPressed: takePhoto,
            child: const Icon(Icons.camera_alt),
          ),
        ),
      ],
    );
  }
}