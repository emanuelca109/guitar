import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/constants/musical_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../services/storage_service.dart';
import '../../widgets/fretboard_interactive_widget.dart';

class FretboardScreen extends StatefulWidget {
  const FretboardScreen({super.key});

  @override
  State<FretboardScreen> createState() => _FretboardScreenState();
}

class _FretboardScreenState extends State<FretboardScreen> {
  String? _selectedNoteFilter;
  bool _showAllNotes = false;
  bool _trainerMode = false;

  // Trainer game state
  String _targetNote = 'C';
  int _trainerScore = 0;
  int _trainerAttempts = 0;
  String? _trainerFeedback;
  bool? _trainerLastSuccess;

  final List<String> _notesList = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'];

  void _startTrainer() {
    setState(() {
      _trainerMode = true;
      _trainerScore = 0;
      _trainerAttempts = 0;
      _trainerFeedback = null;
      _trainerLastSuccess = null;
      _pickNewTrainerTarget();
    });
  }

  void _pickNewTrainerTarget() {
    final random = Random();
    final newTarget = _notesList[random.nextInt(_notesList.length)];
    setState(() {
      _targetNote = newTarget;
      _trainerFeedback = 'Toca cualquier traste en el diapasón que sea la nota: $_targetNote';
      _trainerLastSuccess = null;
    });
  }

  void _onNoteTapped(int stringNum, int fret, NoteInfo note) {
    if (_trainerMode) {
      final isCorrect = (note.englishName == _targetNote);
      setState(() {
        _trainerAttempts++;
        _trainerLastSuccess = isCorrect;
        if (isCorrect) {
          _trainerScore++;
          _trainerFeedback = '¡EXCELENTE! ${note.name} (${note.englishName}) es correcto. +15 XP';
          StorageService().addXp(15);
          Future.delayed(const Duration(milliseconds: 1200), () {
            if (mounted && _trainerMode) {
              _pickNewTrainerTarget();
            }
          });
        } else {
          _trainerFeedback = 'Tocaste ${note.englishName}, pero buscamos $_targetNote. ¡Prueba en otra cuerda!';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Guitarra y Diapasón Virtual'),
        actions: [
          IconButton(
            icon: Icon(
              _trainerMode ? Icons.school : Icons.fitness_center,
              color: _trainerMode ? AppColors.gold : AppColors.primaryOrange,
            ),
            tooltip: _trainerMode ? 'Salir del Entrenamiento' : 'Modo Reto Diapasón',
            onPressed: () {
              setState(() {
                _trainerMode = !_trainerMode;
                if (_trainerMode) _startTrainer();
              });
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Mode Banner
            if (_trainerMode)
              Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.gold),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.psychology, color: AppColors.gold),
                            const SizedBox(width: 8),
                            Text(
                              'Encuentra la nota: $_targetNote',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Puntos: $_trainerScore / $_trainerAttempts',
                          style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    if (_trainerFeedback != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _trainerFeedback!,
                        style: TextStyle(
                          color: _trainerLastSuccess == true
                              ? AppColors.success
                              : (_trainerLastSuccess == false ? AppColors.error : AppColors.textSecondary),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              )
            else ...[
              // Controls bar
              Row(
                children: [
                  Expanded(
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Mostrar todas las notas',
                        style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      ),
                      value: _showAllNotes,
                      activeColor: AppColors.primaryOrange,
                      onChanged: (val) {
                        setState(() {
                          _showAllNotes = val;
                        });
                      },
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _startTrainer,
                    icon: const Icon(Icons.play_arrow, size: 18),
                    label: const Text('Entrenar', style: TextStyle(fontSize: 13)),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Filter by Note Chips
              const Text(
                'Resaltar nota en todo el diapasón:',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _notesList.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(width: 6),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      final isSelected = _selectedNoteFilter == null;
                      return ChoiceChip(
                        label: const Text('Ninguno'),
                        selected: isSelected,
                        selectedColor: AppColors.primaryOrange,
                        backgroundColor: AppColors.surfaceElevated,
                        labelStyle: TextStyle(
                          fontSize: 11,
                          color: isSelected ? Colors.white : AppColors.textSecondary,
                        ),
                        onSelected: (_) {
                          setState(() {
                            _selectedNoteFilter = null;
                          });
                        },
                      );
                    }
                    final note = _notesList[index - 1];
                    final isSelected = _selectedNoteFilter == note;
                    return ChoiceChip(
                      label: Text(note),
                      selected: isSelected,
                      selectedColor: AppColors.gold,
                      backgroundColor: AppColors.surfaceElevated,
                      labelStyle: TextStyle(
                        fontSize: 11,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? Colors.black : AppColors.textSecondary,
                      ),
                      onSelected: (selected) {
                        setState(() {
                          _selectedNoteFilter = selected ? note : null;
                        });
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],

            // The Fretboard Widget
            FretboardInteractiveWidget(
              totalFrets: 13,
              highlightNote: _selectedNoteFilter,
              showAllNoteNames: _showAllNotes,
              onNoteTapped: _onNoteTapped,
            ),

            const SizedBox(height: 24),

            // Explanatory Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.info_outline, color: AppColors.primaryOrange, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Guía del Diapasón de la Guitarra',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildGuideItem(
                      'Semitonos por traste',
                      'Cada traste que avanzas hacia el cuerpo sube exactamente 1 semitono (medio tono).',
                    ),
                    const SizedBox(height: 8),
                    _buildGuideItem(
                      'Puntos guía (Inlays)',
                      'Los puntos en los trastes 3, 5, 7 y 9 te ayudan a orientarte sin contar trastes uno a uno.',
                    ),
                    const SizedBox(height: 8),
                    _buildGuideItem(
                      'Traste 12 (Doble punto)',
                      'En el traste 12 las notas son exactamente iguales que al aire, pero una octava completa más aguda (doble frecuencia).',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuideItem(String title, String desc) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.check_circle_outline, color: AppColors.gold, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.3),
              children: [
                TextSpan(
                  text: '$title: ',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                TextSpan(text: desc),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

