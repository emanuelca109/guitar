import 'dart:math';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';

Uint8List generateGuitarPluckWav({
  required double frequency,
  double durationSeconds = 2.0,
  int sampleRate = 22050,
}) {
  final numSamples = (sampleRate * durationSeconds).round();
  final period = (sampleRate / frequency).round();
  if (period <= 0) return Uint8List(0);

  // Karplus-Strong string synthesis
  final buffer = Float64List(period);
  final random = Random(42);
  for (int i = 0; i < period; i++) {
    // Pluck shape: noise with slight triangular envelope
    final x = i / period;
    final envelope = sin(pi * x);
    buffer[i] = (random.nextDouble() * 2.0 - 1.0) * envelope;
  }

  final samples = Int16List(numSamples);
  int bufferIndex = 0;
  double previous = 0.0;
  // Damping factor: lower notes sustain slightly longer
  final decay = 0.993 + (frequency < 150 ? 0.003 : 0.0);

  for (int i = 0; i < numSamples; i++) {
    final current = buffer[bufferIndex];
    // Low pass filter
    final newSample = (current + previous) * 0.5 * decay;
    previous = current;
    buffer[bufferIndex] = newSample;

    bufferIndex = (bufferIndex + 1) % period;

    // Convert to 16-bit PCM with soft clipping
    final clamped = newSample.clamp(-1.0, 1.0);
    samples[i] = (clamped * 32767).round();
  }

  // Create WAV header
  final byteData = ByteData(44 + numSamples * 2);
  // "RIFF"
  byteData.setUint8(0, 0x52);
  byteData.setUint8(1, 0x49);
  byteData.setUint8(2, 0x46);
  byteData.setUint8(3, 0x46);
  // ChunkSize = 36 + SubChunk2Size
  byteData.setUint32(4, 36 + numSamples * 2, Endian.little);
  // "WAVE"
  byteData.setUint8(8, 0x57);
  byteData.setUint8(9, 0x41);
  byteData.setUint8(10, 0x56);
  byteData.setUint8(11, 0x45);
  // "fmt "
  byteData.setUint8(12, 0x66);
  byteData.setUint8(13, 0x6D);
  byteData.setUint8(14, 0x74);
  byteData.setUint8(15, 0x20);
  // Subchunk1Size = 16
  byteData.setUint32(16, 16, Endian.little);
  // AudioFormat = 1 (PCM)
  byteData.setUint16(20, 1, Endian.little);
  // NumChannels = 1 (Mono)
  byteData.setUint16(22, 1, Endian.little);
  // SampleRate
  byteData.setUint32(24, sampleRate, Endian.little);
  // ByteRate = SampleRate * NumChannels * BitsPerSample/8
  byteData.setUint32(28, sampleRate * 2, Endian.little);
  // BlockAlign = NumChannels * BitsPerSample/8
  byteData.setUint16(32, 2, Endian.little);
  // BitsPerSample = 16
  byteData.setUint16(34, 16, Endian.little);
  // "data"
  byteData.setUint8(36, 0x64);
  byteData.setUint8(37, 0x61);
  byteData.setUint8(38, 0x74);
  byteData.setUint8(39, 0x61);
  // Subchunk2Size = NumSamples * NumChannels * BitsPerSample/8
  byteData.setUint32(40, numSamples * 2, Endian.little);

  for (int i = 0; i < numSamples; i++) {
    byteData.setInt16(44 + i * 2, samples[i], Endian.little);
  }

  return byteData.buffer.asUint8List();
}

void main() {
  test('generateGuitarPluckWav produces valid WAV bytes for E2', () {
    final wav = generateGuitarPluckWav(frequency: 82.41, durationSeconds: 0.5);
    expect(wav.length, greaterThan(44));
    // Check RIFF
    expect(String.fromCharCodes(wav.sublist(0, 4)), equals('RIFF'));
    expect(String.fromCharCodes(wav.sublist(8, 12)), equals('WAVE'));
  });
}

