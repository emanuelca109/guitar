import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/audio/guitar_audio_service.dart';
import '../../core/theme/app_theme.dart';
import '../../services/storage_service.dart';

class MetronomeScreen extends StatefulWidget {
  const MetronomeScreen({super.key});

  @override
  State<MetronomeScreen> createState() => _MetronomeScreenState();
}

class _MetronomeScreenState extends State<MetronomeScreen> with SingleTickerProviderStateMixin {
  int _bpm = 100;
  bool _isPlaying = false;
  int _timeSignatureIndex = 2; // 0: 2/4, 1: 3/4, 2: 4/4, 3: 6/8
  double _volume = 0.8;

  int _currentBeat = 0;
  Timer? _timer;

  // Tap tempo
  final List<DateTime> _tapTimes = [];

  // Animation for pendulum swing
  late AnimationController _animController;
  late Animation<double> _pendulumAnim;

  final List<Map<String, dynamic>> _timeSignatures = [
    {'name': '2/4', 'beats': 2},
    {'name': '3/4', 'beats': 3},
    {'name': '4/4', 'beats': 4},
    {'name': '6/8', 'beats': 6},
  ];

  int get _beatsCount => _timeSignatures[_timeSignatureIndex]['beats'] as int;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (60000 / _bpm).round()),
    );
    _pendulumAnim = Tween<double>(begin: -0.35, end: 0.35).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  void _togglePlay() {
    if (_isPlaying) {
      _stop();
    } else {
      _start();
    }
  }

  void _start() {
    setState(() {
      _isPlaying = true;
      _currentBeat = 0;
    });

    _animController.duration = Duration(milliseconds: (60000 / _bpm).round());
    _animController.repeat(reverse: true);

    _playTick();

    final intervalMs = (60000 / _bpm).round();
    _timer = Timer.periodic(Duration(milliseconds: intervalMs), (t) {
      _playTick();
    });

    // Practice badge
    StorageService().unlockBadge('maestro_ritmo');
  }

  void _playTick() {
    final isAccent = (_currentBeat == 0);
    GuitarAudioService().playMetronomeClick(accent: isAccent, volume: _volume);

    setState(() {
      _currentBeat = (_currentBeat + 1) % _beatsCount;
    });
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    _animController.stop();
    _animController.reset();
    setState(() {
      _isPlaying = false;
      _currentBeat = 0;
    });
  }

  void _updateBpm(int newBpm) {
    final clamped = newBpm.clamp(40, 240);
    setState(() {
      _bpm = clamped;
    });
    if (_isPlaying) {
      _stop();
      _start();
    }
  }

  void _handleTapTempo() {
    final now = DateTime.now();
    _tapTimes.add(now);
    // Keep only last 4 taps
    if (_tapTimes.length > 4) {
      _tapTimes.removeAt(0);
    }

    if (_tapTimes.length >= 2) {
      int totalMs = 0;
      for (int i = 1; i < _tapTimes.length; i++) {
        totalMs += _tapTimes[i].difference(_tapTimes[i - 1]).inMilliseconds;
      }
      final avgInterval = totalMs / (_tapTimes.length - 1);
      if (avgInterval > 200 && avgInterval < 1800) {
        final calculatedBpm = (60000 / avgInterval).round();
        _updateBpm(calculatedBpm);
      }
    }
  }

  String _getTempoName(int bpm) {
    if (bpm < 60) return 'Largo (Muy lento)';
    if (bpm < 76) return 'Adagio (Lento y solemne)';
    if (bpm < 108) return 'Andante (Al paso, moderado)';
    if (bpm < 120) return 'Moderato';
    if (bpm < 168) return 'Allegro (Rápido y alegre)';
    return 'Presto (Muy rápido)';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Metrónomo'),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Pendulum Visual
            SizedBox(
              height: 120,
              child: AnimatedBuilder(
                animation: _pendulumAnim,
                builder: (context, child) {
                  return Transform.rotate(
                    angle: _isPlaying ? _pendulumAnim.value : 0.0,
                    alignment: Alignment.bottomCenter,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _isPlaying ? AppColors.gold : AppColors.textMuted,
                            boxShadow: _isPlaying
                                ? [
                                    BoxShadow(
                                      color: AppColors.gold.withOpacity(0.6),
                                      blurRadius: 10,
                                      spreadRadius: 2,
                                    )
                                  ]
                                : null,
                          ),
                        ),
                        Container(
                          width: 4,
                          height: 80,
                          color: AppColors.cardBorder,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // Visual Beat Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_beatsCount, (index) {
                final isCurrent = _isPlaying && (_currentBeat == (index + 1) % _beatsCount);
                final isAccent = (index == 0);

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 80),
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  width: isCurrent ? 28 : 16,
                  height: isCurrent ? 28 : 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCurrent
                        ? (isAccent ? AppColors.primaryOrange : AppColors.gold)
                        : AppColors.surfaceElevated,
                    border: Border.all(
                      color: isAccent ? AppColors.primaryOrange : AppColors.cardBorder,
                      width: 1.5,
                    ),
                    boxShadow: isCurrent
                        ? [
                            BoxShadow(
                              color: (isAccent ? AppColors.primaryOrange : AppColors.gold).withOpacity(0.8),
                              blurRadius: 12,
                              spreadRadius: 3,
                            )
                          ]
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isCurrent ? Colors.black : AppColors.textMuted,
                    ),
                  ),
                );
              }),
            ),

            const SizedBox(height: 24),

            // BPM Display
            Text(
              '$_bpm',
              style: const TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
            Text(
              _getTempoName(_bpm),
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.gold,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 16),

            // BPM Slider
            Slider(
              value: _bpm.toDouble(),
              min: 40,
              max: 240,
              divisions: 200,
              onChanged: (val) => _updateBpm(val.round()),
            ),

            // BPM Fine adjustments (-5, -1, +1, +5)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildAdjustBtn('-5', () => _updateBpm(_bpm - 5)),
                const SizedBox(width: 8),
                _buildAdjustBtn('-1', () => _updateBpm(_bpm - 1)),
                const SizedBox(width: 16),
                // Tap tempo button
                OutlinedButton(
                  onPressed: _handleTapTempo,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  child: const Text('TAP TEMPO', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                const SizedBox(width: 16),
                _buildAdjustBtn('+1', () => _updateBpm(_bpm + 1)),
                const SizedBox(width: 8),
                _buildAdjustBtn('+5', () => _updateBpm(_bpm + 5)),
              ],
            ),

            const SizedBox(height: 28),

            // Time Signature selector
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_timeSignatures.length, (idx) {
                final isSelected = _timeSignatureIndex == idx;
                final ts = _timeSignatures[idx];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: ChoiceChip(
                    label: Text(ts['name'] as String),
                    selected: isSelected,
                    selectedColor: AppColors.primaryOrange,
                    backgroundColor: AppColors.surfaceElevated,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textSecondary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _timeSignatureIndex = idx;
                          _currentBeat = 0;
                        });
                      }
                    },
                  ),
                );
              }),
            ),

            const SizedBox(height: 20),

            // Volume Slider
            Row(
              children: [
                Icon(
                  _volume == 0 ? Icons.volume_off : Icons.volume_up,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                Expanded(
                  child: Slider(
                    value: _volume,
                    min: 0.0,
                    max: 1.0,
                    onChanged: (val) {
                      setState(() {
                        _volume = val;
                      });
                    },
                  ),
                ),
                Text(
                  '${(_volume * 100).toInt()}%',
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Main Big Play/Stop Button
            SizedBox(
              width: double.infinity,
              height: 58,
              child: ElevatedButton.icon(
                onPressed: _togglePlay,
                icon: Icon(_isPlaying ? Icons.stop : Icons.play_arrow, size: 28),
                label: Text(
                  _isPlaying ? 'Detener Metrónomo' : 'Iniciar Metrónomo',
                  style: const TextStyle(fontSize: 18),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isPlaying ? AppColors.error : AppColors.primaryOrange,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdjustBtn(String label, VoidCallback onPressed) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

