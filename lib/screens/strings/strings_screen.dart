import 'package:flutter/material.dart';
import '../../core/audio/guitar_audio_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/strings_data.dart';
import '../../models/guitar_string.dart';
import '../../services/storage_service.dart';

class StringsScreen extends StatefulWidget {
  const StringsScreen({super.key});

  @override
  State<StringsScreen> createState() => _StringsScreenState();
}

class _StringsScreenState extends State<StringsScreen> {
  int _selectedStringNumber = 1; // 1 to 6
  bool _showQuiz = false;

  // Quiz state
  int _quizIndex = 0;
  int? _selectedAnswerIndex;
  bool _answered = false;
  int _score = 0;
  bool _quizFinished = false;

  GuitarStringModel get _currentString =>
      StringsData.strings.firstWhere((s) => s.number == _selectedStringNumber);

  void _selectString(int stringNumber) {
    setState(() {
      _selectedStringNumber = stringNumber;
    });
    GuitarAudioService().playString(stringNumber);
  }

  void _startQuiz() {
    setState(() {
      _showQuiz = true;
      _quizIndex = 0;
      _selectedAnswerIndex = null;
      _answered = false;
      _score = 0;
      _quizFinished = false;
    });
  }

  void _submitAnswer(int index) {
    if (_answered) return;
    final q = StringsData.quizQuestions[_quizIndex];
    setState(() {
      _selectedAnswerIndex = index;
      _answered = true;
      if (index == q.correctIndex) {
        _score++;
      }
    });
  }

