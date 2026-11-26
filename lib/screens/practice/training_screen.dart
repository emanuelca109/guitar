import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/audio/guitar_audio_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/chords_data.dart';
import '../../data/practice_drills_data.dart';
import '../../data/strings_data.dart';
import '../../models/quiz_question.dart';
import '../../services/storage_service.dart';

class TrainingScreen extends StatefulWidget {
  const TrainingScreen({super.key});

  @override
  State<TrainingScreen> createState() => _TrainingScreenState();
}

class _TrainingScreenState extends State<TrainingScreen> {
  String? _activeDrillId;

  // Generic Quiz Drill state
  List<QuizQuestion> _currentQuestions = [];
  int _questionIndex = 0;
  int? _selectedAnswer;
  bool _answered = false;
  int _score = 0;
  bool _drillFinished = false;

  // Chord Change Speed Challenge State
  bool _chordSwitchActive = false;
  int _chordSwitchSecondsLeft = 60;
  int _chordSwitchCount = 0;
  Timer? _chordSwitchTimer;
  String _chordA = 'C';
  String _chordB = 'G';

  @override
  void dispose() {
    _chordSwitchTimer?.cancel();
    super.dispose();
  }

  void _startDrill(String drillId) {
    setState(() {
      _activeDrillId = drillId;
      _drillFinished = false;
      _questionIndex = 0;
      _selectedAnswer = null;
      _answered = false;
      _score = 0;
    });

    if (drillId == 'drill_strings') {
      _currentQuestions = StringsData.quizQuestions;
    } else if (drillId == 'drill_fretboard_notes') {
      _currentQuestions = PracticeDrillsData.fretboardNotesDrill;
    } else if (drillId == 'drill_chord_flashcards') {
      _currentQuestions = PracticeDrillsData.chordFlashcardsDrill;
    } else if (drillId == 'drill_chord_switch') {
      _startChordSwitchChallenge();
    } else if (drillId == 'drill_ear_training') {
      _currentQuestions = [
        QuizQuestion(
          question: 'Escucha este acorde. ¿Es Mayor (alegre/brillante) o Menor (melancólico)?',
          options: ['Acorde Mayor (C)', 'Acorde Menor (Am)'],
          correctIndex: 0,
          explanation: 'Es un acorde Mayor con 3ª mayor natural, que confiere brillo y estabilidad.',
          audioStringNumber: 5,
          audioFret: 3,
        ),
        QuizQuestion(
          question: 'Escucha la 6ª cuerda y luego la 1ª cuerda. Ambas son la misma nota (Mi). ¿A qué distancia están?',
          options: ['1 semitono', '1 tono', '2 octavas de distancia', 'No tienen relación'],
          correctIndex: 2,
          explanation: 'La 6ª cuerda (E2) y la 1ª cuerda (E4) están separadas por exactamente 2 octavas (4 veces la frecuencia: 82.4 Hz vs 329.6 Hz).',
          audioStringNumber: 1,
          audioFret: 0,
        ),
      ];
    }
  }

  void _submitAnswer(int index) {
    if (_answered) return;
    final q = _currentQuestions[_questionIndex];
    setState(() {
      _selectedAnswer = index;
      _answered = true;
      if (index == q.correctIndex) {
        _score++;
      }
    });

    // If question has audio, play it
    if (q.audioStringNumber != null && q.audioFret != null) {
      GuitarAudioService().playFret(q.audioStringNumber!, q.audioFret!);
    }
  }

  void _nextQuestion() {
    if (_questionIndex + 1 < _currentQuestions.length) {
      setState(() {
        _questionIndex++;
        _selectedAnswer = null;
        _answered = false;
      });
    } else {
      setState(() {
        _drillFinished = true;
      });
      final xpGained = _score * 20;
      StorageService().addXp(xpGained);
      StorageService().saveHighScore(_activeDrillId!, _score);
      StorageService().unlockBadge('entrenador_constante');
    }
  }

