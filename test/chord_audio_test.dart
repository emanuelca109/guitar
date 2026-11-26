import 'dart:math';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:guitar/core/constants/musical_constants.dart';

Uint8List generateChordWav({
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

    // Karplus-Strong for this string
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

      masterBuffer[startOffset + i] += newSample * 0.45;
    }
  }

  if (activeStrings == 0) return Uint8List(0);

  // Soft clipping & convert to 16-bit PCM
  final samples = Int16List(numSamples);
  for (int i = 0; i < numSamples; i++) {
    final clamped = masterBuffer[i].clamp(-1.0, 1.0);
    samples[i] = (clamped * 32767).round();
  }

  // Build standard 44-byte WAV header
  final byteData = ByteData(44 + numSamples * 2);
  byteData.setUint8(0, 0x52); byteData.setUint8(1, 0x49); byteData.setUint8(2, 0x46); byteData.setUint8(3, 0x46);
  byteData.setUint32(4, 36 + numSamples * 2, Endian.little);
  byteData.setUint8(8, 0x57); byteData.setUint8(9, 0x41); byteData.setUint8(10, 0x56); byteData.setUint8(11, 0x45);
  byteData.setUint8(12, 0x66); byteData.setUint8(13, 0x6D); byteData.setUint8(14, 0x74); byteData.setUint8(15, 0x20);
  byteData.setUint32(16, 16, Endian.little);
  byteData.setUint16(20, 1, Endian.little);
  byteData.setUint16(22, 1, Endian.little);
  byteData.setUint32(24, sampleRate, Endian.little);
  byteData.setUint32(28, sampleRate * 2, Endian.little);
  byteData.setUint16(32, 2, Endian.little);
  byteData.setUint16(34, 16, Endian.little);
  byteData.setUint8(36, 0x64); byteData.setUint8(37, 0x61); byteData.setUint8(38, 0x74); byteData.setUint8(39, 0x61);
  byteData.setUint32(40, numSamples * 2, Endian.little);

  for (int i = 0; i < numSamples; i++) {
    byteData.setInt16(44 + i * 2, samples[i], Endian.little);
  }

  return byteData.buffer.asUint8List();
}

void main() {
  test('generateChordWav creates valid WAV for C Major', () {
    final wav = generateChordWav(frets6to1: [-1, 3, 2, 0, 1, 0]);
    expect(wav.length, greaterThan(44));
    expect(String.fromCharCodes(wav.sublist(0, 4)), equals('RIFF'));
  });
}