  void _nextQuestion() {
    if (_quizIndex + 1 < StringsData.quizQuestions.length) {
      setState(() {
        _quizIndex++;
        _selectedAnswerIndex = null;
        _answered = false;
      });
    } else {
      setState(() {
        _quizFinished = true;
      });
      // Award XP
      StorageService().addXp(_score * 15);
      StorageService().unlockBadge('maestro_cuerdas');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Módulo de Cuerdas'),
        actions: [
          IconButton(
            icon: Icon(_showQuiz ? Icons.view_agenda : Icons.quiz, color: AppColors.primaryOrange),
            tooltip: _showQuiz ? 'Ver Cuerdas' : 'Hacer Cuestionario',
            onPressed: () {
              setState(() {
                _showQuiz = !_showQuiz;
              });
            },
          ),
        ],
      ),
      body: _showQuiz ? _buildQuizView() : _buildStringsExplorationView(),
    );
  }

  Widget _buildStringsExplorationView() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header info banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryOrange.withOpacity(0.15),
                  AppColors.surfaceElevated,
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primaryOrange.withOpacity(0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.touch_app, color: AppColors.primaryOrange, size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Toca cualquier cuerda en el mástil virtual para escuchar su sonido real y conocer su afinación e identificación física.',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Visual Guitar Neck with the 6 strings
          Container(
            height: 270,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            decoration: BoxDecoration(
              color: AppColors.woodFretboard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.woodDark, width: 3),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black45,
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                // Headstock / Nut label
                Container(
                  width: 38,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  alignment: Alignment.center,
                  child: const RotatedBox(
                    quarterTurns: 3,
                    child: Text(
                      'CEJUELA',
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // 6 Strings interactive column
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(6, (index) {
                      final stringNum = index + 1; // 1 to 6
                      final strData = StringsData.strings[index];
                      final isSelected = _selectedStringNumber == stringNum;
                      // String 6 (index 5) is thickest, string 1 (index 0) is thinnest
                      final thickness = 1.5 + (index * 0.9);

                      return GestureDetector(
                        onTap: () => _selectString(stringNum),
                        behavior: HitTestBehavior.opaque,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primaryOrange.withOpacity(0.2)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            border: isSelected
                                ? Border.all(color: AppColors.primaryOrange, width: 1.5)
                                : null,
                          ),
                          child: Row(
                            children: [
                              // String number badge
                              CircleAvatar(
                                radius: 12,
                                backgroundColor: isSelected
                                    ? AppColors.primaryOrange
                                    : AppColors.surfaceElevated,
                                child: Text(
                                  '$stringNumª',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? Colors.white : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),

                              // Physical wire line
                              Expanded(
                                child: Container(
                                  height: thickness,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.gold
                                        : (index >= 3 ? AppColors.stringBronze : AppColors.stringSilver),
                                    boxShadow: isSelected
                                        ? [
                                            BoxShadow(
                                              color: AppColors.gold.withOpacity(0.8),
                                              blurRadius: 8,
                                              spreadRadius: 1,
                                            )
                                          ]
                                        : null,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),

                              // Note badge
                              Container(
                                width: 75,
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primaryOrange
                                      : AppColors.surfaceElevated,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '${strData.spanishNote} (${strData.englishNote}${strData.octave})',
                                  style: TextStyle(
                                    color: isSelected ? Colors.white : AppColors.textPrimary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),

                              // Play audio button
                              IconButton(
                                icon: Icon(
                                  Icons.volume_up,
                                  color: isSelected ? AppColors.gold : AppColors.textMuted,
                                  size: 20,
                                ),
                                onPressed: () => _selectString(stringNum),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Detailed Card of the selected string
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primaryOrange.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${_currentString.number}ª',
                          style: const TextStyle(
                            color: AppColors.primaryOrange,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _currentString.technicalName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Afinación: ${_currentString.englishNote}${_currentString.octave} • ${_currentString.frequency.toStringAsFixed(2)} Hz',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.gold,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _selectString(_currentString.number),
                        icon: const Icon(Icons.play_arrow, size: 20),
                        label: const Text('Oír'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),

                  _buildDetailRow(
                    Icons.straighten,
                    'Calibre y textura',
                    _currentString.gaugeName,
                  ),
                  const SizedBox(height: 12),

                  _buildDetailRow(
                    Icons.visibility,
                    'Cómo identificarla físicamente',
                    _currentString.physicalDescription,
                  ),
                  const SizedBox(height: 12),

                  _buildDetailRow(
                    Icons.settings,
                    'Posición en el clavijero',
                    _currentString.tuningPegPosition,
                  ),
                  const SizedBox(height: 12),

                  _buildDetailRow(
                    Icons.lightbulb,
                    'Regla nemotécnica',
                    _currentString.mnemonicHint,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Start Quiz button
          ElevatedButton.icon(
            onPressed: _startQuiz,
            icon: const Icon(Icons.quiz),
            label: const Text('Comprobar lo aprendido (Cuestionario)'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.gold,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primaryOrange, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuizView() {
    if (_quizFinished) {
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
                '¡Cuestionario Completado!',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 12),
              Text(
                'Obtuviste $_score de ${StringsData.quizQuestions.length} respuestas correctas.',
                style: const TextStyle(fontSize: 16, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              Text(
                '+${_score * 15} XP ganados para tu perfil',
                style: const TextStyle(fontSize: 15, color: AppColors.primaryOrange, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 28),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _showQuiz = false;
                  });
                },
                icon: const Icon(Icons.arrow_back),
                label: const Text('Volver a las cuerdas'),
              ),
            ],
          ),
        ),
      );
    }

    final question = StringsData.quizQuestions[_quizIndex];

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Progress bar
          LinearProgressIndicator(
            value: (_quizIndex + 1) / StringsData.quizQuestions.length,
            backgroundColor: AppColors.surfaceElevated,
            valueColor: const AlwaysStoppedAnimation(AppColors.primaryOrange),
          ),
          const SizedBox(height: 12),
          Text(
            'Pregunta ${_quizIndex + 1} de ${StringsData.quizQuestions.length}',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 16),

          Text(
            question.question,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 20),

          // Options
          ...List.generate(question.options.length, (optIndex) {
            final isChosen = _selectedAnswerIndex == optIndex;
            final isCorrect = optIndex == question.correctIndex;

            Color btnColor = AppColors.surfaceElevated;
            BorderSide border = const BorderSide(color: AppColors.cardBorder);

            if (_answered) {
              if (isCorrect) {
                btnColor = AppColors.success.withOpacity(0.25);
                border = const BorderSide(color: AppColors.success, width: 2);
              } else if (isChosen) {
                btnColor = AppColors.error.withOpacity(0.25);
                border = const BorderSide(color: AppColors.error, width: 2);
              }
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: InkWell(
                onTap: () => _submitAnswer(optIndex),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: btnColor,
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
                          String.fromCharCode(65 + optIndex),
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          question.options[optIndex],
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
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Text(
                question.explanation,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _nextQuestion,
              child: Text(_quizIndex + 1 < StringsData.quizQuestions.length ? 'Siguiente Pregunta' : 'Ver Resultados'),
            ),
          ] else
            const Spacer(),
        ],
      ),
    );
  }
}

