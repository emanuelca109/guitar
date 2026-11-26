import '../models/song.dart';

class SongsData {
  static const List<SongModel> songs = [
    // ==========================================
    // KEVIN KAARL - REPERTORIO ORIGINAL EXACTO
    // ==========================================
    SongModel(
      id: 'song_san_lucas',
      title: 'San Lucas',
      artist: 'Kevin Kaarl',
      difficulty: 'Principiante',
      bpm: 90,
      timeSignature: '4/4',
      requiredChords: ['Em', 'G', 'C', 'D/F#', 'Am'],
      strummingPattern: '↓   ↓ ↑   ↑ ↓ ↑ (Folk acústico nostálgico)',
      strummingBeats: ['↓', ' ', '↓', '↑', ' ', '↑', '↓', '↑'],
      progression: [
        SongChordBeat(chord: 'Em', beats: 4, lyricSnippet: 'Dile ya a tus papás...'),
        SongChordBeat(chord: 'G', beats: 4, lyricSnippet: 'Que no vas a regresar...'),
        SongChordBeat(chord: 'C', beats: 4, lyricSnippet: 'Te vas con un loco que no te parará de amar...'),
        SongChordBeat(chord: 'D/F#', beats: 2, lyricSnippet: '...'),
        SongChordBeat(chord: 'Em', beats: 4, lyricSnippet: 'A vivir salvajes, libres...'),
        SongChordBeat(chord: 'G', beats: 4, lyricSnippet: 'Libres allá en San Lucas...'),
        SongChordBeat(chord: 'C', beats: 4, lyricSnippet: 'Tus ojos brillan más que la luna, sol y mar...'),
        SongChordBeat(chord: 'Em', beats: 4, lyricSnippet: 'Qué bonito tu vestido blanco...'),
        SongChordBeat(chord: 'G', beats: 4, lyricSnippet: 'Que ella baila con el campo...'),
        SongChordBeat(chord: 'Am', beats: 4, lyricSnippet: 'Mira corazón, olvida el miedo que hay en ti...'),
        SongChordBeat(chord: 'C', beats: 4, lyricSnippet: 'Grita y ponte ya a vivir...'),
        SongChordBeat(chord: 'G', beats: 4, lyricSnippet: 'Que todo va a salir mejor...'),
      ],
      description: 'El himno folk más famoso de Kevin Kaarl con letra y acordes originales en Mi menor y Sol Mayor, con bajo móvil en Fa# (D/F#).',
      fullLyricsWithChords: '''[Intro]
[Em]  [G]  [C]  [G]
[Em]  [G]  [C]  [D/F#]

[Verso 1]
[Em] Dile ya a tus [G] papás
Que no vas a [C] regresar [G]
Te vas con un [C] loco que
No te parará de [D/F#] amar [Em]

[Verso 2]
[Em] A vivir salvajes, [G] libres
Libres allá en [C] San Lucas [G]
Tus ojos [C] brillan más
Que la luna, [D/F#] sol y mar [Em]

[Verso 3]
[Em] Quiero desnudar tu [G] alma
Y dedicarle una [C] canción [G]
Darle todo [C] mi cariño
Y entregarle mi [D/F#] amor [Em]

[Coro]
[Em] Qué bonito tu [G] vestido blanco [Am]  [G]
Que ella baila, [Am] que ella baila con el [G] campo [Em]
Mira, [G] mira, corazón
Olvida el miedo que hay en [Am] ti [G]
Es que deja de [Am] sufrir
Todo aquello ya [G] pasó [Em]

[Final]
[Em] Grita y ponte ya a [G] vivir
Que todo va a salir [C] mejor [G]
Si escapas de vivir [C] allá
Llorando siempre en tu [D/F#] habitación [Em]''',
    ),
    SongModel(
      id: 'song_vamonos_a_marte',
      title: 'Vámonos a Marte',
      artist: 'Kevin Kaarl',
      difficulty: 'Principiante',
      bpm: 76,
      timeSignature: '4/4',
      requiredChords: ['F', 'G', 'C', 'E', 'Em'],
      strummingPattern: '↓   ↓ ↑   ↑ ↓ ↑ (Arpegio o rasgueo pausado)',
      strummingBeats: ['↓', ' ', '↓', '↑', ' ', '↑', '↓', '↑'],
      progression: [
        SongChordBeat(chord: 'F', beats: 4, lyricSnippet: 'Desde el cielo todo es más bonito...'),
        SongChordBeat(chord: 'G', beats: 4, lyricSnippet: 'Déjame llevarte a las estrellas otra vez...'),
        SongChordBeat(chord: 'C', beats: 4, lyricSnippet: 'Como la noche de ayer...'),
        SongChordBeat(chord: 'E', beats: 4, lyricSnippet: '...'),
        SongChordBeat(chord: 'F', beats: 4, lyricSnippet: 'Vámonos a Marte donde nadie vaya a buscarte...'),
        SongChordBeat(chord: 'G', beats: 4, lyricSnippet: 'Ni a ti ni a mí...'),
        SongChordBeat(chord: 'C', beats: 4, lyricSnippet: 'Donde todo es más callado...'),
        SongChordBeat(chord: 'Em', beats: 4, lyricSnippet: 'Y solitario pa\' los dos...'),
        SongChordBeat(chord: 'F', beats: 4, lyricSnippet: 'Donde no hay nadie más...'),
        SongChordBeat(chord: 'G', beats: 4, lyricSnippet: 'Que tú y yo...'),
        SongChordBeat(chord: 'C', beats: 4, lyricSnippet: '...'),
      ],
      description: 'La canción acústica más emblemática de Kevin Kaarl con letra oficial y la icónica progresión F - G - C - E.',
      fullLyricsWithChords: '''[Intro]
[F]  [G]  [C]  [E]
[F]  [G]  [C]

[Verso 1]
[F] Desde el cielo [G] todo es más bonito
[C] Déjame llevarte a las [E] estrellas otra vez
[F] Como la [G] noche de ayer [C]  [E]

[Coro]
[F] Vámonos a Marte donde [G] nadie vaya a buscarte
[C] Ni a ti ni a mí [G]  [C]
[Em] Donde todo es más [F] callado
Y solitario [G] pa' los dos [C]
[E] Donde no hay nadie [F] más
Que [G] tú y yo [C]  [E]

[Verso 2]
[F] Dejemos la tierra [G] llena de gente
[C] Que nos quiere [E] aplastar
[F] Vámonos de viaje [G] a las estrellas y a Marte [C]
[E] A olvidar nuestros problemas [F] tan punzantes [G]
[C] Contemplemos las [E] constelaciones
Y todas nuestras [F] visiones [G]  [C]
[E] Que nos quitan el [F] vacío
Que sentimos en la [G] tierra [C]

[Puente]
[C] Toma mi mano [E] y vámonos de aquí [F]  [G]
[C] Ponte tu suéter gris [E] y comencemos a huir [F]  [G]

[Coro Final]
[F] Vámonos a Marte donde [G] nadie vaya a buscarte
[C] Ni a ti ni a mí [G]  [C]
[Em] Donde todo es más [F] callado
Y solitario [G] pa' los dos [C]
[E] Donde no hay nadie [F] más que [G] tú y yo [C]''',
    ),
    SongModel(
      id: 'song_colapso',
      title: 'Colapso',
      artist: 'Kevin Kaarl',
      difficulty: 'Básico',
      bpm: 90,
      timeSignature: '4/4',
      requiredChords: ['Am', 'G', 'C'],
      strummingPattern: '↓   ↓ ↑   ↑ ↓ ↑ (Bajeo folk continuo)',
      strummingBeats: ['↓', ' ', '↓', '↑', ' ', '↑', '↓', '↑'],
      progression: [
        SongChordBeat(chord: 'Am', beats: 4, lyricSnippet: 'Hoy creí que ya volvió...'),
        SongChordBeat(chord: 'G', beats: 4, lyricSnippet: 'Que todo iba ya mejor...'),
        SongChordBeat(chord: 'C', beats: 4, lyricSnippet: 'Pero fue un sueño nada más...'),
        SongChordBeat(chord: 'Am', beats: 4, lyricSnippet: 'Dios, dame fuerza, que ya me voy a rendir...'),
        SongChordBeat(chord: 'G', beats: 4, lyricSnippet: 'Dios, dame fuerza, que siento que yo ya perdí...'),
        SongChordBeat(chord: 'C', beats: 4, lyricSnippet: '...'),
        SongChordBeat(chord: 'Am', beats: 4, lyricSnippet: 'Y no, no, no, no, no sé pa\' dónde voy...'),
        SongChordBeat(chord: 'G', beats: 4, lyricSnippet: 'Sigo varado esperando a que ella diga algo...'),
        SongChordBeat(chord: 'C', beats: 4, lyricSnippet: '...'),
        SongChordBeat(chord: 'Am', beats: 4, lyricSnippet: 'Sólo fue un colapso, al rato volverá a brillar...'),
        SongChordBeat(chord: 'G', beats: 4, lyricSnippet: 'Aunque tal vez ya no para ti...'),
        SongChordBeat(chord: 'C', beats: 4, lyricSnippet: 'Lo importante es que sea feliz...'),
      ],
      description: 'Balada acústica profunda con letra exacta de Kevin Kaarl sobre la clásica rueda armónica Am - G - C.',
      fullLyricsWithChords: '''[Intro]
[Am]  [G]  [C]
[Am]  [G]  [C]

[Verso 1]
[Am] Hoy creí que ya [G] volvió [C]
[Am] Que todo iba ya [G] mejor [C]
[Am] Pero fue un sueño [G] nada más [C]
[Am] Y yo ya pido una [G] señal [C]

[Verso 2]
[Am] Dios, dame fuerza que ya [G] me voy a rendir [C]
[Am] Dios, dame fuerza que siento [G] que yo ya perdí [C]

[Coro]
[Am] Y no, no, [G] no, no [C]
[Am] No sé pa' [G] dónde voy [C]
[Am] Sigo varado esperando [G] a que ella diga algo [C]
[Am] Y no, no, [G] no, no [C]
[Am] Creo que yo ya... [G] voy dudando
[Am] De si algún día [G] ella me amó [C]

[Puente]
[Am] Ya no pienses [G] tanto [C]
[Am] Claro que ella [G] te amó [C]
[Am] Sólo fue un [G] colapso [C]
[Am] Al rato volverá a [G] brillar [C]
[Am] Aunque tal vez ya no [G] para ti [C]
[Am] Lo importante es que [G] sea feliz [C]

[Final]
[Am] ¿Y qué hay de mí? [G] Yo sigo aquí [C]
[Am] Yo también quiero [G] ser feliz [C]
[Am] Mira, mi amor, [G] yo sigo aquí [C]
[Am] Yo sigo estando [G] para ti [C]''',
    ),
    SongModel(
      id: 'song_si_supieras',
      title: 'Si Supieras',
      artist: 'Kevin Kaarl',
      difficulty: 'Principiante',
      bpm: 80,
      timeSignature: '4/4',
      requiredChords: ['C', 'Am', 'F', 'G'],
      strummingPattern: '↓   ↓ ↑   ↑ ↓ ↑ (Rasgueo acústico)',
      strummingBeats: ['↓', ' ', '↓', '↑', ' ', '↑', '↓', '↑'],
      progression: [
        SongChordBeat(chord: 'C', beats: 4, lyricSnippet: 'Si supieras todo lo que pienso cuando despierto...'),
        SongChordBeat(chord: 'Am', beats: 4, lyricSnippet: 'No dudarías jamás, jamás de mi amor...'),
        SongChordBeat(chord: 'F', beats: 4, lyricSnippet: 'Sentir tu respiración junto a la mía...'),
        SongChordBeat(chord: 'C', beats: 4, lyricSnippet: 'Me hizo entender que no eres fría...'),
        SongChordBeat(chord: 'Am', beats: 4, lyricSnippet: 'Si supieran cómo yo te puedo llegar a ver...'),
        SongChordBeat(chord: 'F', beats: 4, lyricSnippet: 'Nunca me dirían que no...'),
        SongChordBeat(chord: 'C', beats: 4, lyricSnippet: 'Pero ya diles adiós, ya no queda más...'),
        SongChordBeat(chord: 'G', beats: 4, lyricSnippet: 'Que tú y yo...'),
      ],
      description: 'Canción íntima del álbum "Hasta el Fin del Mundo" con letra original completa y acordes C - Am - F - G.',
      fullLyricsWithChords: '''[Intro]
[C]  [Am]  [F]  [C]

[Verso 1]
[C] Si supieras todo lo que pienso cuando [Am] despierto
[F] No dudarías jamás, jamás de mi [C] amor
[C] Sentir tu respiración junto a la [Am] mía
[F] Me hizo entender que no eres [C] fría
Que eres mejor, mejor, mejor

[Verso 2]
[C] Despertar es un alivio por ver que tú estás [Am] conmigo
[F] Y que nos queremos los [C] dos
[C] Me sorprende que tú me quieras de verdad, [Am] honestamente
[F] Que no eres de [C] papel

[Puente]
[Am] Yo ya no tengo ninguna [F] duda
[C] Y me entrego a ti, a ti, a [G] ti

[Coro]
[Am] Si supieran cómo yo te [F] puedo llegar a ver
[C] Nunca me dirían que [G] no
[Am] Pero ya diles adiós, [F] ya no queda más
[C] Que tú, que [G] tú y yo [C]

[Verso 3]
[C] Yo no te pienso fallar [Am] jamás
[F] Y siento que tú tampoco lo [G] harás
[C] No puedo dejar de pensar en ti y nada [Am] más
[F] En tus ojos miel, en tu forma de [G] besar
[F] En tu forma de querer [G]

[Coro Final]
[Am] Si supieran cómo yo te [F] puedo llegar a ver
[C] Nunca me dirían que [G] no
[Am] Pero ya diles adiós, [F] ya no queda más
[C] Que tú y [G] yo... [C]''',
    ),
    SongModel(
      id: 'song_toda_esta_ciudad',
      title: 'Toda Esta Ciudad',
      artist: 'Kevin Kaarl',
      difficulty: 'Principiante',
      bpm: 84,
      timeSignature: '4/4',
      requiredChords: ['Bb', 'F', 'Dm', 'C', 'C7'],
      strummingPattern: '↓   ↓ ↑   ↑ ↓ ↑ (Folk nostálgico)',
      strummingBeats: ['↓', ' ', '↓', '↑', ' ', '↑', '↓', '↑'],
      progression: [
        SongChordBeat(chord: 'Bb', beats: 4, lyricSnippet: 'Odias todita esta ciudad...'),
        SongChordBeat(chord: 'F', beats: 4, lyricSnippet: 'La gente te ha obligado a despedir...'),
        SongChordBeat(chord: 'Bb', beats: 4, lyricSnippet: 'Días contados pa\' escapar...'),
        SongChordBeat(chord: 'F', beats: 4, lyricSnippet: 'Si lo haces recuerda, estaré aquí...'),
        SongChordBeat(chord: 'Dm', beats: 4, lyricSnippet: 'Y no es mucho, no soy tan distinto a los demás...'),
        SongChordBeat(chord: 'Bb', beats: 4, lyricSnippet: 'Mi niña, pero si te vas recuerda...'),
        SongChordBeat(chord: 'F', beats: 4, lyricSnippet: 'Que estaré aquí...'),
        SongChordBeat(chord: 'C', beats: 4, lyricSnippet: '...'),
        SongChordBeat(chord: 'Bb', beats: 4, lyricSnippet: 'Te han mentido toda esta ciudad...'),
        SongChordBeat(chord: 'F', beats: 4, lyricSnippet: '¿Qué han hecho? Si eres de admirar...'),
        SongChordBeat(chord: 'Bb', beats: 4, lyricSnippet: 'Y mis brazos son para cuidar, mi amor...'),
        SongChordBeat(chord: 'C', beats: 4, lyricSnippet: 'Estaré aquí...'),
      ],
      description: 'Tema auténtico de Kevin Kaarl con letra original y los tonos reales en Fa Mayor con cejilla Bb y Dm.',
      fullLyricsWithChords: '''[Intro]
[Bb]  [F]  [Bb]  [F]

[Verso 1]
[Bb] Odias todita esta ciudad
[F] La gente te ha obligado a despedir
[Bb] Días contados pa' escapar
[F] Si lo haces recuerda, estaré aquí

[Verso 2]
[Dm] Y no es mucho
[Bb] No soy tan distinto a los demás, mi niña
[F] Pero si te vas recuerda
[C] Que estaré [C7] aquí

[Coro]
[Bb] Te han mentido toda esta ciudad
[F] ¿Qué han hecho? Si eres de admirar
[Bb] Y mis brazos son para cuidar, [F] mi amor
[C] Estaré [C7] aquí

[Verso 3]
[Bb] Siente mi alma, siempre fue pa' ti
[F] Te amo más de lo que tú crees
[Bb] Cuando arda toda esta ciudad
[F] Ya fue...
[C] Y estaré aquí [Bb]''',
    ),
    SongModel(
      id: 'song_abrazado_a_ti',
      title: 'Abrazado a Ti',
      artist: 'Kevin Kaarl',
      difficulty: 'Básico',
      bpm: 78,
      timeSignature: '4/4',
      requiredChords: ['G', 'Em', 'C', 'D'],
      strummingPattern: '↓   ↓ ↑   ↑ ↓ ↑ (Balada dulce)',
      strummingBeats: ['↓', ' ', '↓', '↑', ' ', '↑', '↓', '↑'],
      progression: [
        SongChordBeat(chord: 'G', beats: 4, lyricSnippet: 'Tus ojos llenos de rencor...'),
        SongChordBeat(chord: 'Em', beats: 4, lyricSnippet: 'Labios que mienten más y más...'),
        SongChordBeat(chord: 'C', beats: 4, lyricSnippet: 'Besos terminan en adiós, sí, sí...'),
        SongChordBeat(chord: 'G', beats: 4, lyricSnippet: 'Me tengo que largar...'),
        SongChordBeat(chord: 'Em', beats: 4, lyricSnippet: 'Quisiera volver atrás...'),
        SongChordBeat(chord: 'C', beats: 4, lyricSnippet: 'Y otra vez bailar abrazado a ti...'),
        SongChordBeat(chord: 'G', beats: 4, lyricSnippet: 'Abrazado a ti...'),
        SongChordBeat(chord: 'D', beats: 4, lyricSnippet: '...'),
        SongChordBeat(chord: 'Em', beats: 4, lyricSnippet: 'Huir de esta ciudad...'),
        SongChordBeat(chord: 'C', beats: 4, lyricSnippet: 'Y llorar de amor abrazado a ti...'),
        SongChordBeat(chord: 'G', beats: 4, lyricSnippet: 'Abrazado a ti...'),
        SongChordBeat(chord: 'D', beats: 4, lyricSnippet: '...'),
      ],
      description: 'Balada acústica con la letra original completa y la cadencia clásica G - Em - C - D.',
      fullLyricsWithChords: '''[Intro]
[G]  [Em]  [C]  [G]

[Verso 1]
[G] Tus ojos llenos de rencor [Em]
[C] Labios que mienten más y [G] más
[G] Besos terminan en adiós, [Em] sí, sí
[C] Me tengo que [G] largar
[G] No, no, no voy a [Em] regresar
[C] No voy a regresar [G]

[Coro]
[Em] Quisiera volver [C] atrás
[G] Y otra vez bailar abrazado a [D] ti
[Em] Abrazado a [C] ti [G]
[Em] Huir de esta [C] ciudad
[G] Y llorar de amor abrazado a [D] ti
[Em] Abrazado a [C] ti [G]

[Verso 2]
[G] Pero me voy [Em]
[C] No quiero llorarte [G] más
[G] Ni averiguar si esta vez sí me vas a [Em] querer
[C] No quiero llorarte [G] más

[Coro Final]
[Em] Quisiera volver [C] atrás
[G] Y otra vez bailar abrazado a [D] ti
[Em] Abrazado a [C] ti [G]
[Em] Abrazado a [C] ti [G]''',
    ),

    // ==========================================
    // CANCIONES CLÁSICAS Y UNIVERSALES
    // ==========================================
    SongModel(
      id: 'song_house_rising_sun',
      title: 'The House of the Rising Sun',
      artist: 'Tradicional Folk / Dominio Público',
      difficulty: 'Principiante / Intermedio',
      bpm: 78,
      timeSignature: '6/8',
      requiredChords: ['Am', 'C', 'D', 'F', 'E'],
      strummingPattern: 'P - I - M - A - M - I (Arpegio fluido)',
      strummingBeats: ['↓', '↑', '↑', '↑', '↑', '↑'],
      progression: [
        SongChordBeat(chord: 'Am', beats: 6, lyricSnippet: 'There is a house in New Orleans...'),
        SongChordBeat(chord: 'C', beats: 6, lyricSnippet: 'They call the Rising Sun...'),
        SongChordBeat(chord: 'D', beats: 6, lyricSnippet: 'And it\'s been the ruin of many a poor boy...'),
        SongChordBeat(chord: 'F', beats: 6, lyricSnippet: 'And God, I know I\'m one...'),
        SongChordBeat(chord: 'Am', beats: 6, lyricSnippet: 'My mother was a tailor...'),
        SongChordBeat(chord: 'E', beats: 6, lyricSnippet: 'She sewed my new blue jeans...'),
        SongChordBeat(chord: 'Am', beats: 6, lyricSnippet: 'My father was a gamblin\' man...'),
        SongChordBeat(chord: 'E', beats: 6, lyricSnippet: 'Down in New Orleans...'),
      ],
      description: 'El arpegio más emblemático de la guitarra acústica. Perfecto para coordinar el pulgar con los tres dedos agudos en compás de 6/8.',
      fullLyricsWithChords: '''[Intro]
[Am]  [C]  [D]  [F]
[Am]  [E]  [Am]  [E]

[Verso 1]
There [Am]is a [C]house in [D]New Orleans [F]
They [Am]call the [C]Rising [E]Sun
And it's [Am]been the [C]ruin of [D]many a poor boy [F]
And [Am]God, I [E]know I'm [Am]one [E]

[Verso 2]
My [Am]mother [C]was a [D]tailor [F]
She [Am]sewed my [C]new blue [E]jeans
My [Am]father [C]was a [D]gamblin' man [F]
[Am]Down in [E]New Orleans [Am]  [E]''',
    ),
    SongModel(
      id: 'song_stand_by_me',
      title: 'Stand By Me (Arreglo Didáctico)',
      artist: 'Clásico Soul / R&B Tradicional',
      difficulty: 'Principiante',
      bpm: 110,
      timeSignature: '4/4',
      requiredChords: ['G', 'Em', 'C', 'D'],
      strummingPattern: '↓   ↓ ↑   ↑ ↓ ↑ (Rasgueo pop)',
      strummingBeats: ['↓', ' ', '↓', '↑', ' ', '↑', '↓', '↑'],
      progression: [
        SongChordBeat(chord: 'G', beats: 4, lyricSnippet: 'When the night has come...'),
        SongChordBeat(chord: 'G', beats: 4, lyricSnippet: 'And the land is dark...'),
        SongChordBeat(chord: 'Em', beats: 4, lyricSnippet: 'And the moon is the only light we\'ll see...'),
        SongChordBeat(chord: 'Em', beats: 4, lyricSnippet: 'No I won\'t be afraid...'),
        SongChordBeat(chord: 'C', beats: 4, lyricSnippet: 'Oh I won\'t be afraid...'),
        SongChordBeat(chord: 'D', beats: 4, lyricSnippet: 'Just as long as you stand, stand by me...'),
        SongChordBeat(chord: 'G', beats: 4, lyricSnippet: 'So darling, darling stand by me...'),
        SongChordBeat(chord: 'G', beats: 4, lyricSnippet: 'Oh stand by me...'),
      ],
      description: 'La famosa progresión I - vi - IV - V (G - Em - C - D). Ideal para ganar confianza con cambios de acordes de 4 tiempos.',
      fullLyricsWithChords: '''[Verso 1]
When the [G]night has come
And the [Em]land is dark
And the [C]moon is the [D]only light we'll [G]see

[Verso 2]
No, I [G]won't be afraid
Oh, I [Em]won't be afraid
Just as [C]long as you [D]stand, stand by [G]me

[Coro]
So darling, darling, [G]stand by me
Oh, [Em]stand by me
Oh, [C]stand, [D]stand by me, [G]stand by me''',
    ),
    SongModel(
      id: 'song_knockin',
      title: 'Knockin\' on Heaven\'s Door (Estudio Didáctico)',
      artist: 'Arreglo Acústico Universal',
      difficulty: 'Principiante',
      bpm: 68,
      timeSignature: '4/4',
      requiredChords: ['G', 'D', 'Am7', 'C'],
      strummingPattern: '↓   ↓ ↑   ↓   ↓ ↑ (Balada lenta)',
      strummingBeats: ['↓', ' ', '↓', '↑', '↓', ' ', '↓', '↑'],
      progression: [
        SongChordBeat(chord: 'G', beats: 2, lyricSnippet: 'Mama, take this badge off of me...'),
        SongChordBeat(chord: 'D', beats: 2, lyricSnippet: '...'),
        SongChordBeat(chord: 'Am7', beats: 4, lyricSnippet: 'I can\'t use it anymore...'),
        SongChordBeat(chord: 'G', beats: 2, lyricSnippet: 'It\'s gettin\' dark, too dark to see...'),
        SongChordBeat(chord: 'D', beats: 2, lyricSnippet: '...'),
        SongChordBeat(chord: 'C', beats: 4, lyricSnippet: 'Feels like I\'m knockin\' on heaven\'s door...'),
        SongChordBeat(chord: 'G', beats: 2, lyricSnippet: 'Knock, knock, knockin\' on heaven\'s door...'),
        SongChordBeat(chord: 'D', beats: 2, lyricSnippet: '...'),
        SongChordBeat(chord: 'Am7', beats: 4, lyricSnippet: '...'),
      ],
      description: 'La mejor canción para aprender a alternar entre compases compartidos (2 tiempos para G y D, 4 tiempos para Am7 y C).',
      fullLyricsWithChords: '''[Verso 1]
[G] Mama, take this [D]badge off of me [Am7]
[G] I can't use it [D]anymore [C]
[G] It's gettin' dark, too [D]dark to see [Am7]
[G] I feel I'm knockin' on [D]heaven's door [C]

[Coro]
[G] Knock, knock, knockin' on [D]heaven's door [Am7]
[G] Knock, knock, knockin' on [D]heaven's door [C]
[G] Knock, knock, knockin' on [D]heaven's door [Am7]
[G] Knock, knock, knockin' on [D]heaven's door [C]''',
    ),
    SongModel(
      id: 'song_la_bamba',
      title: 'La Bamba',
      artist: 'Son Jarocho / Tradicional Mexicano',
      difficulty: 'Intermedio',
      bpm: 135,
      timeSignature: '4/4',
      requiredChords: ['C', 'F', 'G'],
      strummingPattern: '↓   ↓ ↑ ↓ ↑ (Rítmico latino)',
      strummingBeats: ['↓', ' ', '↓', '↑', '↓', '↑', ' ', ' '],
      progression: [
        SongChordBeat(chord: 'C', beats: 2, lyricSnippet: 'Para bailar la bamba...'),
        SongChordBeat(chord: 'F', beats: 2, lyricSnippet: 'Se necesita una poca de gracia...'),
        SongChordBeat(chord: 'G', beats: 4, lyricSnippet: 'Una poca de gracia pa\' mi pa\' ti y arriba...'),
        SongChordBeat(chord: 'C', beats: 2, lyricSnippet: 'Y arriba y arriba...'),
        SongChordBeat(chord: 'F', beats: 2, lyricSnippet: 'Por ti seré, por ti seré...'),
        SongChordBeat(chord: 'G', beats: 4, lyricSnippet: 'Yo no soy marinero, soy capitán...'),
      ],
      description: 'La clásica rueda armónica I - IV - V en Do Mayor (C - F - G). Excelente para fortalecer la cejilla de Fa con energía.',
      fullLyricsWithChords: '''[Coro]
Para bailar la [C]bamba [F]  [G]
Para bailar la [C]bamba se necesita
Una [F]poca de [G]gracia
Una [C]poca de gracia pa' [F]mí, pa' [G]ti, ay arriba y arriba
[C] Ay arriba y arriba, por [F]ti seré [G]
Por ti seré, [C]por ti seré [F]  [G]

[Verso]
Yo no soy mari[C]nero [F]  [G]
Yo no soy marinero, soy [C]capitán
Soy [F]capitán, soy [G]capitán
Bamba, [C]bamba... [F]  [G]''',
    ),
    SongModel(
      id: 'song_romance',
      title: 'Romance Anónimo (Estudio Clásico)',
      artist: 'Tradicional Español de Concierto',
      difficulty: 'Intermedio',
      bpm: 84,
      timeSignature: '3/4',
      requiredChords: ['Em', 'Am', 'B7'],
      strummingPattern: 'P - A - M - I - M - A (Arpegio en trémolo)',
      strummingBeats: ['↓', '↑', '↑', '↓', '↑', '↑'],
      progression: [
        SongChordBeat(chord: 'Em', beats: 3, lyricSnippet: 'Tema 1: Melodía en Mi menor...'),
        SongChordBeat(chord: 'Em', beats: 3, lyricSnippet: 'Arpegio continuo...'),
        SongChordBeat(chord: 'Am', beats: 3, lyricSnippet: 'Modulación al IV grado...'),
        SongChordBeat(chord: 'Am', beats: 3, lyricSnippet: 'Bajo en 5ª cuerda...'),
        SongChordBeat(chord: 'B7', beats: 3, lyricSnippet: 'Tensión dominante V7...'),
        SongChordBeat(chord: 'B7', beats: 3, lyricSnippet: 'Resolución cadencial...'),
        SongChordBeat(chord: 'Em', beats: 3, lyricSnippet: 'Final en tónica Mi menor...'),
      ],
      description: 'La pieza clásica más hermosa y estudiada del repertorio de guitarra española.',
      fullLyricsWithChords: '''[Parte A - Modo Menor]
[Em] Melodía principal traste 7, 7, 7, 7, 5, 3...
[Em] Arpegio continuo en cuerdas 1, 2, 3
[Am] Modulación con bajo en 5ª cuerda...
[B7] Tensión dominante en Si Séptimo...
[Em] Resolución serena en Mi menor.''',
    ),
  ];
}
