enum ChordQuality {
  mayor,
  menor,
  septimo,
  mayorSeptimo,
  menorSeptimo,
  suspendido,
  disminuido,
  aumentado,
  add9,
}

enum ChordDifficulty {
  principiante,
  basico,
  intermedio,
  avanzado,
}

class StringFretInfo {
  final int stringNumber; // 6 to 1
  final int fret; // -1 for muted, 0 for open, 1+ for fretted
  final int finger; // 0 for none, 1: Índice, 2: Medio, 3: Anular, 4: Meñique
  final String description; // e.g. "Cuerda 4, Traste 2 (Dedo 2 - Medio)"
  final bool isMuted;
  final bool isOpen;

  const StringFretInfo({
    required this.stringNumber,
    required this.fret,
    required this.finger,
    required this.description,
    required this.isMuted,
    required this.isOpen,
  });
}

class ChordModel {
  final String id;
  final String name; // e.g. "Do Mayor"
  final String symbol; // e.g. "C"
  final String root; // e.g. "C", "D", "E", "F", "G", "A", "B"
  final ChordQuality quality;
  final String qualityLabel; // e.g. "Mayor"
  /// Frets from String 6 (E grave) to String 1 (E agudo).
  /// -1 = Muted (X), 0 = Open (O), 1..15 = Fret number
  final List<int> frets;
  /// Finger from String 6 to String 1: 0 = none, 1 = Índice, 2 = Medio, 3 = Anular, 4 = Meñique
  final List<int> fingers;
  final int baseFret; // Display fret offset (default 1)
  final int? barreFret; // Traste de cejilla si aplica
  final int? barreFromString; // e.g. 6 (E grave)
  final int? barreToString; // e.g. 1 (E agudo)
  final ChordDifficulty difficulty;
  final String difficultyLabel;
  final String fingerPlacement;
  final String formula;
  final List<String> notesInChord;

  const ChordModel({
    required this.id,
    required this.name,
    required this.symbol,
    required this.root,
    required this.quality,
    required this.qualityLabel,
    required this.frets,
    required this.fingers,
    this.baseFret = 1,
    this.barreFret,
    this.barreFromString,
    this.barreToString,
    required this.difficulty,
    required this.difficultyLabel,
    required this.fingerPlacement,
    required this.formula,
    required this.notesInChord,
  });

  bool get hasBarre => barreFret != null;

  /// Retorna la lista desglosada paso a paso: "Cuerda 4, Traste 2", etc.
  List<StringFretInfo> get stringByStringDetails {
    final List<StringFretInfo> list = [];
    for (int i = 0; i < 6; i++) {
      final stringNum = 6 - i;
      final fret = frets[i];
      final finger = fingers[i];
      final isMuted = fret == -1;
      final isOpen = fret == 0;

      String desc;
      if (isMuted) {
        desc = 'Cuerda $stringNum: No se toca (X)';
      } else if (isOpen) {
        desc = 'Cuerda $stringNum: Al aire (Traste 0)';
      } else {
        String fingerName = '';
        switch (finger) {
          case 1: fingerName = ' (Dedo 1 - Índice)'; break;
          case 2: fingerName = ' (Dedo 2 - Medio)'; break;
          case 3: fingerName = ' (Dedo 3 - Anular)'; break;
          case 4: fingerName = ' (Dedo 4 - Meñique)'; break;
        }
        desc = 'Cuerda $stringNum: Traste $fret$fingerName';
      }

      list.add(StringFretInfo(
        stringNumber: stringNum,
        fret: fret,
        finger: finger,
        description: desc,
        isMuted: isMuted,
        isOpen: isOpen,
      ));
    }
    return list;
  }
}
