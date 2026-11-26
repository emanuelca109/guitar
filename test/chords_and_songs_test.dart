import 'package:flutter_test/flutter_test.dart';
import 'package:guitar/data/chords_data.dart';
import 'package:guitar/data/songs_data.dart';
import 'package:guitar/models/song.dart';
import 'package:guitar/services/song_analyzer_service.dart';

void main() {
  group('ChordsData.findChord Tests', () {
    test('Resolves brackets, Spanish names and symbols accurately', () {
      expect(ChordsData.findChord('[C]').symbol, 'C');
      expect(ChordsData.findChord('Do').symbol, 'C');
      expect(ChordsData.findChord('Do Mayor').symbol, 'C');
      expect(ChordsData.findChord('Cm').symbol, 'Cm');
      expect(ChordsData.findChord('Do menor').symbol, 'Cm');

      // Si chords
      expect(ChordsData.findChord('B').symbol, 'B');
      expect(ChordsData.findChord('Si').symbol, 'B');
      expect(ChordsData.findChord('Si Mayor').symbol, 'B');
      expect(ChordsData.findChord('Bm').symbol, 'Bm');
      expect(ChordsData.findChord('Si menor').symbol, 'Bm');
      expect(ChordsData.findChord('B7').symbol, 'B7');
      expect(ChordsData.findChord('Si7').symbol, 'B7');
      expect(ChordsData.findChord('Bm7').symbol, 'Bm7');
      expect(ChordsData.findChord('Bmaj7').symbol, 'Bmaj7');
      expect(ChordsData.findChord('Bsus4').symbol, 'Bsus4');

      // Altered notes & slash chords
      expect(ChordsData.findChord('F#m').symbol, 'F#m');
      expect(ChordsData.findChord('C#m').symbol, 'C#m');
      expect(ChordsData.findChord('G/B').symbol, 'G');
      expect(ChordsData.findChord('Bb').symbol, 'Bb');
      expect(ChordsData.findChord('Eb').symbol, 'Eb');
    });

    test('ChordsData has full family of chords for C and B', () {
      final cChords = ChordsData.chords.where((c) => c.root == 'C').toList();
      expect(cChords.length >= 8, isTrue);

      final bChords = ChordsData.chords.where((c) => c.root == 'B').toList();
      expect(bChords.length >= 7, isTrue);

      // Verify stringByStringDetails returns 6 strings
      for (final c in bChords) {
        expect(c.stringByStringDetails.length, 6);
      }
    });
  });

  group('SongsData and Kevin Kaarl Songs', () {
    test('Contains Kevin Kaarl songs with lyrics and chords', () {
      final kevinSongs = SongsData.songs.where((s) => s.artist.contains('Kevin Kaarl')).toList();
      expect(kevinSongs.length >= 6, isTrue);

      for (final song in kevinSongs) {
        expect(song.progression.isNotEmpty, isTrue);
        expect(song.fullLyricsWithChords.isNotEmpty, isTrue);
        expect(song.bpm > 0, isTrue);
        expect(song.strummingPattern.isNotEmpty, isTrue);
        // Verify all required chords exist in ChordsData
        for (final chordSym in song.requiredChords) {
          final resolved = ChordsData.findChord(chordSym);
          expect(resolved.symbol.isNotEmpty, isTrue);
        }
      }
    });

    test('Song serialization roundtrip preserves all fields', () {
      final sample = SongsData.songs.first;
      final json = sample.toJson();
      final restored = SongModel.fromJson(json);

      expect(restored.id, sample.id);
      expect(restored.title, sample.title);
      expect(restored.bpm, sample.bpm);
      expect(restored.progression.length, sample.progression.length);
    });
  });

  group('SongAnalyzerService and Custom Songs', () {
    test('SongAnalysisResult.toSongModel creates valid SongModel', () {
      final analysis = SongAnalysisResult(
        title: 'Mi Cancion Acustica',
        artist: 'Artista Indie',
        bpm: 88,
        timeSignature: '4/4',
        detectedChords: ['C', 'G', 'Am', 'F'],
        strummingPattern: '↓   ↓ ↑   ↓   ↓ ↑ (Balada pop rítmica)',
        strummingBeats: ['↓', ' ', '↓', '↑', '↓', ' ', '↓', '↑'],
        progression: [
          const SongChordBeat(chord: 'C', beats: 4, lyricSnippet: 'Verso 1'),
          const SongChordBeat(chord: 'G', beats: 4, lyricSnippet: 'Verso 1'),
          const SongChordBeat(chord: 'Am', beats: 4, lyricSnippet: 'Verso 1'),
          const SongChordBeat(chord: 'F', beats: 4, lyricSnippet: 'Verso 1'),
        ],
        fullLyricsWithChords: '[C] Verso 1 [G] sigue aca [Am] y termina [F]',
        audioFilePath: 'C:/music/sample.mp3',
        fileType: 'Audio (MP3)',
        analysisSummary: 'Ritmo 88 BPM detectado',
      );

      final song = analysis.toSongModel(difficulty: 'Intermedio');

      expect(song.title, 'Mi Cancion Acustica');
      expect(song.artist, 'Artista Indie');
      expect(song.bpm, 88);
      expect(song.difficulty, 'Intermedio');
      expect(song.isCustom, isTrue);
      expect(song.audioFilePath, 'C:/music/sample.mp3');
      expect(song.requiredChords, ['C', 'G', 'Am', 'F']);
      expect(song.progression.length, 4);

      // Verify serialization roundtrip preserves audioFilePath and isCustom
      final json = song.toJson();
      final restored = SongModel.fromJson(json);
      expect(restored.audioFilePath, 'C:/music/sample.mp3');
      expect(restored.isCustom, isTrue);
      expect(restored.bpm, 88);
    });

    test('ChordsData finds all detected chords accurately', () {
      final testChords = ['Em', 'G', 'C', 'D/F#', 'Am', 'F', 'E', 'Bb', 'Dm', 'C7', 'Bm', 'B7'];
      for (final sym in testChords) {
        final chord = ChordsData.findChord(sym);
        expect(chord.symbol.isNotEmpty, isTrue);
        expect(chord.stringByStringDetails.length, 6);
      }
    });
  });
}

