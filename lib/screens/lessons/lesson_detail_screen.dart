import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/lesson.dart';
import '../../services/storage_service.dart';

class LessonDetailScreen extends StatefulWidget {
  final LessonModel lesson;

  const LessonDetailScreen({super.key, required this.lesson});

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  bool _evaluating = false;
  int _quizIndex = 0;
  int? _selectedOption;
  bool _answered = false;
  int _correctAnswers = 0;
  bool _evaluationCompleted = false;

  void _submitOption(int index) {
    if (_answered) return;
    final q = widget.lesson.quizQuestions[_quizIndex];
    setState(() {
      _selectedOption = index;
      _answered = true;
      if (index == q.correctIndex) {
        _correctAnswers++;
      }
    });
  }

  void _nextEvaluationStep() {
    if (_quizIndex + 1 < widget.lesson.quizQuestions.length) {
      setState(() {
        _quizIndex++;
        _selectedOption = null;
        _answered = false;
      });
    } else {
      setState(() {
        _evaluationCompleted = true;
      });
      // Mark lesson complete in Storage
      StorageService().completeLesson(widget.lesson.id, widget.lesson.xpReward);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lesson.title),
      ),
      body: _evaluating ? _buildEvaluationView() : _buildLessonContentView(),
    );
  }

  Widget _buildLessonContentView() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header info
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryOrange.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primaryOrange.withOpacity(0.4)),
                ),
                child: Icon(widget.lesson.icon, color: AppColors.primaryOrange, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nivel ${widget.lesson.levelNumber}: ${widget.lesson.levelTitle}',
                      style: const TextStyle(
                        color: AppColors.gold,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      widget.lesson.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),
          Text(
            widget.lesson.subtitle,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const Divider(height: 32),

          // Lesson Sections
          ...widget.lesson.sections.map((sec) => _buildSectionWidget(sec)),

          const SizedBox(height: 12),

          // Practice Exercise Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryOrange.withOpacity(0.15),
                  AppColors.surfaceElevated,
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primaryOrange.withOpacity(0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.fitness_center, color: AppColors.primaryOrange, size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Ejercicio Práctico',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  widget.lesson.exerciseDescription,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // Start Quiz button
          ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _evaluating = true;
                _quizIndex = 0;
                _selectedOption = null;
                _answered = false;
                _correctAnswers = 0;
                _evaluationCompleted = false;
              });
            },
            icon: const Icon(Icons.assignment_turned_in),
            label: Text('Iniciar Evaluación (+${widget.lesson.xpReward} XP)'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionWidget(LessonSection section) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section.title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.gold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            section.body,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          if (section.bulletPoints.isNotEmpty) ...[
            const SizedBox(height: 10),
            ...section.bulletPoints.map((bp) => Padding(
                  padding: const EdgeInsets.only(bottom: 6.0, left: 4.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ', style: TextStyle(color: AppColors.primaryOrange, fontSize: 16)),
                      Expanded(
                        child: Text(
                          bp,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textPrimary,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
          if (section.tip != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: const Border(
                  left: BorderSide(color: AppColors.gold, width: 3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb_outline, color: AppColors.gold, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      section.tip!,
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEvaluationView() {
    if (_evaluationCompleted) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.success, width: 3),
                ),
                child: const Icon(Icons.verified, color: AppColors.success, size: 64),
              ),
              const SizedBox(height: 24),
              const Text(
                '¡Lección Completada!',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 10),
              Text(
                'Acertaste $_correctAnswers de ${widget.lesson.quizQuestions.length} preguntas.',
                style: const TextStyle(fontSize: 15, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              Text(
                '+${widget.lesson.xpReward} XP añadidos a tu perfil',
                style: const TextStyle(fontSize: 16, color: AppColors.gold, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.arrow_back),
                label: const Text('Volver a Lecciones'),
              ),
            ],
          ),
        ),
      );
    }

    final q = widget.lesson.quizQuestions[_quizIndex];

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(
            value: (_quizIndex + 1) / widget.lesson.quizQuestions.length,
            backgroundColor: AppColors.surfaceElevated,
            valueColor: const AlwaysStoppedAnimation(AppColors.primaryOrange),
          ),
          const SizedBox(height: 12),
          Text(
            'Pregunta ${_quizIndex + 1} de ${widget.lesson.quizQuestions.length}',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 16),
          Text(
            q.question,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),

          // Options
          ...List.generate(q.options.length, (optIdx) {
            final isChosen = _selectedOption == optIdx;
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
                onTap: () => _submitOption(optIdx),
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
            const SizedBox(height: 12),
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
              onPressed: _nextEvaluationStep,
              child: Text(
                _quizIndex + 1 < widget.lesson.quizQuestions.length ? 'Siguiente Pregunta' : 'Completar Lección',
              ),
            ),
          ] else
            const Spacer(),
        ],
      ),
    );
  }
}

