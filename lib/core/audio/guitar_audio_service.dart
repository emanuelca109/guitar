import 'dart:math';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import '../constants/musical_constants.dart';

class GuitarAudioService {
  static final GuitarAudioService _instance = GuitarAudioService._internal();
  factory GuitarAudioService() => _instance;
  GuitarAudioService._internal();

  // Cache for generated WAV bytes
  final Map<int, Uint8List> _noteWavCache = {};
  final Map<String, Uint8List> _chordWavCache = {};
  Uint8List? _metronomeAccentWav;
  Uint8List? _metronomeTickWav;

  // Dedicated AudioPlayer instances to prevent audio track conflicts on Android
  late final AudioPlayer _metronomePlayer;
  late final AudioPlayer _chordPlayer;
  late final AudioPlayer _notePlayer;

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    try {
      _metronomePlayer = AudioPlayer();
      _chordPlayer = AudioPlayer();
      _notePlayer = AudioPlayer();

      await _metronomePlayer.setReleaseMode(ReleaseMode.stop);
      await _chordPlayer.setReleaseMode(ReleaseMode.stop);
      await _notePlayer.setReleaseMode(ReleaseMode.stop);

      // Pre-cache metronome sounds (44100 Hz mono PCM)
      _metronomeAccentWav = _generateClickWav(frequency: 1800, durationMs: 40);
      _metronomeTickWav = _generateClickWav(frequency: 900, durationMs: 30);

      // Pre-cache open string notes
      for (final note in MusicalConstants.standardTuning) {
        _noteWavCache[note.midiNote] = generatePluckWav(
          frequency: note.frequency,
          durationSeconds: 2.0,
        );
      }
    } catch (_) {}

