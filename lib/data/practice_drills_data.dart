import '../models/quiz_question.dart';

class PracticeDrillItem {
  final String id;
  final String title;
  final String subtitle;
  final String iconName;
  final int totalQuestions;
  final int xpReward;

  const PracticeDrillItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.iconName,
    required this.totalQuestions,
    required this.xpReward,
  });
}

class PracticeDrillsData {
  static const List<PracticeDrillItem> drills = [
    PracticeDrillItem(
      id: 'drill_strings',
      title: 'Identificador de Cuerdas',
      subtitle: 'Pon a prueba tu conocimiento de calibres, notas y afinación',
      iconName: 'music_note',
      totalQuestions: 5,
      xpReward: 50,
    ),
    PracticeDrillItem(
      id: 'drill_fretboard_notes',
      title: 'Notas en el Diapasón',
      subtitle: 'Aprende a ubicar cualquier nota en trastes y cuerdas al instante',
      iconName: 'grid_view',
      totalQuestions: 5,
      xpReward: 60,
    ),
    PracticeDrillItem(
      id: 'drill_chord_flashcards',
      title: 'Memorización de Acordes',
      subtitle: 'Identifica el nombre del acorde al ver su diagrama visual',
      iconName: 'view_carousel',
      totalQuestions: 6,
      xpReward: 70,
    ),
    PracticeDrillItem(
      id: 'drill_chord_switch',
      title: 'Reto de Cambio de Acordes',
      subtitle: 'Cronómetro de 60 segundos: cuenta cuántos cambios limpios logras',
      iconName: 'timer',
      totalQuestions: 1,
      xpReward: 80,
    ),
    PracticeDrillItem(
      id: 'drill_ear_training',
      title: 'Entrenamiento Auditivo',
      subtitle: 'Escucha el sonido de la guitarra y adivina el acorde o intervalo',
      iconName: 'hearing',
      totalQuestions: 5,
      xpReward: 75,
    ),
  ];

  static const List<QuizQuestion> fretboardNotesDrill = [
    QuizQuestion(
      question: '¿Qué nota musical se encuentra en la 5ª cuerda, traste 3?',
      options: ['Do (C)', 'Re (D)', 'Mi (E)', 'Sol (G)'],
      correctIndex: 0,
      explanation: 'La 5ª cuerda al aire es La (A). Al avanzar 3 semitonos (traste 3), llegas a Do (C).',
      audioStringNumber: 5,
      audioFret: 3,
    ),
    QuizQuestion(
      question: '¿Qué nota está en la 6ª cuerda, traste 3?',
      options: ['Fa (F)', 'Fa#', 'Sol (G)', 'La (A)'],
      correctIndex: 2,
      explanation: '6ª cuerda al aire es Mi. Traste 1 es Fa, traste 2 es Fa#, traste 3 es Sol (G).',
      audioStringNumber: 6,
      audioFret: 3,
    ),
    QuizQuestion(
      question: '¿Qué nota obtienes en la 1ª cuerda, traste 5?',
      options: ['La (A)', 'Sol (G)', 'Si (B)', 'Do (C)'],
      correctIndex: 0,
      explanation: '1ª cuerda al aire es Mi. Traste 5 es La (A4, 440 Hz).',
      audioStringNumber: 1,
      audioFret: 5,
    ),
    QuizQuestion(
      question: '¿Qué nota hay en la 3ª cuerda, traste 2?',
      options: ['La (A)', 'Sol#', 'Si (B)', 'Do (C)'],
      correctIndex: 0,
      explanation: 'La 3ª cuerda es Sol (G). Dos semitonos arriba (traste 2) es La (A).',
      audioStringNumber: 3,
      audioFret: 2,
    ),
    QuizQuestion(
      question: 'En cualquier cuerda, ¿qué nota suena exactamente en el traste 12?',
      options: [
        'Una nota totalmente aleatoria',
        'La misma nota de la cuerda al aire, una octava más aguda',
        'Siempre es Do central',
        'El doble de volumen',
      ],
      correctIndex: 1,
      explanation: 'El traste 12 divide la longitud de la cuerda exactamente a la mitad, produciendo la octava justa de la cuerda al aire.',
      audioStringNumber: 6,
      audioFret: 12,
    ),
  ];

  static const List<QuizQuestion> chordFlashcardsDrill = [
    QuizQuestion(
      question: 'Digitación: [X, 3, 2, 0, 1, 0] (Dedos en cuerdas 5ª traste 3, 4ª traste 2, 2ª traste 1). ¿Qué acorde es?',
      options: ['Do Mayor (C)', 'La menor (Am)', 'Sol Mayor (G)', 'Fa Mayor (F)'],
      correctIndex: 0,
      explanation: 'Esta es la digitación universal de Do Mayor (C).',
    ),
    QuizQuestion(
      question: 'Digitación: [0, 2, 2, 0, 0, 0] (Dedos en cuerdas 5ª y 4ª del traste 2). ¿Qué acorde es?',
      options: ['Mi Mayor (E)', 'Mi menor (Em)', 'La Mayor (A)', 'Re Mayor (D)'],
      correctIndex: 1,
      explanation: 'Mi menor (Em) solo pisa el traste 2 de las cuerdas 5 y 4.',
    ),
    QuizQuestion(
      question: 'Digitación: [X, X, 0, 2, 3, 2] (Dedos en cuerdas 3ª traste 2, 2ª traste 3, 1ª traste 2). ¿Qué acorde es?',
      options: ['Re Mayor (D)', 'Re menor (Dm)', 'La Mayor (A)', 'Sol (G)'],
      correctIndex: 0,
      explanation: 'Re Mayor (D) forma este clásico triángulo en las 3 primeras cuerdas.',
    ),
    QuizQuestion(
      question: 'Digitación: [1, 3, 3, 2, 1, 1] con cejilla completa en traste 1. ¿Qué acorde es?',
      options: ['Sol Mayor (G)', 'Fa Mayor (F)', 'Si menor (Bm)', 'Do menor (Cm)'],
      correctIndex: 1,
      explanation: 'Fa Mayor (F) es el acorde de cejilla por excelencia en el traste 1.',
    ),
    QuizQuestion(
      question: 'Digitación: [X, 0, 2, 2, 1, 0] (Dedos en cuerdas 4ª traste 2, 3ª traste 2, 2ª traste 1). ¿Qué acorde es?',
      options: ['La menor (Am)', 'Mi Mayor (E)', 'Do Mayor (C)', 'Re menor (Dm)'],
      correctIndex: 0,
      explanation: 'La menor (Am) comparte la forma de Mi Mayor pero una cuerda más abajo.',
    ),
    QuizQuestion(
      question: 'Digitación: [3, 2, 0, 0, 0, 3] (Dedos en 6ª traste 3, 5ª traste 2, 1ª traste 3). ¿Qué acorde es?',
      options: ['Do Mayor (C)', 'Sol Mayor (G)', 'Mi menor (Em)', 'Si Séptimo (B7)'],
      correctIndex: 1,
      explanation: 'Sol Mayor (G) abarca todas las 6 cuerdas con su bajo en Sol (6ª cuerda traste 3).',
    ),
  ];
}

