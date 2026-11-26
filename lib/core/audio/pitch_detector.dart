import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'package:record/record.dart';
import '../constants/musical_constants.dart';

class PitchResult {
  final double frequency; // Detected fundamental frequency in Hz
  final NoteInfo note; // Closest musical note (e.g. E2, A2)
  final double cents; // Deviation in cents (-50 to +50)
  final bool inTune; // Within +/- 4 cents
  final double volumeRms; // Audio loudness (0.0 to 1.0)
  final int? nearestGuitarString; // 1 to 6 if near standard tuning

  const PitchResult({
    required this.frequency,
    required this.note,
    required this.cents,
    required this.inTune,
    required this.volumeRms,
    this.nearestGuitarString,
  });
}

class AudioPitchDetector {
  final AudioRecorder _recorder = AudioRecorder();
  StreamSubscription<Uint8List>? _recordSubscription;
  final StreamController<PitchResult> _pitchController = StreamController<PitchResult>.broadcast();

  Stream<PitchResult> get pitchStream => _pitchController.stream;

  bool _isListening = false;
  bool get isListening => _isListening;

  static const int _sampleRate = 44100;
  static const int _bufferSize = 4096;

  // Circular audio buffer
  final List<double> _sampleBuffer = List.filled(_bufferSize, 0.0);
  int _bufferWritePos = 0;
  int _samplesAccumulated = 0;

  // Smoothing
  double _smoothedFreq = 0.0;

  /// Check permission and start recording
  Future<bool> start() async {
    if (_isListening) return true;

    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        return false;
      }

      final stream = await _recorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: _sampleRate,
          numChannels: 1,
        ),
      );

      _isListening = true;
      _samplesAccumulated = 0;
      _bufferWritePos = 0;

      _recordSubscription = stream.listen(
        _onAudioChunk,
        onError: (err) {
          stop();
        },
        onDone: () {
          _isListening = false;
        },
      );

      return true;
    } catch (e) {
      _isListening = false;
      return false;
    }
  }

  void _onAudioChunk(Uint8List chunk) {
    if (!_isListening) return;

    final byteData = ByteData.sublistView(chunk);
    final count = chunk.length ~/ 2;

    for (int i = 0; i < count; i++) {
      final sampleInt16 = byteData.getInt16(i * 2, Endian.little);
      final sampleNorm = sampleInt16 / 32768.0;

      _sampleBuffer[_bufferWritePos] = sampleNorm;
      _bufferWritePos = (_bufferWritePos + 1) % _bufferSize;
      _samplesAccumulated++;
    }

    // Process every ~2048 samples (~46ms for responsive 20 FPS UI updates)
    if (_samplesAccumulated >= 2048) {
      _samplesAccumulated = 0;
      _detectPitch();
    }
  }

  void _detectPitch() {
    // Linearize circular buffer
    final buffer = List<double>.filled(_bufferSize, 0.0);
    for (int i = 0; i < _bufferSize; i++) {
      buffer[i] = _sampleBuffer[(_bufferWritePos + i) % _bufferSize];
    }

    // Calculate RMS volume
    double sumSq = 0.0;
    for (int i = 0; i < _bufferSize; i++) {
      sumSq += buffer[i] * buffer[i];
    }
    final rms = sqrt(sumSq / _bufferSize);

    // Noise gate threshold: ignore low ambient noise
    if (rms < 0.012) {
      return;
    }

    // Autocorrelation within guitar pitch range: 65 Hz (drop D) to 500 Hz (high E string 12th fret)
    final minTau = (_sampleRate / 520).round(); // ~85
    final maxTau = (_sampleRate / 65).round();  // ~678

    // Compute zero-lag autocorrelation (energy)
    double r0 = 0.0;
    for (int i = 0; i < _bufferSize - maxTau; i++) {
      r0 += buffer[i] * buffer[i];
    }
    if (r0 < 1e-6) return;

    int bestTau = -1;
    double maxCorr = -1.0;

    // Fast Autocorrelation
    final corr = List<double>.filled(maxTau + 2, 0.0);
    for (int tau = minTau; tau <= maxTau; tau++) {
      double sum = 0.0;
      final limit = _bufferSize - tau;
      for (int i = 0; i < limit; i += 2) {
        sum += buffer[i] * buffer[i + tau];
      }
      sum *= 2; // compensate for step 2
      corr[tau] = sum / r0;
    }

    // Find peak with minimum correlation threshold
    for (int tau = minTau + 1; tau < maxTau; tau++) {
      if (corr[tau] > 0.45 && corr[tau] > corr[tau - 1] && corr[tau] > corr[tau + 1]) {
        if (corr[tau] > maxCorr) {
          maxCorr = corr[tau];
          bestTau = tau;
        }
      }
    }

    if (bestTau > 0 && maxCorr > 0.48) {
      // Parabolic interpolation for sub-sample accuracy
      final y1 = corr[bestTau - 1];
      final y2 = corr[bestTau];
      final y3 = corr[bestTau + 1];
      final denom = (y1 - 2 * y2 + y3);
      double delta = 0.0;
      if (denom.abs() > 1e-6) {
        delta = (y1 - y3) / (2 * denom);
      }
      final refinedTau = bestTau + delta;
      final freq = _sampleRate / refinedTau;

      if (freq >= 65.0 && freq <= 520.0) {
        // Smooth frequency
        if (_smoothedFreq == 0.0 || (freq - _smoothedFreq).abs() > 30.0) {
          _smoothedFreq = freq;
        } else {
          _smoothedFreq = 0.65 * _smoothedFreq + 0.35 * freq;
        }

        final pitchData = MusicalConstants.frequencyToPitch(_smoothedFreq);
        final note = pitchData['note'] as NoteInfo;
        final cents = pitchData['cents'] as double;
        final inTune = pitchData['inTune'] as bool;

        // Check if close to a standard guitar string (within 1 semitone)
        final nearestStringIdx = MusicalConstants.findNearestStringIndex(_smoothedFreq);
        final stringTarget = MusicalConstants.standardTuning[nearestStringIdx];
        final ratio = _smoothedFreq / stringTarget.frequency;
        final semitoneDiff = (12.0 * log(ratio) / log(2.0)).abs();
        final int? stringNum = semitoneDiff < 1.3 ? (nearestStringIdx + 1) : null;

        _pitchController.add(PitchResult(
          frequency: _smoothedFreq,
          note: note,
          cents: cents,
          inTune: inTune,
          volumeRms: rms,
          nearestGuitarString: stringNum,
        ));
      }
    }
  }

  /// Stop listening
  Future<void> stop() async {
    _isListening = false;
    _smoothedFreq = 0.0;
    await _recordSubscription?.cancel();
    _recordSubscription = null;
    if (await _recorder.isRecording()) {
      await _recorder.stop();
    }
  }

  void dispose() {
    stop();
    _recorder.dispose();
    _pitchController.close();
  }
}