    _initialized = true;
  }

  /// Synthesizes realistic plucked acoustic guitar sound using the Karplus-Strong string algorithm
  static Uint8List generatePluckWav({
    required double frequency,
    double durationSeconds = 2.0,
    int sampleRate = 22050,
  }) {
    final numSamples = (sampleRate * durationSeconds).round();
    final period = (sampleRate / frequency).round();
    if (period <= 0) return Uint8List(0);

    final buffer = Float64List(period);
    final random = Random(frequency.round() ^ 1337);
    for (int i = 0; i < period; i++) {
      final x = i / period;
      final envelope = sin(pi * x);
      buffer[i] = (random.nextDouble() * 2.0 - 1.0) * envelope;
    }

    final samples = Int16List(numSamples);
    int bufferIndex = 0;
    double previous = 0.0;
    final decay = 0.9935 + (frequency < 150 ? 0.0035 : 0.0);

    for (int i = 0; i < numSamples; i++) {
      final current = buffer[bufferIndex];
      final newSample = (current + previous) * 0.5 * decay;
      previous = current;
      buffer[bufferIndex] = newSample;
      bufferIndex = (bufferIndex + 1) % period;

      final clamped = newSample.clamp(-1.0, 1.0);
      samples[i] = (clamped * 32767).round();
    }

    return _buildWavHeaderAndData(samples, sampleRate);
  }

  /// Direct polyphonic chord synthesizer: mixes all 6 vibrating strings in software into ONE clean WAV buffer!
  /// Avoids multiple Android AudioPlayer instances colliding and stuttering.
  static Uint8List generateChordWav({
    required List<int> frets6to1,
    bool down = true,
    int delayMs = 35,
    double durationSeconds = 2.2,
    int sampleRate = 22050,
  }) {
    final numSamples = (sampleRate * durationSeconds).round();
    final masterBuffer = Float64List(numSamples);

    final orderedStrings = down ? [6, 5, 4, 3, 2, 1] : [1, 2, 3, 4, 5, 6];
    int activeStrings = 0;

    for (int idx = 0; idx < orderedStrings.length; idx++) {
      final s = orderedStrings[idx];
      final fret = frets6to1[6 - s];
      if (fret < 0) continue;

      activeStrings++;
      final note = MusicalConstants.getNoteAtFret(s, fret);
      final freq = note.frequency;
      final period = (sampleRate / freq).round();
      if (period <= 0) continue;

      final startOffset = ((idx * delayMs * sampleRate) / 1000).round();
      final remainingSamples = numSamples - startOffset;
      if (remainingSamples <= 0) continue;

      final ring = Float64List(period);
      final random = Random(freq.round() ^ 777);
      for (int i = 0; i < period; i++) {
        final x = i / period;
        ring[i] = (random.nextDouble() * 2.0 - 1.0) * sin(pi * x);
      }

      int ringIdx = 0;
      double prev = 0.0;
      final decay = 0.9935 + (freq < 150 ? 0.0035 : 0.0);

      for (int i = 0; i < remainingSamples; i++) {
        final curr = ring[ringIdx];
        final newSample = (curr + prev) * 0.5 * decay;
        prev = curr;
        ring[ringIdx] = newSample;
        ringIdx = (ringIdx + 1) % period;

        masterBuffer[startOffset + i] += newSample * 0.42;
      }
    }

    if (activeStrings == 0) return Uint8List(0);

    final samples = Int16List(numSamples);
    for (int i = 0; i < numSamples; i++) {
      final clamped = masterBuffer[i].clamp(-1.0, 1.0);
      samples[i] = (clamped * 32767).round();
    }

    return _buildWavHeaderAndData(samples, sampleRate);
  }

  static Uint8List _generateClickWav({
    required double frequency,
    required int durationMs,
    int sampleRate = 22050,
  }) {
    final numSamples = ((sampleRate * durationMs) / 1000).round();
    final samples = Int16List(numSamples);

    for (int i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      final envelope = exp(-t * 90.0);
      final wave = sin(2 * pi * frequency * t);
      final val = (wave * envelope).clamp(-1.0, 1.0);
      samples[i] = (val * 32000).round();
    }

    return _buildWavHeaderAndData(samples, sampleRate);
  }

  static Uint8List _buildWavHeaderAndData(Int16List samples, int sampleRate) {
    final numSamples = samples.length;
    final byteData = ByteData(44 + numSamples * 2);

    // "RIFF"
    byteData.setUint8(0, 0x52); byteData.setUint8(1, 0x49); byteData.setUint8(2, 0x46); byteData.setUint8(3, 0x46);
    byteData.setUint32(4, 36 + numSamples * 2, Endian.little);
    // "WAVE"
    byteData.setUint8(8, 0x57); byteData.setUint8(9, 0x41); byteData.setUint8(10, 0x56); byteData.setUint8(11, 0x45);
    // "fmt "
    byteData.setUint8(12, 0x66); byteData.setUint8(13, 0x6D); byteData.setUint8(14, 0x74); byteData.setUint8(15, 0x20);
    byteData.setUint32(16, 16, Endian.little);
    byteData.setUint16(20, 1, Endian.little); // PCM
    byteData.setUint16(22, 1, Endian.little); // Mono
    byteData.setUint32(24, sampleRate, Endian.little);
    byteData.setUint32(28, sampleRate * 2, Endian.little);
    byteData.setUint16(32, 2, Endian.little);
    byteData.setUint16(34, 16, Endian.little);
    // "data"
    byteData.setUint8(36, 0x64); byteData.setUint8(37, 0x61); byteData.setUint8(38, 0x74); byteData.setUint8(39, 0x61);
    byteData.setUint32(40, numSamples * 2, Endian.little);

    for (int i = 0; i < numSamples; i++) {
      byteData.setInt16(44 + i * 2, samples[i], Endian.little);
    }

    return byteData.buffer.asUint8List();
  }

  /// Plays a single note at any string and fret
  Future<void> playFret(int stringNumber, int fret) async {
    final noteInfo = MusicalConstants.getNoteAtFret(stringNumber, fret);
    await playMidiNote(noteInfo.midiNote, noteInfo.frequency);
  }

  /// Plays a single note by MIDI number and frequency
  Future<void> playMidiNote(int midiNote, double frequency) async {
    await initialize();
    try {
      Uint8List? bytes = _noteWavCache[midiNote];
      if (bytes == null) {
        bytes = generatePluckWav(frequency: frequency, durationSeconds: 2.0);
        _noteWavCache[midiNote] = bytes;
      }
      await _notePlayer.stop();
      await _notePlayer.play(BytesSource(bytes));
    } catch (_) {}
  }

  /// Plays an open guitar string (1 to 6)
  Future<void> playString(int stringNumber) async {
    if (stringNumber < 1 || stringNumber > 6) return;
    final note = MusicalConstants.standardTuning[stringNumber - 1];
    await playMidiNote(note.midiNote, note.frequency);
  }

  /// Strums a chord seamlessly using direct pre-mixed synthesis on a single AudioPlayer
  Future<void> strumChord(
    List<int> frets6to1, {
    bool down = true,
    int delayMs = 35,
  }) async {
    await initialize();
    try {
      final key = '${frets6to1.join(",")}_$down';
      Uint8List? bytes = _chordWavCache[key];
      if (bytes == null) {
        bytes = generateChordWav(frets6to1: frets6to1, down: down, delayMs: delayMs);
        _chordWavCache[key] = bytes;
      }
      await _chordPlayer.stop();
      await _chordPlayer.play(BytesSource(bytes));
    } catch (_) {}
  }

  /// Plays metronome tick or accent on its own dedicated player
  Future<void> playMetronomeClick({bool accent = false, double volume = 1.0}) async {
    await initialize();
    try {
      final bytes = accent ? _metronomeAccentWav : _metronomeTickWav;
      if (bytes == null) return;
      await _metronomePlayer.setVolume(volume);
      await _metronomePlayer.stop();
      await _metronomePlayer.play(BytesSource(bytes));
    } catch (_) {}
  }

  void dispose() {
    try {
      _metronomePlayer.dispose();
      _chordPlayer.dispose();
      _notePlayer.dispose();
    } catch (_) {}
    _noteWavCache.clear();
    _chordWavCache.clear();
    _initialized = false;
  }
}
