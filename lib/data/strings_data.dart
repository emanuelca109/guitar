import '../models/guitar_string.dart';
import '../models/quiz_question.dart';

class StringsData {
  static const List<GuitarStringModel> strings = [
    GuitarStringModel(
      number: 1,
      spanishNote: 'Mi agudo',
      englishNote: 'E',
      octave: 4,
      frequency: 329.63,
      gaugeName: 'Calibre fino (~.010" / .012")',
      physicalDescription: 'Es la cuerda más delgada de la guitarra y la que se encuentra más abajo cuando sostienes el instrumento. Es de acero liso (sin entorchado) en guitarras acústicas y de nylon transparente en guitarras clásicas/españolas. Produce el sonido más agudo y brillante.',
      tuningPegPosition: 'Clavija inferior derecha (en palas estándar 3x3) o la primera clavija en línea.',
      mnemonicHint: 'Regla nemotécnica: "Mi Sol Siempre Resuena Limpio y Mágico" o simplemente recuerda que las dos cuerdas exteriores (1ª y 6ª) son Mi.',
    ),
    GuitarStringModel(
      number: 2,
      spanishNote: 'Si',
      englishNote: 'B',
      octave: 3,
      frequency: 246.94,
      gaugeName: 'Calibre medio-fino (~.014" / .016")',
      physicalDescription: 'Segunda cuerda contando de abajo hacia arriba. También es lisa (sin entorchado metálico exterior). Su sonido es dulce y es fundamental para la construcción de acordes abiertos y melodías.',
      tuningPegPosition: 'Clavija central del lado inferior/derecho en clavijeros simétricos 3x3.',
      mnemonicHint: 'Recuerda: la 2ª cuerda es Si ("Si puedo aprender a tocar guitarra").',
    ),
    GuitarStringModel(
      number: 3,
      spanishNote: 'Sol',
      englishNote: 'G',
      octave: 3,
      frequency: 196.00,
      gaugeName: 'Calibre medio (~.018" lisa o ~.024" entorchada)',
      physicalDescription: 'Tercera cuerda contando desde abajo. En guitarras clásicas es la última de nylon liso; en acústicas modernas suele llevar un ligero entorchado de bronce. Es el puente tonal entre las cuerdas agudas y los bajos.',
      tuningPegPosition: 'Clavija más cercana al cuerpo del instrumento en el lado inferior/derecho.',
      mnemonicHint: 'Sol brilla en el centro de tu mano.',
    ),
    GuitarStringModel(
      number: 4,
      spanishNote: 'Re',
      englishNote: 'D',
      octave: 3,
      frequency: 146.83,
      gaugeName: 'Calibre medio-grueso (~.030" / .032")',
      physicalDescription: 'Cuarta cuerda. Es la primera de las cuerdas graves o bordones. Tiene un núcleo interno de acero (o multifilamentos) envuelto con un alambre entorchado en espiral de níquel o bronce fosforado. Da cuerpo y resonancia a los acordes.',
      tuningPegPosition: 'Clavija más cercana al cuerpo en el lado superior/izquierdo del clavijero.',
      mnemonicHint: 'Re: Raíz del acorde de Re Mayor (la 4ª cuerda se toca al aire en este acorde).',
    ),
    GuitarStringModel(
      number: 5,
      spanishNote: 'La',
      englishNote: 'A',
      octave: 2,
      frequency: 110.00,
      gaugeName: 'Calibre grueso (~.042")',
      physicalDescription: 'Quinta cuerda. Cuerda grave pesada y entorchada. Produce un sonido cálido y profundo de 110 Hz (submúltiplo directo de la nota estándar La 440 Hz). Es el bajo principal de acordes como La menor, La Mayor y Do Mayor.',
      tuningPegPosition: 'Clavija central del lado superior/izquierdo del clavijero.',
      mnemonicHint: 'La quinta cuerda es La: el número 5 y la nota La riman en español.',
    ),
    GuitarStringModel(
      number: 6,
      spanishNote: 'Mi grave',
      englishNote: 'E',
      octave: 2,
      frequency: 82.41,
      gaugeName: 'Calibre extra grueso (~.052" / .054")',
      physicalDescription: 'Es la cuerda más gruesa y pesada de la guitarra, ubicada en la parte superior (la más cercana a tu pecho y barbilla al tocar). Es fuertemente entorchada y genera las frecuencias más bajas y retumbantes (82.4 Hz).',
      tuningPegPosition: 'Primera clavija superior izquierda, la más alejada del cuerpo de la guitarra.',
      mnemonicHint: '6ª cuerda = Mi grave. ¡Las dos cuerdas exteriores son Mi (6ª grave y 1ª aguda)!',
    ),
  ];

  static const List<QuizQuestion> quizQuestions = [
    QuizQuestion(
      question: '¿Cuál es la cuerda más gruesa de la guitarra y qué nota produce al aire?',
      options: [
        'La 1ª cuerda - Mi agudo',
        'La 6ª cuerda - Mi grave (E2)',
        'La 5ª cuerda - La (A2)',
        'La 4ª cuerda - Re (D3)',
      ],
      correctIndex: 1,
      explanation: 'La 6ª cuerda es la más gruesa, está ubicada en la parte superior y produce la nota Mi grave (E2 a 82.4 Hz).',
    ),
    QuizQuestion(
      question: '¿Qué nota emite la 2ª cuerda en afinación estándar?',
      options: [
        'Sol (G)',
        'Si (B)',
        'Re (D)',
        'Mi (E)',
      ],
      correctIndex: 1,
      explanation: 'En afinación estándar, la 2ª cuerda afinada al aire es Si (B3, 246.94 Hz).',
    ),
    QuizQuestion(
      question: '¿Cuál es el orden de las notas de la 6ª a la 1ª cuerda (de grave a agudo)?',
      options: [
        'Mi - Si - Sol - Re - La - Mi',
        'Mi - La - Re - Sol - Si - Mi',
        'Do - Re - Mi - Fa - Sol - La',
        'La - Re - Sol - Do - Mi - La',
      ],
      correctIndex: 1,
      explanation: 'El orden de las cuerdas desde la más gruesa (6ª) hasta la más fina (1ª) es: Mi (6ª), La (5ª), Re (4ª), Sol (3ª), Si (2ª) y Mi (1ª).',
    ),
    QuizQuestion(
      question: '¿Por qué las cuerdas 4ª, 5ª y 6ª tienen una textura rugosa o entorchada?',
      options: [
        'Para que no se resbalen los dedos',
        'Por simple decoración estética',
        'Para añadir masa física sin perder flexibilidad y emitir frecuencias graves',
        'Porque son de plástico pintado',
      ],
      correctIndex: 2,
      explanation: 'El entorchado espiral añade masa para vibrar más lento (tonos graves) manteniendo la flexibilidad necesaria para tocar.',
    ),
    QuizQuestion(
      question: '¿Qué dos cuerdas de la guitarra comparten el mismo nombre de nota en afinación estándar?',
      options: [
        'La 1ª y la 2ª cuerda',
        'La 3ª y la 4ª cuerda',
        'La 1ª y la 6ª cuerda (ambas son Mi)',
        'La 5ª y la 6ª cuerda',
      ],
      correctIndex: 2,
      explanation: 'Tanto la 1ª cuerda (aguda, E4) como la 6ª cuerda (grave, E2) son la nota Mi, separadas por dos octavas.',
    ),
  ];
}

