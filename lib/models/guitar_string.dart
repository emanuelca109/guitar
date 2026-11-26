import '../core/constants/musical_constants.dart';

class GuitarStringModel {
  final int number; // 1 to 6
  final String spanishNote; // Mi, Si, Sol, Re, La, Mi
  final String englishNote; // E, B, G, D, A, E
  final int octave; // 4, 3, 3, 3, 2, 2
  final double frequency; // Hz
  final String gaugeName; // ej. ".010 Aguda Lisa", ".046 Grave Entorchada"
  final String physicalDescription;
  final String tuningPegPosition;
  final String mnemonicHint;

  const GuitarStringModel({
    required this.number,
    required this.spanishNote,
    required this.englishNote,
    required this.octave,
    required this.frequency,
    required this.gaugeName,
    required this.physicalDescription,
    required this.tuningPegPosition,
    required this.mnemonicHint,
  });

  String get pitchName => '$spanishNote ($englishNote$octave)';
  String get technicalName => '$numberª cuerda: $spanishNote$octave';
  NoteInfo get noteInfo => MusicalConstants.standardTuning[number - 1];
}
