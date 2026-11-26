import 'dart:math';

class NoteInfo {
  final String name; // e.g. "Mi"
  final String englishName; // e.g. "E"
  final int octave; // e.g. 2
  final double frequency; // e.g. 82.41
  final int midiNote; // e.g. 40

  const NoteInfo({
    required this.name,
    required this.englishName,
    required this.octave,
    required this.frequency,
    required this.midiNote,
  });

  String get fullName => '$name$octave';
  String get fullEnglishName => '$englishName$octave';
}

class MusicalConstants {
  // Chromatic notes English
  static const List<String> notesEnglish = [
    'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'
  ];

  // Chromatic notes Spanish
  static const List<String> notesSpanish = [
    'Do', 'Do#', 'Re', 'Re#', 'Mi', 'Fa', 'Fa#', 'Sol', 'Sol#', 'La', 'La#', 'Si'
  ];

  // Standard guitar open string notes (String 1 to 6)
  // String 1: E4 (Mi agudo)
  // String 2: B3 (Si)
  // String 3: G3 (Sol)
  // String 4: D3 (Re)
  // String 5: A2 (La)
  // String 6: E2 (Mi grave)
  static const List<NoteInfo> standardTuning = [
    NoteInfo(name: 'Mi', englishName: 'E', octave: 4, frequency: 329.63, midiNote: 64), // 1ra
    NoteInfo(name: 'Si', englishName: 'B', octave: 3, frequency: 246.94, midiNote: 59), // 2da
    NoteInfo(name: 'Sol', englishName: 'G', octave: 3, frequency: 196.00, midiNote: 55), // 3ra
    NoteInfo(name: 'Re', englishName: 'D', octave: 3, frequency: 146.83, midiNote: 50), // 4ta
    NoteInfo(name: 'La', englishName: 'A', octave: 2, frequency: 110.00, midiNote: 45), // 5ta
    NoteInfo(name: 'Mi', englishName: 'E', octave: 2, frequency: 82.41, midiNote: 40),  // 6ta
  ];

  // MIDI note for 6 open strings: string 1 to 6
  static const List<int> openStringMidi = [64, 59, 55, 50, 45, 40];

  /// Calculates frequency in Hz from MIDI note number (A4 = 69 = 440 Hz)
  static double midiToFrequency(int midiNote) {
    return 440.0 * pow(2.0, (midiNote - 69.0) / 12.0);
  }

  /// Gets note info for any string (1 to 6) and fret (0 to 24)
  static NoteInfo getNoteAtFret(int stringNumber, int fret) {
    if (stringNumber < 1 || stringNumber > 6) {
      throw ArgumentError('stringNumber must be between 1 and 6');
    }
    final openMidi = openStringMidi[stringNumber - 1];
    final noteMidi = openMidi + fret;
    final noteIndex = noteMidi % 12;
    final octave = (noteMidi ~/ 12) - 1;
    final freq = midiToFrequency(noteMidi);

    return NoteInfo(
      name: notesSpanish[noteIndex],
      englishName: notesEnglish[noteIndex],
      octave: octave,
      frequency: freq,
      midiNote: noteMidi,
    );
  }

  /// Calculates the pitch info for any arbitrary frequency in Hz
  /// Returns a map with {note: NoteInfo, cents: double, inTune: bool}
  static Map<String, dynamic> frequencyToPitch(double frequency) {
    if (frequency <= 20.0 || frequency > 2000.0) {
      return {
        'note': standardTuning[0],
        'cents': 0.0,
        'inTune': false,
        'frequency': frequency,
      };
    }

    // MIDI = 69 + 12 * log2(f / 440)
    final exactMidi = 69.0 + 12.0 * (log(frequency / 440.0) / log(2.0));
    final nearestMidi = exactMidi.round();
    final centsDeviation = (exactMidi - nearestMidi) * 100.0;

    final noteIndex = nearestMidi % 12;
    final octave = (nearestMidi ~/ 12) - 1;
    final targetFreq = midiToFrequency(nearestMidi);

    final noteInfo = NoteInfo(
      name: notesSpanish[noteIndex >= 0 ? noteIndex : (noteIndex + 12) % 12],
      englishName: notesEnglish[noteIndex >= 0 ? noteIndex : (noteIndex + 12) % 12],
      octave: octave,
      frequency: targetFreq,
      midiNote: nearestMidi,
    );

    return {
      'note': noteInfo,
      'cents': centsDeviation,
      'inTune': centsDeviation.abs() <= 4.0, // within +/- 4 cents is in-tune
      'frequency': frequency,
    };
  }

  /// Find nearest guitar string (1 to 6) for a given frequency
  static int findNearestStringIndex(double frequency) {
    int bestIndex = 0;
    double minDiff = double.infinity;
    for (int i = 0; i < standardTuning.length; i++) {
      final diff = (frequency - standardTuning[i].frequency).abs();
      if (diff < minDiff) {
        minDiff = diff;
        bestIndex = i;
      }
    }
    return bestIndex;
  }
}

