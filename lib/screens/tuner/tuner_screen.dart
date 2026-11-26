import 'dart:async';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/audio/guitar_audio_service.dart';
import '../../core/audio/pitch_detector.dart';
import '../../core/constants/musical_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../services/storage_service.dart';
import '../../widgets/tuner_gauge_widget.dart';

class TunerScreen extends StatefulWidget {
  const TunerScreen({super.key});

  @override
  State<TunerScreen> createState() => _TunerScreenState();
}

class _TunerScreenState extends State<TunerScreen> {
  final AudioPitchDetector _pitchDetector = AudioPitchDetector();
  StreamSubscription<PitchResult>? _pitchSub;
  PitchResult? _currentPitch;

  bool _isListening = false;
  bool _permissionDenied = false;

  // Selected string for targeted manual mode, or null for auto chromatic mode
  int? _lockedStringNumber;

  @override
  void initState() {
    super.initState();
    _startTuner();
  }

  @override
  void dispose() {
    _pitchSub?.cancel();
    _pitchDetector.stop();
    _pitchDetector.dispose();
    super.dispose();
  }

  Future<void> _startTuner() async {
    final status = await Permission.microphone.request();
    if (status.isGranted) {
      final started = await _pitchDetector.start();
      if (started) {
        setState(() {
          _isListening = true;
          _permissionDenied = false;
        });

        _pitchSub = _pitchDetector.pitchStream.listen((result) {
          if (mounted) {
            setState(() {
              _currentPitch = result;
              if (result.inTune) {
                StorageService().unlockBadge('afinador_pro');
              }
            });
          }
        });
      }
    } else {
      setState(() {
        _permissionDenied = true;
        _isListening = false;
      });
    }
  }

  Future<void> _toggleMic() async {
    if (_isListening) {
      await _pitchSub?.cancel();
      await _pitchDetector.stop();
      setState(() {
        _isListening = false;
      });
    } else {
      await _startTuner();
    }
  }

  void _playReferenceTone(int stringNum) {
    GuitarAudioService().playString(stringNum);
  }

  @override
  Widget build(BuildContext context) {
    final targetNoteString = _lockedStringNumber != null
        ? MusicalConstants.standardTuning[_lockedStringNumber! - 1].englishName
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Afinador de Guitarra'),
        actions: [
          IconButton(
            icon: Icon(
              _isListening ? Icons.mic : Icons.mic_off,
              color: _isListening ? AppColors.success : AppColors.error,
            ),
            tooltip: _isListening ? 'Silenciar micrófono' : 'Activar micrófono',
            onPressed: _toggleMic,
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Permission warning if applicable
            if (_permissionDenied)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.error),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning, color: AppColors.error),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Permiso de micrófono no concedido. Puedes afinar de oído pulsando los botones de cuerda abajo para oír el tono de referencia.',
                        style: TextStyle(fontSize: 12, color: Colors.white),
                      ),
                    ),
                    TextButton(
                      onPressed: openAppSettings,
                      child: const Text('Ajustes', style: TextStyle(color: AppColors.gold)),
                    ),
                  ],
                ),
              ),

            // Mode Selector: Automático (Cromático) vs Bloquear Cuerda
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _lockedStringNumber == null
                        ? 'Modo: Cromático Automático'
                        : 'Modo: $_lockedStringNumberª Cuerda Fija (${MusicalConstants.standardTuning[_lockedStringNumber! - 1].fullEnglishName})',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                  ),
                  if (_lockedStringNumber != null)
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _lockedStringNumber = null;
                        });
                      },
                      child: const Text('Auto', style: TextStyle(color: AppColors.primaryOrange)),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Main Analog Needle Gauge
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
                child: TunerGaugeWidget(
                  pitchResult: _currentPitch,
                  targetNote: targetNoteString,
                  isListening: _isListening,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // 6 Strings Quick Reference Tone Buttons
            const Text(
              'Afinación Estándar (Toca para escuchar tono de referencia):',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(6, (idx) {
                final stringNum = 6 - idx; // 6, 5, 4, 3, 2, 1
                final note = MusicalConstants.standardTuning[stringNum - 1];
                final isLocked = _lockedStringNumber == stringNum;
                final isDetected = _currentPitch?.nearestGuitarString == stringNum;

                return GestureDetector(
                  onTap: () {
                    _playReferenceTone(stringNum);
                    setState(() {
                      _lockedStringNumber = (_lockedStringNumber == stringNum ? null : stringNum);
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 48,
                    height: 64,
                    decoration: BoxDecoration(
                      color: isLocked
                          ? AppColors.primaryOrange
                          : (isDetected ? AppColors.gold.withOpacity(0.3) : AppColors.surfaceElevated),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isLocked
                            ? Colors.white
                            : (isDetected ? AppColors.gold : AppColors.cardBorder),
                        width: (isLocked || isDetected) ? 2 : 1,
                      ),
                      boxShadow: isDetected
                          ? [
                              BoxShadow(
                                color: AppColors.gold.withOpacity(0.4),
                                blurRadius: 8,
                              )
                            ]
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$stringNumª',
                          style: TextStyle(
                            fontSize: 10,
                            color: isLocked ? Colors.white70 : AppColors.textMuted,
                          ),
                        ),
                        Text(
                          note.englishName,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isLocked ? Colors.white : AppColors.gold,
                          ),
                        ),
                        Text(
                          '${note.octave}',
                          style: TextStyle(
                            fontSize: 10,
                            color: isLocked ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),

            const SizedBox(height: 20),

            // Tuning Tips Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.lightbulb_outline, color: AppColors.gold, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Consejos para una afinación perfecta',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _buildTip('Pasa el dedo suavemente con la yema o púa una sola vez por cuerda.'),
                    _buildTip('Silencia las cuerdas vecinas para evitar vibraciones por simpatía.'),
                    _buildTip('Si la cuerda está muy alta (aguda), desafínala un poco hacia abajo y vuelve a subir tensando hasta la marca verde.'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTip(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(color: AppColors.primaryOrange, fontSize: 14)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
