import 'package:flutter/material.dart';
import 'app.dart';
import 'core/audio/guitar_audio_service.dart';
import 'services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize offline local storage
  await StorageService().init();

  // Pre-initialize guitar sound synthesis and audio pools
  await GuitarAudioService().initialize();

  runApp(const GuitarLabApp());
}
