import 'dart:async';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import '../../core/audio/guitar_audio_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/chords_data.dart';
import '../../models/chord.dart';
import '../../models/song.dart';
import '../../services/storage_service.dart';
import '../../widgets/chord_diagram_widget.dart';

class SongPlayerScreen extends StatefulWidget {
  final SongModel song;

  const SongPlayerScreen({super.key, required this.song});

  @override
  State<SongPlayerScreen> createState() => _SongPlayerScreenState();
}

class _SongPlayerScreenState extends State<SongPlayerScreen> {
  late int _bpm;
  bool _isPlaying = false;
  Timer? _metronomeTimer;

  int _currentStepIndex = 0;
  int _currentBeat = 0; // 0 to beatsPerChord - 1

  // Opciones de audio para práctica
  bool _playStrum = true;
  bool _playClick = true;

  // Pista de audio del archivo importado
  AudioPlayer? _backingAudioPlayer;
  bool _hasAudioFile = false;
  bool _playBackingTrack = false;

  // 0: Modo Práctica Guiada (Metrónomo y Diagramas)
  // 1: Modo Cancionero (Letra Completa con Cifrado)
  int _selectedMode = 0;

  @override
  void initState() {
    super.initState();
    _bpm = widget.song.bpm;

    final path = widget.song.audioFilePath;
    if (path != null && path.isNotEmpty) {
      try {
        final file = File(path);
        if (file.existsSync()) {
          _hasAudioFile = true;
          _playBackingTrack = true;
          _backingAudioPlayer = AudioPlayer();
          _backingAudioPlayer?.setReleaseMode(ReleaseMode.stop);
        }
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _metronomeTimer?.cancel();
    _backingAudioPlayer?.dispose();
    super.dispose();
  }

  ChordModel _findChord(String chordSymbol) {
    return ChordsData.findChord(chordSymbol);
  }

  void _togglePlay() {
    if (_isPlaying) {
      _stopPlay();
    } else {
      _startPlay();
    }
  }

  void _startPlay() {
    setState(() {
      _isPlaying = true;
    });

    if (_hasAudioFile && _playBackingTrack && widget.song.audioFilePath != null) {
      _backingAudioPlayer?.play(DeviceFileSource(widget.song.audioFilePath!));
    }

    final intervalMs = (60000 / _bpm).round();
    _metronomeTimer = Timer.periodic(Duration(milliseconds: intervalMs), (timer) {
      if (widget.song.progression.isEmpty) return;
      final currentProgression = widget.song.progression[_currentStepIndex];
      final isFirstBeatOfChord = (_currentBeat == 0);

      // Play click sound: accent if beat 0
      if (_playClick) {
        GuitarAudioService().playMetronomeClick(accent: isFirstBeatOfChord);
      }

      // If first beat of chord, also strum the chord if enabled
      if (isFirstBeatOfChord && _playStrum) {
        final chord = _findChord(currentProgression.chord);
        GuitarAudioService().strumChord(chord.frets, delayMs: 25);
      }

      setState(() {
        _currentBeat++;
        if (_currentBeat >= currentProgression.beats) {
          _currentBeat = 0;
          _currentStepIndex = (_currentStepIndex + 1) % widget.song.progression.length;
          if (_currentStepIndex == 0) {
            StorageService().addPracticeMinutes(1);
            StorageService().unlockBadge('practicante_canciones');
          }
        }
      });
    });
  }

  void _stopPlay() {
    _metronomeTimer?.cancel();
    _metronomeTimer = null;
    _backingAudioPlayer?.pause();
    setState(() {
      _isPlaying = false;
    });
  }

  void _adjustBpm(int delta) {
    final newBpm = (_bpm + delta).clamp(40, 220);
    if (newBpm != _bpm) {
      setState(() {
        _bpm = newBpm;
      });
      if (_isPlaying) {
        _stopPlay();
        _startPlay();
      }
    }
  }

  void _showChordPopup(BuildContext context, String chordSymbol) {
    final chord = _findChord(chordSymbol);
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${chord.symbol} (${chord.name})',
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryOrange),
              ),
              IconButton(
                icon: const Icon(Icons.volume_up, color: AppColors.gold),
                onPressed: () {
                  GuitarAudioService().strumChord(chord.frets);
                },
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ChordDiagramWidget(
                chord: chord,
                width: 170,
                height: 200,
                showTitle: false,
                showPlayButton: false,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: chord.stringByStringDetails.map((s) {
                    return Text(
                      s.description,
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cerrar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.song.title),
        actions: [
          IconButton(
            icon: Icon(
              _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
              color: _isPlaying ? AppColors.gold : AppColors.primaryOrange,
            ),
            tooltip: _isPlaying ? 'Pausar Metrónomo' : 'Iniciar Metrónomo',
            onPressed: _togglePlay,
          ),
        ],
      ),
      body: Column(
        children: [
          // Mode Tabs: Modo Práctica vs Modo Letra Completa
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: AppColors.surfaceElevated,
            child: Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Modo Práctica (Ritmo)')),
                    selected: _selectedMode == 0,
                    selectedColor: AppColors.primaryOrange,
                    backgroundColor: AppColors.surface,
                    labelStyle: TextStyle(
                      color: _selectedMode == 0 ? Colors.white : AppColors.textSecondary,
                      fontWeight: _selectedMode == 0 ? FontWeight.bold : FontWeight.normal,
                      fontSize: 12,
                    ),
                    onSelected: (val) {
                      if (val) setState(() => _selectedMode = 0);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Letra y Cifrado')),
                    selected: _selectedMode == 1,
                    selectedColor: AppColors.gold,
                    backgroundColor: AppColors.surface,
                    labelStyle: TextStyle(
                      color: _selectedMode == 1 ? Colors.black : AppColors.textSecondary,
                      fontWeight: _selectedMode == 1 ? FontWeight.bold : FontWeight.normal,
                      fontSize: 12,
                    ),
                    onSelected: (val) {
                      if (val) setState(() => _selectedMode = 1);
                    },
                  ),
                ),
              ],
            ),
          ),

          // BPM & Strumming Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: AppColors.card,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.speed, color: AppColors.primaryOrange, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      '$_bpm BPM',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '(${widget.song.timeSignature})',
                      style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                  ],
                ),
                Row(
                  children: [
                    // Click toggle
                    InkWell(
                      onTap: () => setState(() => _playClick = !_playClick),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                        decoration: BoxDecoration(
                          color: _playClick ? AppColors.primaryOrange.withOpacity(0.2) : AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: _playClick ? AppColors.primaryOrange : AppColors.cardBorder),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.timer_outlined, size: 14, color: _playClick ? AppColors.primaryOrange : AppColors.textMuted),
                            const SizedBox(width: 3),
                            Text('Click', style: TextStyle(fontSize: 11, color: _playClick ? Colors.white : AppColors.textMuted)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Strum toggle
                    InkWell(
                      onTap: () => setState(() => _playStrum = !_playStrum),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                        decoration: BoxDecoration(
                          color: _playStrum ? AppColors.gold.withOpacity(0.2) : AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: _playStrum ? AppColors.gold : AppColors.cardBorder),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.music_note, size: 14, color: _playStrum ? AppColors.gold : AppColors.textMuted),
                            const SizedBox(width: 3),
                            Text('Acorde', style: TextStyle(fontSize: 11, color: _playStrum ? Colors.white : AppColors.textMuted)),
                          ],
                        ),
                      ),
                    ),
                    if (_hasAudioFile) ...[
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: () {
                          setState(() => _playBackingTrack = !_playBackingTrack);
                          if (!_playBackingTrack) {
                            _backingAudioPlayer?.pause();
                          } else if (_isPlaying && widget.song.audioFilePath != null) {
                            _backingAudioPlayer?.play(DeviceFileSource(widget.song.audioFilePath!));
                          }
                        },
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                          decoration: BoxDecoration(
                            color: _playBackingTrack ? AppColors.gold.withOpacity(0.2) : AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: _playBackingTrack ? AppColors.gold : AppColors.cardBorder),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.audiotrack, size: 14, color: _playBackingTrack ? AppColors.gold : AppColors.textMuted),
                              const SizedBox(width: 3),
                              Text('Pista', style: TextStyle(fontSize: 11, color: _playBackingTrack ? Colors.white : AppColors.textMuted)),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => _adjustBpm(-5),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(Icons.remove, size: 16, color: AppColors.primaryOrange),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => _adjustBpm(5),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(Icons.add, size: 16, color: AppColors.primaryOrange),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Main View Content
          Expanded(
            child: _selectedMode == 0 ? _buildGuidedPracticeView() : _buildFullLyricsView(),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(12),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.cardBorder)),
        ),
        child: ElevatedButton.icon(
          onPressed: _togglePlay,
          icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, size: 24),
          label: Text(
            _isPlaying ? 'Pausar Metrónomo y Sonido' : 'Iniciar Metrónomo y Tocar (${widget.song.bpm} BPM)',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: _isPlaying ? AppColors.gold : AppColors.primaryOrange,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // VISTA 1: MODO PRÁCTICA CON METRÓNOMO
  // ==========================================
  Widget _buildGuidedPracticeView() {
    if (widget.song.progression.isEmpty) {
      return const Center(child: Text('Esta canción no tiene progresión cargada.'));
    }

    final currentProg = widget.song.progression[_currentStepIndex];
    final nextStepIndex = (_currentStepIndex + 1) % widget.song.progression.length;
    final nextProg = widget.song.progression[nextStepIndex];

    final currentChord = _findChord(currentProg.chord);
    final nextChord = _findChord(nextProg.chord);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Visual Metronome Pulse Dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(currentProg.beats, (bIdx) {
              final isActive = (_currentBeat == bIdx) && _isPlaying;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 100),
                margin: const EdgeInsets.symmetric(horizontal: 6),
                width: isActive ? 22 : 14,
                height: isActive ? 22 : 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive
                      ? (bIdx == 0 ? AppColors.primaryOrange : AppColors.gold)
                      : AppColors.cardBorder,
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: (bIdx == 0 ? AppColors.primaryOrange : AppColors.gold).withOpacity(0.8),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ]
                      : null,
                ),
              );
            }),
          ),

          const SizedBox(height: 14),

          // Secuencia de Progresión (Toca para ir a cualquier compás)
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: widget.song.progression.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final p = widget.song.progression[idx];
                final isCurr = idx == _currentStepIndex;
                return InkWell(
                  onTap: () {
                    setState(() {
                      _currentStepIndex = idx;
                      _currentBeat = 0;
                    });
                    if (_playStrum) {
                      final c = _findChord(p.chord);
                      GuitarAudioService().strumChord(c.frets);
                    }
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isCurr ? AppColors.primaryOrange : AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isCurr ? AppColors.gold : AppColors.cardBorder,
                        width: isCurr ? 2 : 1,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '${idx + 1}. ${p.chord}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isCurr ? Colors.black : Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Active Chord (Prominent)
              Expanded(
                flex: 6,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: _isPlaying ? AppColors.primaryOrange : AppColors.cardBorder,
                      width: 2,
                    ),
                    boxShadow: _isPlaying
                        ? [
                            BoxShadow(
                              color: AppColors.primaryOrange.withOpacity(0.2),
                              blurRadius: 12,
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'ACORDE ACTUAL',
                        style: TextStyle(
                          color: AppColors.primaryOrange,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        currentChord.symbol,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        currentChord.name,
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 10),
                      ChordDiagramWidget(
                        chord: currentChord,
                        width: 150,
                        height: 175,
                        showTitle: false,
                        showPlayButton: false,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 14),

              // Next Chord preview (Prepara tu mano)
              Expanded(
                flex: 4,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'SIGUIENTE',
                        style: TextStyle(
                          color: AppColors.gold,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        nextChord.symbol,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.gold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ChordDiagramWidget(
                        chord: nextChord,
                        width: 105,
                        height: 140,
                        showTitle: false,
                        showPlayButton: false,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Lyric snippet
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Column(
              children: [
                Text(
                  '"${currentProg.lyricSnippet}"',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Rasgueo: ${widget.song.strummingPattern}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.gold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Guía Cuerda por Cuerda del acorde actual para memorizar
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.touch_app, color: AppColors.primaryOrange, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      'Digitación para ${currentChord.symbol}:',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: currentChord.stringByStringDetails.map((info) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: info.isMuted
                              ? AppColors.error.withOpacity(0.5)
                              : (info.isOpen ? AppColors.gold.withOpacity(0.5) : AppColors.primaryOrange.withOpacity(0.5)),
                        ),
                      ),
                      child: Text(
                        '${info.stringNumber}ª: ${info.isMuted ? 'X' : (info.isOpen ? 'Aire' : 'Traste ${info.fret}')}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: info.isMuted
                              ? AppColors.error
                              : (info.isOpen ? AppColors.gold : Colors.white),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // VISTA 2: MODO CANCIONERO (LETRA COMPLETA CON ACORDES)
  // ==========================================
  Widget _buildFullLyricsView() {
    final lyrics = widget.song.fullLyricsWithChords.isNotEmpty
        ? widget.song.fullLyricsWithChords
        : _generateLyricsFromProgression();

    final lines = lyrics.split('\n');

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(18.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner en vivo si el metrónomo está corriendo
          if (_isPlaying && widget.song.progression.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: AppColors.primaryOrange.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primaryOrange),
              ),
              child: Row(
                children: [
                  const Icon(Icons.volume_up, color: AppColors.gold, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'En vivo: Acorde [${widget.song.progression[_currentStepIndex].chord}] • Pulso ${_currentBeat + 1}/${widget.song.progression[_currentStepIndex].beats} ($_bpm BPM)',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Chords list at top
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Toca un acorde para ver su postura: ',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              ...widget.song.requiredChords.map((ch) {
                final chord = _findChord(ch);
                return InkWell(
                  onTap: () {
                    if (_playStrum) {
                      GuitarAudioService().strumChord(chord.frets);
                    }
                    _showChordPopup(context, ch);
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryOrange.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.primaryOrange),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          ch,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.volume_up, size: 14, color: AppColors.gold),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),

          const Divider(height: 28),

          // Lyric Lines with styled Chords
          ...lines.map((line) => _buildLyricLine(line)),
        ],
      ),
    );
  }

  String _generateLyricsFromProgression() {
    final buffer = StringBuffer();
    for (final b in widget.song.progression) {
      buffer.writeln('[${b.chord}] ${b.lyricSnippet}');
    }
    return buffer.toString();
  }

  bool _isSectionHeader(String line) {
    final t = line.trim().toLowerCase();
    if (!t.startsWith('[')) return false;
    return t.contains('verso') ||
        t.contains('coro') ||
        t.contains('intro') ||
        t.contains('puente') ||
        t.contains('solo') ||
        t.contains('outro') ||
        t.contains('estribillo') ||
        t.contains('interludio') ||
        t.contains('parte') ||
        t.contains('final') ||
        t.contains('coda');
  }

  bool _isValidChordToken(String token) {
    final clean = token.replaceAll('[', '').replaceAll(']', '').trim();
    if (clean.isEmpty) return false;
    final lower = clean.toLowerCase();
    if (lower.startsWith('intro') ||
        lower.startsWith('verso') ||
        lower.startsWith('coro') ||
        lower.startsWith('puente') ||
        lower.startsWith('solo') ||
        lower.startsWith('outro') ||
        lower.startsWith('estribillo') ||
        lower.startsWith('parte') ||
        lower.startsWith('interludio') ||
        lower.startsWith('final') ||
        lower.startsWith('coda')) {
      return false;
    }
    return true;
  }

  Widget _buildLyricLine(String line) {
    if (line.trim().isEmpty) {
      return const SizedBox(height: 12);
    }

    if (_isSectionHeader(line)) {
      return Padding(
        padding: const EdgeInsets.only(top: 14.0, bottom: 6.0),
        child: Text(
          line,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.gold,
            letterSpacing: 0.5,
          ),
        ),
      );
    }

    // Parse chords like [C], [G], [Am] inside the line
    final regex = RegExp(r'\[(.*?)\]');
    final matches = regex.allMatches(line);

    if (matches.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 6.0),
        child: Text(
          line,
          style: const TextStyle(fontSize: 15, color: Colors.white70, height: 1.4),
        ),
      );
    }

    final List<InlineSpan> spans = [];
    int lastIndex = 0;

    for (final m in matches) {
      if (m.start > lastIndex) {
        spans.add(TextSpan(
          text: line.substring(lastIndex, m.start),
          style: const TextStyle(fontSize: 15, color: Colors.white, height: 1.6),
        ));
      }

      final rawToken = m.group(1) ?? '';
      if (_isValidChordToken(rawToken)) {
        final chord = _findChord(rawToken);
        spans.add(WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: GestureDetector(
            onTap: () {
              GuitarAudioService().strumChord(chord.frets);
              _showChordPopup(context, chord.symbol);
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primaryOrange.withOpacity(0.2),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.primaryOrange.withOpacity(0.6)),
              ),
              child: Text(
                rawToken,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.gold,
                ),
              ),
            ),
          ),
        ));
      } else {
        spans.add(TextSpan(
          text: '[$rawToken]',
          style: const TextStyle(fontSize: 14, color: AppColors.gold, fontWeight: FontWeight.bold),
        ));
      }

      lastIndex = m.end;
    }

    if (lastIndex < line.length) {
      spans.add(TextSpan(
        text: line.substring(lastIndex),
        style: const TextStyle(fontSize: 15, color: Colors.white, height: 1.6),
      ));
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: RichText(
        text: TextSpan(children: spans),
      ),
    );
  }
}
