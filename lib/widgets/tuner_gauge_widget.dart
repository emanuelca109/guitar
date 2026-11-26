import 'dart:math';
import 'package:flutter/material.dart';
import '../core/audio/pitch_detector.dart';
import '../core/theme/app_theme.dart';

class TunerGaugeWidget extends StatelessWidget {
  final PitchResult? pitchResult;
  final String? targetNote;
  final bool isListening;

  const TunerGaugeWidget({
    super.key,
    required this.pitchResult,
    this.targetNote,
    required this.isListening,
  });

  @override
  Widget build(BuildContext context) {
    final cents = pitchResult?.cents ?? 0.0;
    final inTune = pitchResult?.inTune ?? false;
    final noteName = pitchResult?.note.englishName ?? targetNote ?? '--';
    final noteOctave = pitchResult?.note.octave.toString() ?? '';
    final freq = pitchResult?.frequency ?? 0.0;

    Color gaugeColor;
    String statusText;
    if (!isListening) {
      gaugeColor = AppColors.textMuted;
      statusText = 'Micrófono apagado';
    } else if (pitchResult == null || freq < 20) {
      gaugeColor = AppColors.textMuted;
      statusText = 'Toca una cuerda...';
    } else if (inTune) {
      gaugeColor = AppColors.inTuneGlow;
      statusText = '¡AFINADA PERFECTA!';
    } else if (cents < -4) {
      gaugeColor = AppColors.primaryOrange;
      statusText = 'GRAVE (Baja) - Tensa la cuerda';
    } else {
      gaugeColor = AppColors.gold;
      statusText = 'AGUDA (Alta) - Afloja la cuerda';
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Dial Gauge Canvas
        SizedBox(
          width: 280,
          height: 180,
          child: CustomPaint(
            painter: _TunerGaugePainter(
              cents: cents.clamp(-50.0, 50.0),
              inTune: inTune,
              gaugeColor: gaugeColor,
              isListening: isListening && pitchResult != null,
            ),
          ),
        ),

        // Note Display Circle
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.surfaceElevated,
            border: Border.all(
              color: inTune ? AppColors.inTuneGlow : (isListening && freq > 20 ? AppColors.primaryOrange : AppColors.cardBorder),
              width: inTune ? 4 : 2,
            ),
            boxShadow: inTune
                ? [
                    BoxShadow(
                      color: AppColors.inTuneGlow.withOpacity(0.5),
                      blurRadius: 20,
                      spreadRadius: 4,
                    )
                  ]
                : [],
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    noteName,
                    style: TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                      color: inTune ? AppColors.inTuneGlow : Colors.white,
                    ),
                  ),
                  if (noteOctave.isNotEmpty)
                    Text(
                      noteOctave,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.gold,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              if (pitchResult?.note.name != null)
                Text(
                  pitchResult!.note.name,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Cents and Frequency info
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Text(
                '${cents >= 0 ? '+' : ''}${cents.toStringAsFixed(1)} cents',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: inTune ? AppColors.inTuneGlow : (cents.abs() > 15 ? AppColors.error : AppColors.gold),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Text(
                '${freq.toStringAsFixed(1)} Hz',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Status text
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: gaugeColor,
            letterSpacing: 0.5,
          ),
          child: Text(statusText),
        ),
      ],
    );
  }
}

class _TunerGaugePainter extends CustomPainter {
  final double cents; // -50 to +50
  final bool inTune;
  final Color gaugeColor;
  final bool isListening;

  _TunerGaugePainter({
    required this.cents,
    required this.inTune,
    required this.gaugeColor,
    required this.isListening,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 10);
    final radius = size.width * 0.44;

    const startAngle = pi * 0.85;
    const sweepAngle = pi * 1.3;

    // 1. Background Arc
    final bgArcPaint = Paint()
      ..color = AppColors.surfaceElevated
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      bgArcPaint,
    );

    // 2. In-tune Green Zone at top center
    final centerAngle = startAngle + sweepAngle / 2;
    const inTuneSpan = sweepAngle * 0.08;
    final inTunePaint = Paint()
      ..color = AppColors.inTuneGlow.withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      centerAngle - inTuneSpan / 2,
      inTuneSpan,
      false,
      inTunePaint,
    );

    // 3. Tick Marks (-50, -25, 0, +25, +50)
    for (int c = -50; c <= 50; c += 10) {
      final ratio = (c + 50) / 100.0;
      final angle = startAngle + sweepAngle * ratio;
      final isMajor = (c % 25 == 0) || c == 0;
      final tickLength = isMajor ? 12.0 : 6.0;

      final p1 = Offset(
        center.dx + (radius - tickLength) * cos(angle),
        center.dy + (radius - tickLength) * sin(angle),
      );
      final p2 = Offset(
        center.dx + (radius + 4) * cos(angle),
        center.dy + (radius + 4) * sin(angle),
      );

      final tickPaint = Paint()
        ..color = c == 0 ? AppColors.inTuneGlow : (isMajor ? Colors.white60 : Colors.white24)
        ..strokeWidth = isMajor ? 2.5 : 1.2;

      canvas.drawLine(p1, p2, tickPaint);
    }

    // 4. Animated Needle
    final needleRatio = (cents + 50.0) / 100.0;
    final needleAngle = startAngle + sweepAngle * needleRatio;

    final needleLength = radius - 8;
    final needleTip = Offset(
      center.dx + needleLength * cos(needleAngle),
      center.dy + needleLength * sin(needleAngle),
    );

    final needlePaint = Paint()
      ..color = isListening ? gaugeColor : AppColors.textMuted
      ..strokeWidth = inTune ? 4.0 : 3.0
      ..strokeCap = StrokeCap.round;

    if (inTune) {
      needlePaint.maskFilter = const MaskFilter.blur(BlurStyle.solid, 4);
    }

    canvas.drawLine(center, needleTip, needlePaint);

    // Needle pivot hub
    final hubPaint = Paint()
      ..color = AppColors.primaryOrange
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 7, hubPaint);
  }

  @override
  bool shouldRepaint(covariant _TunerGaugePainter oldDelegate) {
    return oldDelegate.cents != cents ||
        oldDelegate.inTune != inTune ||
        oldDelegate.gaugeColor != gaugeColor ||
        oldDelegate.isListening != isListening;
  }
}

