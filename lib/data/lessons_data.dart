import 'package:flutter/material.dart';
import '../models/lesson.dart';
import '../models/quiz_question.dart';

class LessonsData {
  static const List<LessonModel> lessons = [
    // ==========================================================
    // NIVEL 1: PRINCIPIANTE
    // ==========================================================
    LessonModel(
      id: 'l1_parts',
      levelNumber: 1,
      levelTitle: 'Principiante',
      title: 'Partes de la guitarra',
      subtitle: 'Conoce la anatomía de tu instrumento de la cabeza a la caja',
      durationMinutes: 5,
      icon: Icons.music_note,
      xpReward: 40,
      sections: [
        LessonSection(
          title: 'Las tres divisiones principales',
          body: 'Cualquier guitarra acústica, clásica o eléctrica se divide en tres bloques fundamentales: la Cabeza (Pala), el Mástil (Brazo) y el Cuerpo (Caja de resonancia).',
          bulletPoints: [
            'Pala o Clavijero: Contiene las 6 clavijas mecánicas que enrollan las cuerdas y permiten ajustar la afinación.',
            'Cejuela (Nut): Pieza pequeña de hueso o grafito con 6 ranuras que soporta las cuerdas al salir del clavijero.',
            'Mástil y Diapasón: La superficie plana o curva de madera donde tus dedos pisan las cuerdas. Está dividido por varillas metálicas llamadas trastes.',
            'Cuerpo y Tapa armónica: En guitarras acústicas amplifica el sonido mecánicamente gracias a la boca (orificio central).',
            'Puente: Sujeta el otro extremo de las cuerdas al cuerpo y transmite la vibración a la madera.',
          ],
          tip: '¡Cuidado! Nunca apoyes la guitarra de cara ni permitas que la pala sufra golpes, ya que la unión de la cejuela es la parte más sensible.',
        ),
      ],
      exerciseDescription: 'Toma tu guitarra e identifica con tu mano cada una de estas 5 partes: Clavijero, Traste 1, Boca acústica, Mástil y Puente.',
      quizQuestions: [
        QuizQuestion(
          question: '¿Qué pieza divide el diapasón en semitonos metálicos?',
          options: ['Los trastes', 'Las clavijas', 'La cejuela', 'La boca'],
          correctIndex: 0,
          explanation: 'Los trastes son las pequeñas barras metálicas incrustadas a lo largo del mástil que dividen cada escala musical.',
        ),
        QuizQuestion(
          question: '¿Cuál es la función principal de las clavijas?',
          options: [
            'Apoyar la mano derecha',
            'Tensar o aflojar las cuerdas para afinar',
            'Amplificar el sonido',
            'Pisar los acordes',
          ],
          correctIndex: 1,
          explanation: 'Las clavijas giran para tensar (subir tono) o destensar (bajar tono) las cuerdas.',
        ),
      ],
    ),
    LessonModel(
      id: 'l1_posture',
      levelNumber: 1,
      levelTitle: 'Principiante',
      title: 'Cómo sostener la guitarra',
      subtitle: 'Postura ergonómica para evitar dolores y ganar velocidad',
      durationMinutes: 6,
      icon: Icons.airline_seat_recline_normal,
      xpReward: 40,
      sections: [
        LessonSection(
          title: 'Postura sentada casual vs. clásica',
          body: 'Una mala postura genera tensión en la espalda baja, cuello y muñecas. Existen dos formas estándar de sostenerla:',
          bulletPoints: [
            'Postura Casual/Moderna: La curva del cuerpo de la guitarra descansa sobre tu pierna derecha (si eres diestro). El mástil apunta ligeramente hacia arriba a 30 grados.',
            'Postura Clásica: La guitarra descansa sobre la pierna izquierda elevada (con reposapiés). El mástil queda a 45 grados, permitiendo máxima libertad en la mano izquierda.',
            'Espalda erguida: Siéntate en el borde de la silla sin encorvarte hacia el instrumento.',
          ],
          tip: 'No inclines la guitarra hacia arriba para mirarte los dedos todo el tiempo; eso tuerce tu muñeca y fatiga los tendones.',
        ),
      ],
      exerciseDescription: 'Siéntate en una silla firme. Apoya la guitarra en tu muslo derecho, relaja los hombros y asegúrate de que tu brazo derecho descanse suavemente sobre el borde superior.',
      quizQuestions: [
        QuizQuestion(
          question: '¿Hacia dónde debe apuntar el mástil de la guitarra al tocar sentado?',
          options: [
            'Completamente horizontal',
            'Ligeramente hacia arriba (entre 30° y 45°)',
            'Hacia el suelo',
            'Pegado al abdomen',
          ],
          correctIndex: 1,
          explanation: 'Inclinar el mástil hacia arriba relaja la muñeca izquierda y permite a los dedos alcanzar todas las cuerdas.',
        ),
      ],
    ),
    LessonModel(
      id: 'l1_hands',
      levelNumber: 1,
      levelTitle: 'Principiante',
      title: 'Colocación de las manos',
      subtitle: 'El pulgar guía, el arco de los dedos y la muñeca relajada',
      durationMinutes: 7,
      icon: Icons.front_hand,
      xpReward: 50,
      sections: [
        LessonSection(
          title: 'Mano izquierda (Diapasón)',
          body: 'La regla de oro es crear un "arco" con los dedos para no mutear cuerdas adyacentes por accidente.',
          bulletPoints: [
            'El pulgar: Debe apoyarse detrás del mástil, en la mitad vertical, apuntando hacia arriba. Nunca debe envolver el mástil a menos que toques con cejilla de pulgar estilo Hendrix.',
            'Yemas de los dedos: Pisa las cuerdas con la punta perpendicular de las yemas, no con la parte plana.',
            'Ubicación en el traste: Coloca el dedo justo detrás de la barrita de metal del traste, no encima de ella ni muy lejos.',
          ],
          tip: 'Mantén un espacio de aire entre la palma de tu mano y la parte baja del mástil (como sosteniendo una pelota de tenis imaginaria).',
        ),
      ],
      exerciseDescription: 'Pisa la 1ª cuerda en el traste 1 con el dedo índice bien arqueado. Toca la cuerda: debe sonar limpia y sin zumbidos.',
      quizQuestions: [
        QuizQuestion(
          question: '¿Con qué parte del dedo se deben pisar las cuerdas en el diapasón?',
          options: [
            'Con la uña larga',
            'Con la yema perpendicular (la punta)',
            'Con la articulación media plana',
            'Con la palma',
          ],
          correctIndex: 1,
          explanation: 'Pisar con la punta de la yema arqueada evita que el dedo toque y apague cuerdas vecinas.',
        ),
      ],
    ),
    LessonModel(
      id: 'l1_strings_names',
      levelNumber: 1,
      levelTitle: 'Principiante',
      title: 'Nombres de las 6 cuerdas',
      subtitle: 'Domina la afinación estándar: E - B - G - D - A - E',
      durationMinutes: 8,
      icon: Icons.music_note,
      xpReward: 50,
      sections: [
        LessonSection(
          title: 'El orden de las cuerdas',
          body: 'Las cuerdas se enumeran de la más aguda (1ª abajo) a la más grave (6ª arriba).',
          bulletPoints: [
            '1ª cuerda (la más fina): Mi agudo (E4)',
            '2ª cuerda: Si (B3)',
            '3ª cuerda: Sol (G3)',
            '4ª cuerda: Re (D3)',
            '5ª cuerda: La (A2)',
            '6ª cuerda (la más gruesa): Mi grave (E2)',
          ],
          tip: 'Frase para recordar en inglés: "Elephants And Donkeys Grow Big Ears" (E A D G B E de la 6ª a la 1ª).',
        ),
      ],
      exerciseDescription: 'Toca una por una las cuerdas desde la 6ª hasta la 1ª diciendo en voz alta: "Mi, La, Re, Sol, Si, Mi".',
      quizQuestions: [
        QuizQuestion(
          question: '¿Qué nota corresponde a la 3ª cuerda al aire?',
          options: ['Mi', 'Sol (G)', 'Si', 'Re'],
          correctIndex: 1,
          explanation: 'La 3ª cuerda al aire es Sol (G3).',
        ),
      ],
    ),
    LessonModel(
      id: 'l1_tuning',
      levelNumber: 1,
      levelTitle: 'Principiante',
      title: 'Cómo afinar tu guitarra',
      subtitle: 'Afinación electrónica y método de oído en el traste 5',
      durationMinutes: 8,
      icon: Icons.tune,
      xpReward: 50,
      sections: [
        LessonSection(
          title: 'Uso del afinador GuitarLab',
          body: 'Un afinador cromático escucha el tono de cada cuerda y te muestra si está grave (bemol/baja) o aguda (sostenida/alta).',
          bulletPoints: [
            'Aguja hacia la izquierda: Tono bajo. Gira la clavija para tensar la cuerda.',
            'Aguja hacia la derecha: Tono alto. Gira la clavija para aflojar.',
            'Aguja al centro en verde: ¡Afinada perfecta!',
            'Consejo profesional: Siempre afina "de abajo hacia arriba" (tensando) para que la clavija mantenga la tensión estable.',
          ],
        ),
      ],
      exerciseDescription: 'Abre el Afinador integrado en GuitarLab y verifica una por una tus 6 cuerdas hasta que todas queden en verde.',
      quizQuestions: [
        QuizQuestion(
          question: 'Si la aguja del afinador está a la izquierda de la nota, la cuerda está...',
          options: ['Muy alta (aguda)', 'Afinada perfecta', 'Baja (grave) y necesita tensarse', 'Rompible'],
          correctIndex: 2,
          explanation: 'A la izquierda indica que la frecuencia está por debajo del tono objetivo; debes girar la clavija para tensar.',
        ),
      ],
    ),
    LessonModel(
      id: 'l1_first_chords',
      levelNumber: 1,
      levelTitle: 'Principiante',
      title: 'Tus primeros acordes: Em y C',
      subtitle: 'Dos acordes universales para tocar cientos de canciones',
      durationMinutes: 10,
      icon: Icons.touch_app,
      xpReward: 60,
      sections: [
        LessonSection(
          title: 'Mi menor (Em) - El acorde más accesible',
          body: 'Mi menor solo necesita dos dedos colocados en el segundo traste.',
          bulletPoints: [
            'Dedo 2 (medio) en la 5ª cuerda, traste 2.',
            'Dedo 3 (anular) en la 4ª cuerda, traste 2.',
            'Toca las 6 cuerdas al mismo tiempo con un rasgueo suave hacia abajo.',
          ],
        ),
        LessonSection(
          title: 'Do Mayor (C) - El rey de los acordes abiertos',
          body: 'Do Mayor tiene una sonoridad brillante y alegre.',
          bulletPoints: [
            'Dedo 1 en la 2ª cuerda, traste 1.',
            'Dedo 2 en la 4ª cuerda, traste 2.',
            'Dedo 3 en la 5ª cuerda, traste 3.',
            'Rasguea desde la 5ª cuerda hacia abajo.',
          ],
          tip: 'Arquea mucho los dedos para que la 1ª y 3ª cuerda al aire resuenen claras.',
        ),
      ],
      exerciseDescription: 'Toca 4 rasgueos en Mi menor (Em), pausa 2 tiempos, coloca Do Mayor (C) y toca 4 rasgueos.',
      quizQuestions: [
        QuizQuestion(
          question: '¿Cuántos dedos necesitas para poner el acorde de Mi menor (Em)?',
          options: ['1 dedo', '2 dedos', '3 dedos', '4 dedos'],
          correctIndex: 1,
          explanation: 'Mi menor solo requiere 2 dedos: en las cuerdas 5ª y 4ª del traste 2.',
        ),
      ],
    ),

    // ==========================================================
    // NIVEL 2: BÁSICO
    // ==========================================================
    LessonModel(
      id: 'l2_major_chords',
      levelNumber: 2,
      levelTitle: 'Básico',
      title: 'Acordes mayores esenciales (D, G, A)',
      subtitle: 'Completa la familia de acordes básicos en primera posición',
      durationMinutes: 10,
      icon: Icons.wb_sunny,
      xpReward: 60,
      sections: [
        LessonSection(
          title: 'Sol Mayor (G), Re Mayor (D) y La Mayor (A)',
          body: 'Junto con Do y Mi, estos tres acordes forman la base del 90% de la música popular, pop, rock y folk.',
          bulletPoints: [
            'Sol Mayor (G): Gran sonoridad completa de 6 cuerdas. Dedos en 6ª cuerda (traste 3), 5ª (traste 2) y 1ª (traste 3).',
            'Re Mayor (D): Triángulo brillante en las tres primeras cuerdas. Solo rasguear desde la 4ª cuerda hacia abajo.',
            'La Mayor (A): Tres dedos alineados en el traste 2 de las cuerdas 4, 3 y 2.',
          ],
        ),
      ],
      exerciseDescription: 'Practica la secuencia G -> D -> Em -> C (la progresión pop más famosa de la historia).',
      quizQuestions: [
        QuizQuestion(
          question: '¿Desde qué cuerda se rasguea preferentemente el acorde de Re Mayor (D)?',
          options: ['Desde la 6ª cuerda', 'Desde la 5ª cuerda', 'Desde la 4ª cuerda al aire', 'Solo la 1ª'],
          correctIndex: 2,
          explanation: 'La 4ª cuerda al aire es la nota Re, la fundamental del acorde.',
        ),
      ],
    ),
    LessonModel(
      id: 'l2_minor_chords',
      levelNumber: 2,
      levelTitle: 'Básico',
      title: 'Acordes menores esenciales (Am, Dm)',
      subtitle: 'La profundidad emotiva y melancólica en la guitarra',
      durationMinutes: 9,
      icon: Icons.nightlight_round,
      xpReward: 60,
      sections: [
        LessonSection(
          title: 'La menor (Am) y Re menor (Dm)',
          body: 'Los acordes menores tienen una 3ª menor que les da su carácter introspectivo.',
          bulletPoints: [
            'La menor (Am): Tiene la misma forma geométrica que Mi Mayor, ¡pero una cuerda más abajo (cuerdas 4, 3 y 2)!',
            'Re menor (Dm): Dedo 1 en 1ª cuerda traste 1, dedo 2 en 3ª cuerda traste 2, dedo 3 en 2ª cuerda traste 3.',
          ],
        ),
      ],
      exerciseDescription: 'Alterna entre La Mayor (A) y La menor (Am) para escuchar la diferencia exacta entre un tono alegre y uno melancólico.',
      quizQuestions: [
        QuizQuestion(
          question: '¿Qué acorde tiene la misma digitación que Mi Mayor pero desplazada una cuerda abajo?',
          options: ['Do Mayor', 'La menor (Am)', 'Sol Mayor', 'Re menor'],
          correctIndex: 1,
          explanation: 'La menor tiene exactamente la misma forma de Mi Mayor trasladada hacia las cuerdas más agudas.',
        ),
      ],
    ),
    LessonModel(
      id: 'l2_chord_transitions',
      levelNumber: 2,
      levelTitle: 'Básico',
      title: 'Cambios fluidos entre acordes',
      subtitle: 'La técnica del "dedo ancla" y la economía de movimientos',
      durationMinutes: 12,
      icon: Icons.sync,
      xpReward: 70,
      sections: [
        LessonSection(
          title: 'Los secretos de la velocidad en los cambios',
          body: 'El mayor obstáculo para los principiantes es la pausa o silencio entre acorde y acorde.',
          bulletPoints: [
            '1. Dedo ancla o pivote: Busca dedos que se queden en el mismo traste y cuerda entre ambos acordes (ej. dedo 1 entre C y Am). ¡No lo levantes!',
            '2. Mover todos los dedos como un bloque: No pongas los dedos uno a uno (dedo 1, luego dedo 2...); piensa en la forma completa en el aire antes de tocar el mástil.',
            '3. Mantener el rasgueo constante con la mano derecha: Aunque la mano izquierda llegue una fracción tarde, nunca detengas el ritmo.',
          ],
        ),
      ],
      exerciseDescription: 'Usa el Reto de Cambio de Acordes en la sección Entrenamiento para contar cuántos cambios limpios haces en 60 segundos.',
      quizQuestions: [
        QuizQuestion(
          question: '¿Qué es un "dedo ancla" en guitarra?',
          options: [
            'Un dedo que se mantiene fijo entre dos acordes para facilitar la transición',
            'El dedo pulgar',
            'Un protector de silicona',
            'El dedo meñique cuando no se usa',
          ],
          correctIndex: 0,
          explanation: 'Un dedo ancla es aquel que comparte posición entre dos acordes consecutivos y no necesita despegarse del diapasón.',
        ),
      ],
    ),
    LessonModel(
      id: 'l2_strumming_patterns',
      levelNumber: 2,
      levelTitle: 'Básico',
      title: 'Rasgueos y patrones rítmicos básicos',
      subtitle: 'Compás de 4/4 y 3/4 con acentos y flechas rítmicas',
      durationMinutes: 11,
      icon: Icons.graphic_eq,
      xpReward: 70,
      sections: [
        LessonSection(
          title: 'El péndulo del antebrazo',
          body: 'Tu mano derecha debe moverse como un péndulo continuo: siempre baja en los tiempos fuertes (1, 2, 3, 4) y sube en las contras (los "y").',
          bulletPoints: [
            'Patrón 1 (Folk/Balada): ↓   ↓ ↑   ↑ ↓ ↑ (Abajo, abajo-arriba, arriba-abajo-arriba).',
            'Patrón 2 (Pop enérgico): ↓ ↓ ↑ ↓ ↑',
            'Patrón 3 (Vals en 3/4): Bajo en tiempo 1, y dos rasgueos hacia abajo en tiempos 2 y 3.',
          ],
          tip: 'Usa el pulgar o la púa (plumilla) con la muñeca suelta; la fuerza viene de la muñeca, no de todo el brazo rígido.',
        ),
      ],
      exerciseDescription: 'Enciende el Metrónomo a 70 BPM en compás 4/4 y practica el patrón ↓ ↓ ↑ ↓ ↑ en el acorde de Mi menor.',
      quizQuestions: [
        QuizQuestion(
          question: 'En un compás estándar de 4/4, ¿hacia dónde suele rasguear la mano en los tiempos fuertes (1, 2, 3, 4)?',
          options: ['Hacia arriba', 'Hacia abajo (golpe descendente)', 'Golpeando el cuerpo', 'En círculos'],
          correctIndex: 1,
          explanation: 'Los tiempos principales se marcan con movimiento natural descendente (hacia abajo).',
        ),
      ],
    ),

    // ==========================================================
    // NIVEL 3: INTERMEDIO
    // ==========================================================
    LessonModel(
      id: 'l3_barre_chords',
      levelNumber: 3,
      levelTitle: 'Intermedio',
      title: 'Acordes con cejilla (Barre chords)',
      subtitle: 'Desbloquea todos los acordes del diapasón con Fa y Si menor',
      durationMinutes: 14,
      icon: Icons.horizontal_rule,
      xpReward: 80,
      sections: [
        LessonSection(
          title: 'El truco biomecánico de la cejilla',
          body: 'El acorde de Fa (F) es famoso por frustrar a principiantes, pero con la postura correcta no requiere fuerza excesiva.',
          bulletPoints: [
            'Gira el dedo índice ligeramente sobre su borde lateral externo (el lado del hueso), no plano sobre la parte blanda.',
            'Acerca el índice lo más posible a la barrita del traste 1.',
            'Usa el peso de tu brazo hacia atrás en vez de apretar únicamente con el músculo del pulgar.',
            'Fórmula movible: La forma de Fa en traste 1 es F, en traste 3 es G, en traste 5 es A...',
          ],
        ),
      ],
      exerciseDescription: 'Coloca solo el dedo índice en cejilla sobre el traste 5 y toca cada cuerda individualmente para verificar que todas suenen limpias sin zumbidos.',
      quizQuestions: [
        QuizQuestion(
          question: '¿Por qué conviene usar el borde lateral del dedo índice para la cejilla?',
          options: [
            'Porque es más duro y recto que la parte carnosa',
            'Porque duele menos',
            'Para que la uña no estorbe',
            'Por tradición',
          ],
          correctIndex: 0,
          explanation: 'El lado del dedo tiene hueso firme y uniforme, permitiendo presionar las 6 cuerdas con mucha menor fatiga muscular.',
        ),
      ],
    ),
    LessonModel(
      id: 'l3_seventh_chords',
      levelNumber: 3,
      levelTitle: 'Intermedio',
      title: 'Acordes séptimos y armonía funcional',
      subtitle: 'Séptimos dominantes, Mayores 7 y Menores 7 en Blues y Jazz',
      durationMinutes: 12,
      icon: Icons.album,
      xpReward: 80,
      sections: [
        LessonSection(
          title: 'Los tres sabores de la 7ª',
          body: 'Añadir la 7ª a una tríada transforma su color tonal.',
          bulletPoints: [
            'Séptima Dominante (ej. C7, G7): Tensión que pide resolver. Imprescindible en Blues y Rock & Roll.',
            'Mayor Séptimo (maj7, ej. Cmaj7, Fmaj7): Sonido soñador, sofisticado y nostálgico, base del Bossa Nova y Pop.',
            'Menor Séptimo (m7, ej. Am7, Dm7): Sonido suave y aterciopelado característico del R&B y Neo-Soul.',
          ],
        ),
      ],
      exerciseDescription: 'Toca la secuencia Blues de 12 compases con E7, A7 y B7.',
      quizQuestions: [
        QuizQuestion(
          question: '¿Qué tipo de acorde de 7ª genera una sonoridad dulce y nostálgica típica de la Bossa Nova?',
          options: ['Acorde 7 dominante', 'Acorde Mayor Séptimo (maj7)', 'Acorde disminuido', 'Power chord'],
          correctIndex: 1,
          explanation: 'Los acordes maj7 tienen ese color flotante y sofisticado tan característico de la Bossa Nova y el Jazz.',
        ),
      ],
    ),
    LessonModel(
      id: 'l3_arpeggios',
      levelNumber: 3,
      levelTitle: 'Intermedio',
      title: 'Técnica de arpegios (P - I - M - A)',
      subtitle: 'Toca nota por nota con la mano derecha para crear texturas',
      durationMinutes: 13,
      icon: Icons.waves,
      xpReward: 80,
      sections: [
        LessonSection(
          title: 'Asignación clásica de dedos',
          body: 'Arpegiar consiste en pulsar las notas de un acorde secuencialmente en lugar de todas juntas.',
          bulletPoints: [
            'P (Pulgar): Se encarga de los bajos en las cuerdas 6ª, 5ª o 4ª.',
            'I (Índice): Toca la 3ª cuerda hacia arriba.',
            'M (Medio): Toca la 2ª cuerda hacia arriba.',
            'A (Anular): Toca la 1ª cuerda hacia arriba.',
            'Patrón canónico: P - I - M - A - M - I (como en "House of the Rising Sun").',
          ],
        ),
      ],
      exerciseDescription: 'Pon el acorde de La menor (Am) y arpegia: Pulgar en 5ª cuerda, luego Índice en 3ª, Medio en 2ª, Anular en 1ª.',
      quizQuestions: [
        QuizQuestion(
          question: 'En la técnica de arpegios tradicional, ¿qué cuerda toca el dedo anular (A)?',
          options: ['La 6ª cuerda', 'La 1ª cuerda', 'La 3ª cuerda', 'El pulgar'],
          correctIndex: 1,
          explanation: 'El dedo anular (A) se asigna normalmente a la 1ª cuerda aguda.',
        ),
      ],
    ),
    LessonModel(
      id: 'l3_pentatonic',
      levelNumber: 3,
      levelTitle: 'Intermedio',
      title: 'La Escala Pentatónica Menor',
      subtitle: 'La herramienta definitiva para solear e improvisar en Rock y Blues',
      durationMinutes: 15,
      icon: Icons.auto_graph,
      xpReward: 90,
      sections: [
        LessonSection(
          title: 'Patrón 1 de la Pentatónica de La menor (Am)',
          body: 'Con solo 5 notas por octava, esta escala no contiene notas disonantes, por lo que es imposible que suene mal sobre una base de rock.',
          bulletPoints: [
            '6ª cuerda: Trastes 5 y 8',
            '5ª cuerda: Trastes 5 y 7',
            '4ª cuerda: Trastes 5 y 7',
            '3ª cuerda: Trastes 5 y 7',
            '2ª cuerda: Trastes 5 y 8',
            '1ª cuerda: Trastes 5 y 8',
          ],
          tip: 'Usa dedo 1 en traste 5, dedo 3 en traste 7 y dedo 4 (meñique) en traste 8.',
        ),
      ],
      exerciseDescription: 'Ve al Diapasón Interactivo de GuitarLab, selecciona la escala y recorre las notas del patrón 1 de arriba hacia abajo.',
      quizQuestions: [
        QuizQuestion(
          question: '¿Cuántas notas diferentes componen una escala pentatónica por octava?',
          options: ['7 notas', '5 notas', '12 notas', '6 notas'],
          correctIndex: 1,
          explanation: '"Penta" significa 5; la escala consta de exactamente 5 notas (Tónica, b3, 4, 5, b7).',
        ),
      ],
    ),

    // ==========================================================
    // NIVEL 4: AVANZADO
    // ==========================================================
    LessonModel(
      id: 'l4_lead_techniques',
      levelNumber: 4,
      levelTitle: 'Avanzado',
      title: 'Técnicas solistas: Hammer-on, Pull-off y Bends',
      subtitle: 'Expresión, legato y articulación para que tu guitarra hable',
      durationMinutes: 15,
      icon: Icons.flash_on,
      xpReward: 100,
      sections: [
        LessonSection(
          title: 'Articulaciones fundamentales',
          body: 'Tocar notas con legato hace que tus solos suenen fluidos y profesionales.',
          bulletPoints: [
            'Hammer-on (Ligado ascendente): Pulsa una nota y golpea con firmeza otro traste más alto con otro dedo sin volver a pulsar con la mano derecha.',
            'Pull-off (Ligado descendente): Tira ligeramente de la cuerda hacia abajo con el dedo que la pisa al soltarla para hacer sonar la nota inferior.',
            'Bend (Estiramiento): Empuja la cuerda hacia arriba con el dedo 3 apoyado por los dedos 1 y 2 para elevar el tono 1/2 o 1 tono entero.',
            'Slide (Deslizado): Desliza el dedo por el traste manteniendo la presión constante.',
          ],
        ),
      ],
      exerciseDescription: 'Toca en la 3ª cuerda traste 7, haz un bend de 1 tono para alcanzar el sonido del traste 9, y luego un pull-off del 7 al 5.',
      quizQuestions: [
        QuizQuestion(
          question: '¿Qué técnica consiste en estirar físicamente la cuerda para subir el tono de una nota?',
          options: ['Slide', 'Bend', 'Palm mute', 'Hammer-on'],
          correctIndex: 1,
          explanation: 'El Bend consiste en empujar la cuerda a través del diapasón para subir gradualmente la afinación de la nota.',
        ),
      ],
    ),
    LessonModel(
      id: 'l4_fingerstyle',
      levelNumber: 4,
      levelTitle: 'Avanzado',
      title: 'Técnica moderna de Fingerstyle',
      subtitle: 'Toca el bajo, los acordes y la melodía todo a la vez',
      durationMinutes: 16,
      icon: Icons.fingerprint,
      xpReward: 100,
      sections: [
        LessonSection(
          title: 'Independencia del pulgar',
          body: 'El fingerstyle acústico moderno convierte a la guitarra en una orquesta completa.',
          bulletPoints: [
            'Bajo alterno constante: El pulgar marca el compás en los tiempos 1, 2, 3 y 4 en las cuerdas graves.',
            'Melodía síncopada: Los dedos índice, medio y anular tocan las notas de la canción en los contratiempos.',
            'Golpe percusivo (Slap / Thumb tap): Golpear las cuerdas graves con el lateral del pulgar para imitar una caja de batería en los tiempos 2 y 4.',
          ],
        ),
      ],
      exerciseDescription: 'Mantén un bajo alternado con el pulgar entre 6ª y 4ª cuerda mientras tocas notas al aire en la 1ª y 2ª con medio y anular.',
      quizQuestions: [
        QuizQuestion(
          question: 'En el estilo fingerstyle, ¿qué función cumple primordialmente el pulgar?',
          options: [
            'Tocar únicamente solos rápidos',
            'Mantener la línea de bajo y el pulso rítmico continuo',
            'Silenciar la guitarra',
            'Sujetar la púa',
          ],
          correctIndex: 1,
          explanation: 'El pulgar actúa como el bajista y el bombo de la banda, manteniendo el compás en las cuerdas graves.',
        ),
      ],
    ),
    LessonModel(
      id: 'l4_harmony_theory',
      levelNumber: 4,
      levelTitle: 'Avanzado',
      title: 'Teoría musical: Armonía y modos',
      subtitle: 'Entiende cómo se forman los acordes y cómo modular tonalidades',
      durationMinutes: 18,
      icon: Icons.psychology,
      xpReward: 120,
      sections: [
        LessonSection(
          title: 'El sistema de intervalos y la armonización de la escala mayor',
          body: 'Toda la música occidental deriva de las relaciones numéricas de intervalos.',
          bulletPoints: [
            'Estructura de la escala mayor: T - T - S - T - T - T - S (Tono y Semitono).',
            'Acordes de una escala mayor: I (Mayor), ii (menor), iii (menor), IV (Mayor), V (Mayor/7), vi (menor), vii° (disminuido).',
            'En Do Mayor: C, Dm, Em, F, G, Am, Bdim. ¡Sabiendo esto puedes componer y transportar canciones a cualquier tono en segundos!',
          ],
        ),
      ],
      exerciseDescription: 'Escribe los acordes de la escala de Sol Mayor: G, Am, Bm, C, D, Em, F#dim.',
      quizQuestions: [
        QuizQuestion(
          question: 'En cualquier escala mayor, ¿qué tipo de acorde es siempre el quinto grado (V)?',
          options: [
            'Acorde menor',
            'Acorde Mayor (o Séptimo dominante)',
            'Acorde disminuido',
            'Acorde suspendido',
          ],
          correctIndex: 1,
          explanation: 'El quinto grado (acorde dominante V) es siempre un acorde Mayor o 7ª dominante con máxima tensión tonal.',
        ),
      ],
    ),
  ];
}