  // Chord switch challenge methods
  void _startChordSwitchChallenge() {
    setState(() {
      _chordSwitchActive = true;
      _chordSwitchSecondsLeft = 60;
      _chordSwitchCount = 0;
      _chordA = 'C';
      _chordB = 'G';
    });

    _chordSwitchTimer?.cancel();
    _chordSwitchTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_chordSwitchSecondsLeft > 0) {
        setState(() {
          _chordSwitchSecondsLeft--;
        });
      } else {
        _chordSwitchTimer?.cancel();
        setState(() {
          _chordSwitchActive = false;
        });
        StorageService().saveHighScore('chord_switch_60s', _chordSwitchCount);
        StorageService().addXp(_chordSwitchCount * 3);
        StorageService().unlockBadge('cambio_veloz');
      }
    });
  }

  void _incrementChordSwitch() {
    if (!_chordSwitchActive || _chordSwitchSecondsLeft <= 0) return;
    setState(() {
      _chordSwitchCount++;
    });
    // Strum alternating chord sound
    final chordToPlay = (_chordSwitchCount % 2 == 0) ? _chordA : _chordB;
    final chordModel = ChordsData.chords.firstWhere((c) => c.symbol == chordToPlay);
    GuitarAudioService().strumChord(chordModel.frets, delayMs: 20);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Entrenamiento y Retos'),
        leading: _activeDrillId != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  setState(() {
                    _activeDrillId = null;
                    _chordSwitchTimer?.cancel();
                  });
                },
              )
            : null,
      ),
      body: _activeDrillId == null
          ? _buildDrillsMenu()
          : (_activeDrillId == 'drill_chord_switch' ? _buildChordSwitchView() : _buildQuizDrillView()),
    );
  }

  Widget _buildDrillsMenu() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.gold.withOpacity(0.2),
                  AppColors.surfaceElevated,
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.gold.withOpacity(0.4)),
            ),
            child: const Row(
              children: [
                Icon(Icons.military_tech, color: AppColors.gold, size: 36),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gimnasio del Guitarrista',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Desarrolla memoria muscular, oído musical y velocidad con ejercicios interactivos y retos cronometrados.',
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // List of Drills
          ...PracticeDrillsData.drills.map((drill) {
            return ValueListenableBuilder(
              valueListenable: StorageService().progressNotifier,
              builder: (context, progress, _) {
                final bestScore = progress.highScores[drill.id];

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: InkWell(
                    onTap: () => _startDrill(drill.id),
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.primaryOrange.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(_getDrillIcon(drill.iconName), color: AppColors.primaryOrange, size: 26),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  drill.title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  drill.subtitle,
                                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Text(
                                      '+${drill.xpReward} XP',
                                      style: const TextStyle(
                                        color: AppColors.gold,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    if (bestScore != null) ...[
                                      const SizedBox(width: 12),
                                      Text(
                                        'Récord: $bestScore pts',
                                        style: const TextStyle(
                                          color: AppColors.success,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textMuted),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  IconData _getDrillIcon(String name) {
    switch (name) {
      case 'music_note':
        return Icons.music_note;
      case 'grid_view':
        return Icons.grid_view;
      case 'view_carousel':
        return Icons.view_carousel;
      case 'timer':
        return Icons.timer;
      case 'hearing':
        return Icons.hearing;
      default:
        return Icons.fitness_center;
    }
  }

  Widget _buildQuizDrillView() {
    if (_drillFinished) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.gold.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.gold, width: 3),
                ),
                child: const Icon(Icons.emoji_events, color: AppColors.gold, size: 64),
              ),
              const SizedBox(height: 24),
              const Text(
                '¡Entrenamiento Finalizado!',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 10),
              Text(
                'Puntuación: $_score de ${_currentQuestions.length} acertadas.',
                style: const TextStyle(fontSize: 16, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              Text(
                '+${_score * 20} XP sumados',
                style: const TextStyle(fontSize: 16, color: AppColors.primaryOrange, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 28),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _activeDrillId = null;
                  });
                },
                icon: const Icon(Icons.check),
                label: const Text('Volver al Menú'),
              ),
            ],
          ),
        ),
      );
    }

    final q = _currentQuestions[_questionIndex];

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(
            value: (_questionIndex + 1) / _currentQuestions.length,
            backgroundColor: AppColors.surfaceElevated,
            valueColor: const AlwaysStoppedAnimation(AppColors.primaryOrange),
          ),
          const SizedBox(height: 12),
          Text(
            'Pregunta ${_questionIndex + 1} de ${_currentQuestions.length}',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 16),

          Text(
            q.question,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 20),

          ...List.generate(q.options.length, (optIdx) {
            final isChosen = _selectedAnswer == optIdx;
            final isCorrect = optIdx == q.correctIndex;

            Color bgColor = AppColors.surfaceElevated;
            BorderSide border = const BorderSide(color: AppColors.cardBorder);

            if (_answered) {
              if (isCorrect) {
                bgColor = AppColors.success.withOpacity(0.25);
                border = const BorderSide(color: AppColors.success, width: 2);
              } else if (isChosen) {
                bgColor = AppColors.error.withOpacity(0.25);
                border = const BorderSide(color: AppColors.error, width: 2);
              }
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: InkWell(
                onTap: () => _submitAnswer(optIdx),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.fromBorderSide(border),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: isChosen
                            ? (_answered && isCorrect ? AppColors.success : AppColors.primaryOrange)
                            : AppColors.surface,
                        child: Text(
                          String.fromCharCode(65 + optIdx),
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          q.options[optIdx],
                          style: const TextStyle(fontSize: 14, color: Colors.white),
                        ),
                      ),
                      if (_answered && isCorrect)
                        const Icon(Icons.check_circle, color: AppColors.success, size: 20),
                      if (_answered && isChosen && !isCorrect)
                        const Icon(Icons.cancel, color: AppColors.error, size: 20),
                    ],
                  ),
                ),
              ),
            );
          }),

          if (_answered) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Text(
                q.explanation,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _nextQuestion,
              child: Text(_questionIndex + 1 < _currentQuestions.length ? 'Siguiente' : 'Ver Puntos'),
            ),
          ] else
            const Spacer(),
        ],
      ),
    );
  }

  Widget _buildChordSwitchView() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Column(
              children: [
                const Text(
                  'Reto: 60 Segundos de Cambio',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  'Alterna entre $_chordA y $_chordB. Cada vez que pongas los dedos limpios en el acorde y rasguees, pulsa el botón central.',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Countdown Timer
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.timer, color: AppColors.primaryOrange, size: 30),
              const SizedBox(width: 8),
              Text(
                '$_chordSwitchSecondsLeft s',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: _chordSwitchSecondsLeft <= 10 ? AppColors.error : AppColors.gold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Big Counter
          Center(
            child: Text(
              '$_chordSwitchCount',
              style: const TextStyle(
                fontSize: 72,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const Center(
            child: Text(
              'Cambios limpios logrados',
              style: TextStyle(fontSize: 14, color: AppColors.textMuted),
            ),
          ),

          const Spacer(),

          // Big Tap Button
          if (_chordSwitchSecondsLeft > 0)
            SizedBox(
              height: 70,
              child: ElevatedButton(
                onPressed: _incrementChordSwitch,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryOrange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: Text(
                  '¡CAMBIO! (${(_chordSwitchCount % 2 == 0) ? _chordA : _chordB})',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
            )
          else ...[
            ElevatedButton.icon(
              onPressed: _startChordSwitchChallenge,
              icon: const Icon(Icons.refresh),
              label: const Text('Intentar de Nuevo'),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () {
                setState(() {
                  _activeDrillId = null;
                });
              },
              child: const Text('Finalizar'),
            ),
          ],
        ],
      ),
    );
  }
}

